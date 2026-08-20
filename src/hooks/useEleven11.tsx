import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from 'react';
import {
  Affirmation,
  Eleven11Session,
  Settings,
  clampCount,
  defaultSettings,
} from '../models/types';
import {
  consumeInitialNotification,
  registerNotificationEvents,
  requestNotificationPermission,
  rescheduleEleven11,
} from '../notifications/scheduler';
import {resolvedPool} from '../services/selection';
import {
  loadState,
  saveAffirmations,
  saveCurrentId,
  saveSessions,
  saveSettings,
  syncWidget,
} from '../storage/repository';
import {createId} from '../utils';

type AppContextValue = {
  ready: boolean;
  affirmations: Affirmation[];
  settings: Settings;
  current: Affirmation | null;
  showingMineFallback: boolean;
  sessions: Eleven11Session[];
  next: () => void;
  previous: () => void;
  toggleFavorite: (id?: string) => void;
  addAffirmation: (text: string) => void;
  updateAffirmation: (id: string, text: string) => void;
  deleteAffirmation: (id: string) => void;
  updateSettings: (partial: Partial<Settings>) => Promise<void>;
  enableEleven11: (enabled: boolean) => Promise<boolean>;
  sessionById: (id: string) => Eleven11Session | undefined;
};

const AppContext = createContext<AppContextValue | undefined>(undefined);

export function AppProvider({children}: {children: React.ReactNode}): React.JSX.Element {
  const [ready, setReady] = useState(false);
  const [affirmations, setAffirmations] = useState<Affirmation[]>([]);
  const [settings, setSettings] = useState<Settings>(defaultSettings());
  const [currentId, setCurrentId] = useState<string | null>(null);
  const [sessions, setSessions] = useState<Eleven11Session[]>([]);

  const persistAndSync = useCallback(
    async (nextAffirmations: Affirmation[], nextSettings: Settings, nextSessions: Eleven11Session[]) => {
      await Promise.all([
        saveAffirmations(nextAffirmations),
        saveSettings(nextSettings),
        saveSessions(nextSessions),
        syncWidget(nextAffirmations, nextSettings),
      ]);
      const scheduled = await rescheduleEleven11({
        settings: nextSettings,
        affirmations: nextAffirmations,
        existingSessions: nextSessions,
      });
      setSessions(scheduled);
      await saveSessions(scheduled);
    },
    [],
  );

  useEffect(() => {
    registerNotificationEvents();
    consumeInitialNotification().catch(() => undefined);
    loadState()
      .then(async state => {
        setAffirmations(state.affirmations);
        setSettings(state.settings);
        setCurrentId(state.currentId);
        setSessions(state.sessions);
        await syncWidget(state.affirmations, state.settings);
        const scheduled = await rescheduleEleven11({
          settings: state.settings,
          affirmations: state.affirmations,
          existingSessions: state.sessions,
        });
        setSessions(scheduled);
        await saveSessions(scheduled);
        setReady(true);
      })
      .catch(() => {
        setReady(true);
      });
  }, []);

  const visiblePool = useMemo(
    () => resolvedPool(affirmations, settings.affirmationSource),
    [affirmations, settings.affirmationSource],
  );

  const current = useMemo(() => {
    if (visiblePool.length === 0) {
      return null;
    }
    return visiblePool.find(item => item.id === currentId) ?? visiblePool[0];
  }, [visiblePool, currentId]);

  const showingMineFallback =
    settings.affirmationSource === 'mine' &&
    !affirmations.some(item => !item.isDefault) &&
    current?.isDefault === true;

  const move = useCallback(
    (delta: number) => {
      if (visiblePool.length < 2) {
        return;
      }
      const index = Math.max(
        0,
        visiblePool.findIndex(item => item.id === (current?.id ?? currentId)),
      );
      const nextItem = visiblePool[(index + delta + visiblePool.length) % visiblePool.length];
      setCurrentId(nextItem.id);
      saveCurrentId(nextItem.id).catch(() => undefined);
    },
    [visiblePool, current, currentId],
  );

  const toggleFavorite = useCallback(
    (id?: string) => {
      const targetId = id ?? current?.id;
      if (!targetId) {
        return;
      }
      const nextAffirmations = affirmations.map(item =>
        item.id === targetId ? {...item, isFavorite: !item.isFavorite} : item,
      );
      setAffirmations(nextAffirmations);
      persistAndSync(nextAffirmations, settings, sessions).catch(() => undefined);
    },
    [affirmations, current, persistAndSync, sessions, settings],
  );

  const addAffirmation = useCallback(
    (text: string) => {
      const trimmed = text.trim();
      if (!trimmed) {
        return;
      }
      const nextAffirmations = [
        ...affirmations,
        {
          id: createId(),
          text: trimmed,
          isDefault: false,
          isFavorite: false,
          createdAt: new Date().toISOString(),
        },
      ];
      setAffirmations(nextAffirmations);
      persistAndSync(nextAffirmations, settings, sessions).catch(() => undefined);
    },
    [affirmations, persistAndSync, sessions, settings],
  );

  const updateAffirmation = useCallback(
    (id: string, text: string) => {
      const trimmed = text.trim();
      const nextAffirmations = affirmations.map(item =>
        item.id === id && !item.isDefault ? {...item, text: trimmed} : item,
      );
      setAffirmations(nextAffirmations);
      persistAndSync(nextAffirmations, settings, sessions).catch(() => undefined);
    },
    [affirmations, persistAndSync, sessions, settings],
  );

  const deleteAffirmation = useCallback(
    (id: string) => {
      const nextAffirmations = affirmations.filter(item => item.id !== id || item.isDefault);
      setAffirmations(nextAffirmations);
      persistAndSync(nextAffirmations, settings, sessions).catch(() => undefined);
    },
    [affirmations, persistAndSync, sessions, settings],
  );

  const updateSettings = useCallback(
    async (partial: Partial<Settings>) => {
      const nextSettings = {
        ...settings,
        ...partial,
        eleven11Count: clampCount(partial.eleven11Count ?? settings.eleven11Count),
      };
      setSettings(nextSettings);
      await persistAndSync(affirmations, nextSettings, sessions);
    },
    [affirmations, persistAndSync, sessions, settings],
  );

  const enableEleven11 = useCallback(
    async (enabled: boolean) => {
      if (enabled) {
        const granted = await requestNotificationPermission();
        await updateSettings({eleven11Enabled: granted});
        return granted;
      }
      await updateSettings({eleven11Enabled: false});
      return false;
    },
    [updateSettings],
  );

  const sessionById = useCallback(
    (id: string) => sessions.find(session => session.id === id),
    [sessions],
  );

  const value = useMemo(
    () => ({
      ready,
      affirmations,
      settings,
      current,
      showingMineFallback,
      sessions,
      next: () => move(1),
      previous: () => move(-1),
      toggleFavorite,
      addAffirmation,
      updateAffirmation,
      deleteAffirmation,
      updateSettings,
      enableEleven11,
      sessionById,
    }),
    [
      ready,
      affirmations,
      settings,
      current,
      showingMineFallback,
      sessions,
      move,
      toggleFavorite,
      addAffirmation,
      updateAffirmation,
      deleteAffirmation,
      updateSettings,
      enableEleven11,
      sessionById,
    ],
  );

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
}

export function useEleven11(): AppContextValue {
  const value = useContext(AppContext);
  if (!value) {
    throw new Error('useEleven11 must be used within AppProvider');
  }
  return value;
}
