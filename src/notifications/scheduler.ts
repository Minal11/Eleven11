import notifee, {
  AndroidImportance,
  AuthorizationStatus,
  EventType,
  TimestampTrigger,
  TriggerType,
} from '@notifee/react-native';
import {Platform} from 'react-native';
import {
  Affirmation,
  Eleven11Session,
  Settings,
  clampCount,
} from '../models/types';
import {selectAffirmations} from '../services/selection';
import {upcomingOccurrences} from './occurrences';
import {addMinutes, createId} from '../utils';
import {setPendingSession} from '../navigation/pendingLink';

const CHANNEL_ID = 'eleven11.local';
const ID_PREFIX = 'eleven11.notification';
const ONE_BY_ONE_MINUTES = 2;
const MAX_PENDING = 60;

export async function ensureNotificationChannel(): Promise<void> {
  if (Platform.OS !== 'android') {
    return;
  }
  await notifee.createChannel({
    id: CHANNEL_ID,
    name: 'Eleven11',
    importance: AndroidImportance.HIGH,
    sound: 'default',
  });
}

export async function requestNotificationPermission(): Promise<boolean> {
  await ensureNotificationChannel();
  const settings = await notifee.requestPermission();
  return (
    settings.authorizationStatus === AuthorizationStatus.AUTHORIZED ||
    settings.authorizationStatus === AuthorizationStatus.PROVISIONAL
  );
}

export async function getNotificationAuthorized(): Promise<boolean> {
  const settings = await notifee.getNotificationSettings();
  return (
    settings.authorizationStatus === AuthorizationStatus.AUTHORIZED ||
    settings.authorizationStatus === AuthorizationStatus.PROVISIONAL
  );
}

export async function cancelEleven11Notifications(): Promise<void> {
  const ids = await notifee.getTriggerNotificationIds();
  const ours = ids.filter(id => id.startsWith(ID_PREFIX));
  if (ours.length > 0) {
    await notifee.cancelTriggerNotifications(ours);
  }
}

export async function rescheduleEleven11(options: {
  settings: Settings;
  affirmations: Affirmation[];
  existingSessions: Eleven11Session[];
}): Promise<Eleven11Session[]> {
  await cancelEleven11Notifications();
  const now = Date.now();
  const kept = options.existingSessions.filter(
    session => new Date(session.scheduledFor).getTime() < now,
  );

  if (!options.settings.eleven11Enabled) {
    return prune(kept);
  }
  if (!options.settings.eleven11AMEnabled && !options.settings.eleven11PMEnabled) {
    return prune(kept);
  }

  await ensureNotificationChannel();
  const count = clampCount(options.settings.eleven11Count);
  const perOccurrence =
    options.settings.notificationMode === 'allTogether' ? 1 : count;
  const timesPerDay =
    (options.settings.eleven11AMEnabled ? 1 : 0) +
    (options.settings.eleven11PMEnabled ? 1 : 0);
  const maxDays = Math.min(
    7,
    Math.max(1, Math.floor(MAX_PENDING / Math.max(1, perOccurrence * timesPerDay))),
  );

  const occurrences = upcomingOccurrences(
    options.settings.eleven11AMEnabled,
    options.settings.eleven11PMEnabled,
    maxDays,
  );

  const created: Eleven11Session[] = [];
  for (const date of occurrences) {
    const selected = selectAffirmations(
      count,
      options.affirmations,
      options.settings.affirmationSource,
    );
    if (selected.length === 0) {
      continue;
    }
    const session: Eleven11Session = {
      id: createId(),
      scheduledFor: date.toISOString(),
      affirmationTexts: selected.map(item => item.text),
    };
    created.push(session);
    if (options.settings.notificationMode === 'allTogether') {
      await scheduleAllTogether(session, date, options.settings.soundEnabled);
    } else {
      await scheduleOneByOne(session, date, options.settings.soundEnabled);
    }
  }

  return prune([...kept, ...created]);
}

async function scheduleAllTogether(
  session: Eleven11Session,
  date: Date,
  soundEnabled: boolean,
): Promise<void> {
  await createTimestampNotification({
    id: `${ID_PREFIX}.allTogether.${session.id}`,
    title: 'Eleven11 ✨',
    body: 'Your affirmations are ready.',
    date,
    soundEnabled,
    data: {
      destination: 'eleven11Session',
      sessionId: session.id,
    },
  });
}

async function scheduleOneByOne(
  session: Eleven11Session,
  start: Date,
  soundEnabled: boolean,
): Promise<void> {
  for (const [index, text] of session.affirmationTexts.entries()) {
    const date = addMinutes(start, ONE_BY_ONE_MINUTES * index);
    if (date.getTime() <= Date.now()) {
      continue;
    }
    await createTimestampNotification({
      id: `${ID_PREFIX}.oneByOne.${session.id}.${index}`,
      title: 'Eleven11 ✨',
      body: text,
      date,
      soundEnabled,
      data: {
        destination: 'eleven11Session',
        sessionId: session.id,
        index: String(index),
      },
    });
  }
}

async function createTimestampNotification(options: {
  id: string;
  title: string;
  body: string;
  date: Date;
  soundEnabled: boolean;
  data: Record<string, string>;
}): Promise<void> {
  const trigger: TimestampTrigger = {
    type: TriggerType.TIMESTAMP,
    timestamp: options.date.getTime(),
    alarmManager: {
      allowWhileIdle: true,
    },
  };

  await notifee.createTriggerNotification(
    {
      id: options.id,
      title: options.title,
      body: options.body,
      data: options.data,
      android: {
        channelId: CHANNEL_ID,
        pressAction: {id: 'default'},
        smallIcon: 'ic_launcher',
        color: '#C96F8A',
        sound: options.soundEnabled ? 'default' : undefined,
      },
      ios: {
        sound: options.soundEnabled ? 'default' : undefined,
        foregroundPresentationOptions: {
          banner: true,
          list: true,
          sound: options.soundEnabled,
        },
      },
    },
    trigger,
  );
}

function prune(sessions: Eleven11Session[]): Eleven11Session[] {
  const cutoff = Date.now() - 14 * 24 * 60 * 60 * 1000;
  return sessions.filter(session => new Date(session.scheduledFor).getTime() >= cutoff);
}

export function registerNotificationEvents(): void {
  notifee.onForegroundEvent(({type, detail}) => {
    if (type === EventType.PRESS) {
      consumeNotificationData(detail.notification?.data);
    }
  });
}

export function registerBackgroundNotificationEvents(): void {
  notifee.onBackgroundEvent(async ({type, detail}) => {
    if (type === EventType.PRESS) {
      consumeNotificationData(detail.notification?.data);
    }
  });
}

export async function consumeInitialNotification(): Promise<void> {
  const initial = await notifee.getInitialNotification();
  consumeNotificationData(initial?.notification?.data);
}

function consumeNotificationData(data?: Record<string, string | object | number>): void {
  if (!data) {
    return;
  }
  const destination = String(data.destination ?? '');
  const sessionId = String(data.sessionId ?? '');
  if (destination !== 'eleven11Session' || !sessionId) {
    return;
  }
  const indexValue = data.index !== undefined ? Number(data.index) : undefined;
  setPendingSession(sessionId, Number.isFinite(indexValue) ? indexValue : undefined);
}
