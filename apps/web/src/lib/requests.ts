import type { components } from '@porter/contract';
import { api } from './api';
import { ApiProblem, callApi } from './problem';

export type RequestSummary = components['schemas']['MaintenanceRequestSummary'];
export type MaintenanceRequest = components['schemas']['MaintenanceRequest'];
export type RequestCounts = components['schemas']['RequestCounts'];
export type RequestStatus = RequestSummary['status'];
export type RequestPriority = RequestSummary['priority'];
type RequestPage = components['schemas']['MaintenanceRequestPage'];

/** Statuses still in work, in the order the console groups them. */
export const ACTIVE_STATUSES = ['open', 'assigned', 'in_progress'] as const satisfies RequestStatus[];
/** Statuses that close a request. Shown folded, under the work. */
export const CLOSED_STATUSES = ['done', 'cancelled'] as const satisfies RequestStatus[];

/** What narrows the console: the house and the technician, from the URL. */
export interface RequestFilters {
  property?: string;
  assignee?: string;
}

/**
 * Cache keys. Everything about requests sits under `['requests']`, so one
 * invalidation after a status change refreshes the lists, the counters and
 * the open request together.
 */
export const requestKeys = {
  all: ['requests'] as const,
  list: (group: 'active' | 'closed', filters: RequestFilters) =>
    ['requests', 'list', group, filters] as const,
  counts: (property: string | undefined) => ['requests', 'counts', property ?? null] as const,
  detail: (id: string) => ['requests', 'detail', id] as const,
};

/** The most the API gives in one page; the work in hand rarely needs a second. */
const ACTIVE_PAGE_SIZE = 100;
const CLOSED_PAGE_SIZE = 20;

export async function listRequests(
  group: 'active' | 'closed',
  filters: RequestFilters,
  cursor: string | undefined,
): Promise<RequestPage> {
  const { data } = await callApi(() =>
    api.GET('/requests', {
      params: {
        query: {
          status: group === 'active' ? [...ACTIVE_STATUSES] : [...CLOSED_STATUSES],
          property: filters.property,
          assignee: filters.assignee,
          cursor,
          limit: group === 'active' ? ACTIVE_PAGE_SIZE : CLOSED_PAGE_SIZE,
        },
      },
    }),
  );
  return data;
}

export async function getRequestCounts(property: string | undefined): Promise<RequestCounts> {
  const { data } = await callApi(() =>
    api.GET('/requests/summary', { params: { query: { property } } }),
  );
  return data;
}

export async function getRequest(id: string): Promise<MaintenanceRequest> {
  const { data } = await callApi(() => api.GET('/requests/{id}', { params: { path: { id } } }));
  return data;
}

/**
 * Move a request. A new key per click: a click is a new intention, and the
 * key is what makes a retry of the same click safe, not two clicks.
 */
export async function moveRequest(id: string, toStatus: RequestStatus): Promise<MaintenanceRequest> {
  const { data } = await callApi(() =>
    api.POST('/requests/{id}/events', {
      params: { path: { id } },
      body: { clientEventId: crypto.randomUUID(), type: 'status_changed', toStatus },
    }),
  );
  return data;
}

export const STATUS_LABEL: Record<RequestStatus, string> = {
  open: 'Open',
  assigned: 'Assigned',
  in_progress: 'In progress',
  done: 'Done',
  cancelled: 'Cancelled',
};

/** Most urgent first; a request's place inside its status group. */
const PRIORITY_RANK: Record<RequestPriority, number> = { urgent: 0, high: 1, normal: 2, low: 3 };

export function isOverdue(request: Pick<RequestSummary, 'dueAt' | 'status'>, now: number): boolean {
  return (
    request.dueAt !== null &&
    !(CLOSED_STATUSES as readonly RequestStatus[]).includes(request.status) &&
    Date.parse(request.dueAt) < now
  );
}

/**
 * The order inside a group: overdue first, then by priority, then the
 * earliest due date. What is on fire reads first, as the counters promise.
 */
export function byUrgency(now: number) {
  return (a: RequestSummary, b: RequestSummary): number => {
    const late = Number(isOverdue(b, now)) - Number(isOverdue(a, now));
    if (late !== 0) return late;
    const priority = PRIORITY_RANK[a.priority] - PRIORITY_RANK[b.priority];
    if (priority !== 0) return priority;
    const due = (a.dueAt ? Date.parse(a.dueAt) : Infinity) - (b.dueAt ? Date.parse(b.dueAt) : Infinity);
    return Number.isNaN(due) ? 0 : due;
  };
}

/**
 * The moves the console offers a manager, by status. The API decides; this
 * only keeps buttons that would certainly be refused off the screen.
 * Assigning lives in the request card (step 37): it needs a technician
 * picked, not a click. Reopening a done request needs a reason, so it is
 * there too.
 */
export const MANAGER_MOVES: Record<RequestStatus, { to: RequestStatus; label: string }[]> = {
  open: [{ to: 'cancelled', label: 'Cancel' }],
  assigned: [
    { to: 'in_progress', label: 'Start work' },
    { to: 'done', label: 'Mark done' },
    { to: 'cancelled', label: 'Cancel' },
  ],
  in_progress: [
    { to: 'done', label: 'Mark done' },
    { to: 'cancelled', label: 'Cancel' },
  ],
  done: [],
  cancelled: [],
};

/** A refused move, said in words the manager can act on. */
export function moveProblemText(error: Error): string {
  if (error instanceof ApiProblem && error.status === 409) {
    switch (error.code) {
      case 'status_changed':
        return 'Somebody moved this request while you were looking at it. It now shows where it is; try again if it still needs moving.';
      case 'no_assignee':
        return 'Assign a technician before moving this request into work.';
      case 'cancelled_is_final':
        return 'This request was cancelled. A cancelled request stays closed; file a new one instead.';
      case 'same_status':
        return 'Somebody already moved this request there. It now shows as it is.';
    }
  }
  return error.message;
}
