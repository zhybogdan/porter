import { useEffect, useState } from 'react';
import type { RequestSummary } from './requests';

const LOCATION_LABEL: Record<RequestSummary['locationKind'], string> = {
  unit: 'unit',
  common_area: 'common area',
  parking: 'parking',
};

/** "Riverside Court, unit 12", "Lakeside Residences, parking". */
export function placeOf(
  request: Pick<RequestSummary, 'locationKind' | 'unitId'>,
  building: string | undefined,
  unitLabel: string | undefined,
): string {
  const where =
    request.locationKind === 'unit'
      ? unitLabel === undefined
        ? 'a unit'
        : `unit ${unitLabel}`
      : LOCATION_LABEL[request.locationKind];
  return `${building ?? 'A building'}, ${where}`;
}

const MINUTE = 60 * 1000;
const HOUR = 60 * MINUTE;
const DAY = 24 * HOUR;

/** "40 min late", "3 h late", "2 d late". */
function lateBy(ms: number): string {
  if (ms < HOUR) return `${String(Math.max(1, Math.round(ms / MINUTE)))} min late`;
  if (ms < DAY) return `${String(Math.round(ms / HOUR))} h late`;
  return `${String(Math.round(ms / DAY))} d late`;
}

/**
 * When it is due, in the building's own clock: a manager in another city
 * still reads "10:00" as the residents of that building do. Without a time
 * zone yet, the browser's.
 */
export function dueText(dueAt: string | null, late: boolean, now: number, timeZone?: string): string {
  if (dueAt === null) return 'no date';
  const due = Date.parse(dueAt);
  if (late) return lateBy(now - due);

  // Which calendar day, in the building's clock: "today" in Kyiv may be
  // "tomorrow" already where the manager sits.
  const day = new Intl.DateTimeFormat('en-CA', { dateStyle: 'short', timeZone });
  const time = new Intl.DateTimeFormat('en-GB', { hour: '2-digit', minute: '2-digit', timeZone });
  if (day.format(due) === day.format(now)) return `today ${time.format(due)}`;
  if (day.format(due) === day.format(now + DAY)) return `tomorrow ${time.format(due)}`;
  return new Intl.DateTimeFormat('en-GB', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    timeZone,
  }).format(due);
}

/** A full date and time for the open request: no guessing which Thursday. */
export function exactTime(at: string, timeZone?: string): string {
  return new Intl.DateTimeFormat('en-GB', {
    dateStyle: 'medium',
    timeStyle: 'short',
    timeZone,
  }).format(Date.parse(at));
}

/**
 * The current time, moving on every minute, so "late" appears on a request
 * the moment it becomes true and not on the next refetch.
 */
export function useNow(): number {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), MINUTE);
    return () => clearInterval(timer);
  }, []);
  return now;
}
