import {createDefaultAffirmations, PLACEHOLDER_AFFIRMATION} from '../data/defaultAffirmations';
import {
  Affirmation,
  AffirmationSource,
  WidgetSnapshot,
} from '../models/types';
import {addHours, seededShuffle, startOfDay, startOfHour} from '../utils';

export function poolForSource(
  items: Affirmation[],
  source: AffirmationSource,
): Affirmation[] {
  switch (source) {
    case 'defaults':
      return items.filter(item => item.isDefault);
    case 'mine':
      return items.filter(item => !item.isDefault);
    case 'both':
      return items;
  }
}

export function resolvedPool(
  items: Affirmation[],
  source: AffirmationSource,
): Affirmation[] {
  const selected = poolForSource(items, source);
  if (selected.length > 0) {
    return selected;
  }
  const defaults = items.filter(item => item.isDefault);
  if (defaults.length > 0) {
    return defaults;
  }
  return createDefaultAffirmations();
}

export function selectAffirmations(
  count: number,
  items: Affirmation[],
  source: AffirmationSource,
): Affirmation[] {
  const resolved = resolvedPool(items, source);
  if (resolved.length === 0) {
    return [];
  }
  const target = Math.max(1, count);
  let remaining = shuffle(resolved);
  const result: Affirmation[] = [];
  while (result.length < target) {
    if (remaining.length === 0) {
      remaining = shuffle(resolved);
    }
    if (
      result.length > 0 &&
      remaining[0]?.id === result[result.length - 1]?.id &&
      remaining.length > 1
    ) {
      [remaining[0], remaining[1]] = [remaining[1], remaining[0]];
    }
    result.push(remaining.shift() as Affirmation);
  }
  return result;
}

export function affirmationForHour(date: Date, pool: Affirmation[]): Affirmation {
  const items = pool.length > 0 ? pool : createDefaultAffirmations();
  const seed = Math.floor(startOfDay(date).getTime() / 1000);
  const shuffled = seededShuffle(items, seed);
  const hour = date.getHours();
  return shuffled[hour % shuffled.length];
}

export function buildWidgetSnapshot(
  items: Affirmation[],
  source: AffirmationSource,
  now = new Date(),
): WidgetSnapshot {
  const pool = resolvedPool(items, source);
  const hourStart = startOfHour(now);
  const entries = Array.from({length: 24}, (_, offset) => {
    const date = addHours(hourStart, offset);
    return {
      date: date.toISOString(),
      text: affirmationForHour(date, pool).text,
    };
  });
  return {
    placeholder: PLACEHOLDER_AFFIRMATION,
    entries,
  };
}

function shuffle<T>(items: T[]): T[] {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}
