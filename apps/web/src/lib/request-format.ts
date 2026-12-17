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

/** The wall-clock fields of a moment, as they read in a time zone. */
function wallClock(at: number, timeZone: string): Record<string, number> {
  const parts = new Intl.DateTimeFormat('en-US', {
    timeZone,
    hourCycle: 'h23',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  }).formatToParts(at);
  return Object.fromEntries(
    parts.filter((part) => part.type !== 'literal').map((part) => [part.type, Number(part.value)]),
  );
}

/** How far a time zone is ahead of UTC at a moment, in milliseconds. */
function offsetAt(at: number, timeZone: string): number {
  const wall = wallClock(at, timeZone);
  const asUtc = Date.UTC(wall.year ?? 0, (wall.month ?? 1) - 1, wall.day ?? 1, wall.hour ?? 0, wall.minute ?? 0);
  return asUtc - Math.floor(at / MINUTE) * MINUTE;
}

const pad = (n: number | undefined) => String(n ?? 0).padStart(2, '0');

/**
 * A moment as a `datetime-local` value ("2026-12-17T14:00") in the
 * building's clock: the manager types the due time as the residents of that
 * building will read it, wherever the manager sits.
 */
export function toLocalInput(at: string, timeZone: string): string {
  const wall = wallClock(Date.parse(at), timeZone);
  return `${String(wall.year)}-${pad(wall.month)}-${pad(wall.day)}T${pad(wall.hour)}:${pad(wall.minute)}`;
}

/**
 * The other way: a `datetime-local` value read in the building's clock, as
 * an ISO moment. `null` for an empty or unreadable value.
 *
 * The offset is taken twice because it depends on the moment, which is what
 * is being found: the first guess may sit on the other side of a clock
 * change. A wall time that does not exist (skipped in spring) comes out an
 * hour later, which is what a person typing it most likely meant.
 */
export function fromLocalInput(value: string, timeZone: string): string | null {
  const match = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})$/.exec(value);
  if (!match) return null;
  const [, y, mo, d, h, mi] = match.map(Number);
  const asUtc = Date.UTC(y ?? 0, (mo ?? 1) - 1, d ?? 1, h ?? 0, mi ?? 0);
  const first = asUtc - offsetAt(asUtc, timeZone);
  const second = asUtc - offsetAt(first, timeZone);
  return new Date(second).toISOString();
}
