import AsyncStorage from '@react-native-async-storage/async-storage';
import {createDefaultAffirmations} from '../data/defaultAffirmations';
import {
  Affirmation,
  CURRENT_SEED_VERSION,
  Eleven11Session,
  Settings,
  clampCount,
  defaultSettings,
} from '../models/types';
import {writeWidgetSnapshot} from '../native/WidgetBridge';
import {buildWidgetSnapshot} from '../services/selection';

const KEYS = {
  affirmations: 'eleven11.affirmations',
  settings: 'eleven11.settings',
  currentId: 'eleven11.currentAffirmationId',
  sessions: 'eleven11.sessions',
};

export interface PersistedState {
  affirmations: Affirmation[];
  settings: Settings;
  currentId: string | null;
  sessions: Eleven11Session[];
}

async function readJson<T>(key: string, fallback: T): Promise<T> {
  const raw = await AsyncStorage.getItem(key);
  if (!raw) {
    return fallback;
  }
  try {
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

export async function loadState(): Promise<PersistedState> {
  const [storedAffirmations, storedSettings, currentId, sessions] = await Promise.all([
    readJson<Affirmation[] | null>(KEYS.affirmations, null),
    readJson<Settings | null>(KEYS.settings, null),
    AsyncStorage.getItem(KEYS.currentId),
    readJson<Eleven11Session[]>(KEYS.sessions, []),
  ]);

  let settings = storedSettings ? {...defaultSettings(), ...storedSettings} : defaultSettings();
  settings.eleven11Count = clampCount(settings.eleven11Count);

  let affirmations = storedAffirmations ?? [];
  if (
    affirmations.filter(item => item.isDefault).length === 0 ||
    settings.defaultsSeedVersion < CURRENT_SEED_VERSION
  ) {
    if (affirmations.filter(item => item.isDefault).length === 0) {
      affirmations = [...createDefaultAffirmations(), ...affirmations.filter(item => !item.isDefault)];
    }
    settings = {...settings, defaultsSeedVersion: CURRENT_SEED_VERSION};
    await saveSettings(settings);
    await saveAffirmations(affirmations);
  }

  return {
    affirmations,
    settings,
    currentId,
    sessions,
  };
}

export async function saveAffirmations(affirmations: Affirmation[]): Promise<void> {
  await AsyncStorage.setItem(KEYS.affirmations, JSON.stringify(affirmations));
}

export async function saveSettings(settings: Settings): Promise<void> {
  await AsyncStorage.setItem(KEYS.settings, JSON.stringify(settings));
}

export async function saveCurrentId(id: string | null): Promise<void> {
  if (id) {
    await AsyncStorage.setItem(KEYS.currentId, id);
  } else {
    await AsyncStorage.removeItem(KEYS.currentId);
  }
}

export async function saveSessions(sessions: Eleven11Session[]): Promise<void> {
  await AsyncStorage.setItem(KEYS.sessions, JSON.stringify(sessions));
}

export async function syncWidget(
  affirmations: Affirmation[],
  settings: Settings,
): Promise<void> {
  const snapshot = buildWidgetSnapshot(affirmations, settings.affirmationSource);
  await writeWidgetSnapshot(snapshot);
}
