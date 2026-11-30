import type { UserRole } from '../generated/prisma/enums.js';

/**
 * Who may move a request from which status to which, and nothing else.
 *
 * No database and no HTTP here on purpose. The same rule is asked in three
 * places -- POST /requests/:id/events, the PATCH that assigns, and on week 5
 * the offline sync replaying a technician's queued events -- and a rule that
 * lives in one of them is a rule the other two get wrong. A pure function is
 * also the only kind that can be tested on every pair at once, in
 * milliseconds.
 *
 * The caller looks up the facts (whose request, who is assigned) and passes
 * them in; this module never reads them itself.
 */

/** The order the CHECK in migration 20261130094154_requests lists them in. */
export const REQUEST_STATUSES = [
  'open',
  'assigned',
  'in_progress',
  'done',
  'cancelled',
] as const;

export type RequestStatus = (typeof REQUEST_STATUSES)[number];

export interface TransitionCheck {
  role: UserRole;
  from: RequestStatus;
  to: RequestStatus;
  /** The actor is the request's author. Only a resident's move reads it. */
  actorCreatedRequest: boolean;
  /** The actor is the request's assignee. Only a technician's move reads it. */
  actorIsAssignee: boolean;
  /** The request has somebody assigned, before this move. */
  hasAssignee: boolean;
  /** The text the actor sends with the move. */
  note?: string | null;
}

export type TransitionRefusal =
  | 'same_status'
  | 'cancelled_is_final'
  | 'not_allowed_for_role'
  | 'not_own_request'
  | 'not_assignee'
  | 'no_assignee'
  | 'reason_required';

export type TransitionVerdict =
  | { allowed: true }
  | { allowed: false; reason: TransitionRefusal };

type Move = `${RequestStatus}→${RequestStatus}`;

/**
 * Moves by role, decided with the owner 30.11.2026. The manager is missing on
 * purpose: they may make any move the general rules below allow.
 *
 * A resident cancels their own request while nobody has taken it; after
 * that, a technician may already be on the way. A technician walks their own
 * requests forward and never back: reopening a request is not theirs to
 * decide. Nobody but the manager reopens a done request -- a resident
 * unhappy with the work comments on it, and the manager reads the comment.
 */
const MOVES_BY_ROLE: Partial<Record<UserRole, ReadonlySet<Move>>> = {
  resident: new Set<Move>(['open→cancelled']),
  technician: new Set<Move>(['assigned→in_progress', 'in_progress→done']),
};

/** Statuses that mean somebody is working on it, so somebody must be named. */
const NEEDS_ASSIGNEE: ReadonlySet<RequestStatus> = new Set([
  'assigned',
  'in_progress',
]);

const refuse = (reason: TransitionRefusal): TransitionVerdict => ({
  allowed: false,
  reason,
});

export function checkTransition(check: TransitionCheck): TransitionVerdict {
  const { role, from, to } = check;

  // A move to where it already is would write an event that changes nothing,
  // and the event CHECK refuses it anyway.
  if (from === to) {
    return refuse('same_status');
  }

  // Cancelled is the end for everybody. A request cancelled by mistake is
  // created again: a cancelled one that wakes up would be a request whose
  // history says it ended.
  if (from === 'cancelled') {
    return refuse('cancelled_is_final');
  }

  const allowedMoves = MOVES_BY_ROLE[role];
  if (allowedMoves !== undefined && !allowedMoves.has(`${from}→${to}`)) {
    return refuse('not_allowed_for_role');
  }

  if (role === 'resident' && !check.actorCreatedRequest) {
    return refuse('not_own_request');
  }

  if (role === 'technician' && !check.actorIsAssignee) {
    return refuse('not_assignee');
  }

  if (NEEDS_ASSIGNEE.has(to) && !check.hasAssignee) {
    return refuse('no_assignee');
  }

  // Taking back work that was reported finished is the one move that says
  // somebody was wrong, so it has to say why. The reason is what the
  // technician reads, and what a count of reopened requests is made of.
  if (from === 'done' && (check.note ?? '').trim() === '') {
    return refuse('reason_required');
  }

  return { allowed: true };
}
