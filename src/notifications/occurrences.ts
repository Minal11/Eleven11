import {addDays, startOfDay} from '../utils';

export function upcomingOccurrences(
  includeAM: boolean,
  includePM: boolean,
  days: number,
  now = new Date(),
): Date[] {
  const timesPerDay = (includeAM ? 1 : 0) + (includePM ? 1 : 0);
  if (timesPerDay === 0) {
    return [];
  }
  const needed = Math.max(1, days * timesPerDay);
  const dates: Date[] = [];
  const dayStart = startOfDay(now);
  for (let offset = 0; offset < days + 2; offset += 1) {
    const day = addDays(dayStart, offset);
    if (includeAM) {
      const am = new Date(day);
      am.setHours(11, 11, 0, 0);
      if (am.getTime() > now.getTime()) {
        dates.push(am);
      }
    }
    if (includePM) {
      const pm = new Date(day);
      pm.setHours(23, 11, 0, 0);
      if (pm.getTime() > now.getTime()) {
        dates.push(pm);
      }
    }
    if (dates.length >= needed) {
      break;
    }
  }
  return dates.slice(0, needed);
}
