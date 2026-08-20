export type AffirmationSource = 'defaults' | 'mine' | 'both';
export type NotificationMode = 'allTogether' | 'oneByOne';
export type AffirmationFilter = 'all' | 'defaults' | 'mine' | 'favorites';

export interface Affirmation {
  id: string;
  text: string;
  isDefault: boolean;
  isFavorite: boolean;
  createdAt: string;
  /** Reserved for Phase 2. Unused in Phase 1. */
  category?: string;
}

export interface Settings {
  affirmationSource: AffirmationSource;
  eleven11Enabled: boolean;
  eleven11AMEnabled: boolean;
  eleven11PMEnabled: boolean;
  eleven11Count: number;
  notificationMode: NotificationMode;
  soundEnabled: boolean;
  defaultsSeedVersion: number;
}

export interface Eleven11Session {
  id: string;
  scheduledFor: string;
  affirmationTexts: string[];
}

export interface WidgetSnapshotEntry {
  date: string;
  text: string;
}

export interface WidgetSnapshot {
  placeholder: string;
  entries: WidgetSnapshotEntry[];
}

export const MIN_ELEVEN11_COUNT = 1;
export const MAX_ELEVEN11_COUNT = 20;
export const DEFAULT_ELEVEN11_COUNT = 10;
export const CURRENT_SEED_VERSION = 1;

export const defaultSettings = (): Settings => ({
  affirmationSource: 'both',
  eleven11Enabled: false,
  eleven11AMEnabled: true,
  eleven11PMEnabled: true,
  eleven11Count: DEFAULT_ELEVEN11_COUNT,
  notificationMode: 'allTogether',
  soundEnabled: true,
  defaultsSeedVersion: 0,
});

export function clampCount(count: number): number {
  return Math.min(MAX_ELEVEN11_COUNT, Math.max(MIN_ELEVEN11_COUNT, count));
}

export const sourceLabels: Record<AffirmationSource, {title: string; detail: string}> = {
  defaults: {
    title: 'Defaults',
    detail: 'Use the bundled Eleven11 affirmations.',
  },
  mine: {
    title: 'Mine',
    detail: 'Use only the affirmations you write.',
  },
  both: {
    title: 'Both',
    detail: 'Use both default and personal affirmations.',
  },
};

export const modeLabels: Record<NotificationMode, {title: string; detail: string}> = {
  allTogether: {
    title: 'All Together',
    detail:
      'At 11:11, receive one notification that opens your full affirmation session.',
  },
  oneByOne: {
    title: 'One by One',
    detail:
      'At 11:11, receive each selected affirmation as its own notification, a few minutes apart.',
  },
};
