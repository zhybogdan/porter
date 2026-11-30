import { describe, expect, it } from 'vitest';
import type { UserRole } from '../generated/prisma/enums.js';
import {
  checkTransition,
  REQUEST_STATUSES,
  type RequestStatus,
  type TransitionCheck,
} from './request-transitions.js';

const ROLES: readonly UserRole[] = ['manager', 'technician', 'resident'];

/**
 * Every move each role may make when everything else is in its favour: the
 * request is the resident's own, the technician is its assignee, somebody is
 * assigned and a reason is given. Written out by hand rather than computed,
 * so a mistake in the module cannot reappear here and agree with itself.
 * Decided with the owner 30.11.2026.
 */
const ALLOWED: Record<UserRole, readonly string[]> = {
  resident: ['open→cancelled'],
  technician: ['assigned→in_progress', 'in_progress→done'],
  manager: [
    'open→assigned',
    'open→in_progress',
    'open→done',
    'open→cancelled',
    'assigned→open',
    'assigned→in_progress',
    'assigned→done',
    'assigned→cancelled',
    'in_progress→open',
    'in_progress→assigned',
    'in_progress→done',
    'in_progress→cancelled',
    'done→open',
    'done→assigned',
    'done→in_progress',
    'done→cancelled',
  ],
};

function favourable(
  role: UserRole,
  from: RequestStatus,
  to: RequestStatus,
): TransitionCheck {
  return {
    role,
    from,
    to,
    actorCreatedRequest: true,
    actorIsAssignee: true,
    hasAssignee: true,
    note: 'Still leaking under the sink',
  };
}

describe('request transitions', () => {
  // 3 roles x 5 x 5 statuses = 75 pairs, each one asserted, not three
  // happy paths: a rule that is too generous shows up only on a pair nobody
  // thought to try.
  for (const role of ROLES) {
    for (const from of REQUEST_STATUSES) {
      for (const to of REQUEST_STATUSES) {
        const expected = ALLOWED[role].includes(`${from}→${to}`);

        it(`${role}: ${from} → ${to} is ${expected ? 'allowed' : 'refused'}`, () => {
          expect(checkTransition(favourable(role, from, to)).allowed).toBe(
            expected,
          );
        });
      }
    }
  }

  it('names why a move is refused', () => {
    expect(checkTransition(favourable('manager', 'open', 'open'))).toEqual({
      allowed: false,
      reason: 'same_status',
    });
    expect(
      checkTransition(favourable('manager', 'cancelled', 'open')),
    ).toEqual({ allowed: false, reason: 'cancelled_is_final' });
    expect(
      checkTransition(favourable('resident', 'assigned', 'cancelled')),
    ).toEqual({ allowed: false, reason: 'not_allowed_for_role' });
  });

  it('refuses a resident cancelling somebody else’s request', () => {
    expect(
      checkTransition({
        ...favourable('resident', 'open', 'cancelled'),
        actorCreatedRequest: false,
      }),
    ).toEqual({ allowed: false, reason: 'not_own_request' });
  });

  it('refuses a technician moving a request assigned to somebody else', () => {
    for (const [from, to] of [
      ['assigned', 'in_progress'],
      ['in_progress', 'done'],
    ] as const) {
      expect(
        checkTransition({
          ...favourable('technician', from, to),
          actorIsAssignee: false,
        }),
      ).toEqual({ allowed: false, reason: 'not_assignee' });
    }
  });

  it('refuses reopening a done request without a reason', () => {
    for (const to of ['open', 'assigned', 'in_progress', 'cancelled'] as const) {
      for (const note of [undefined, null, '', '   ']) {
        expect(
          checkTransition({ ...favourable('manager', 'done', to), note }),
        ).toEqual({ allowed: false, reason: 'reason_required' });
      }
    }
  });

  it('does not ask for a reason anywhere else', () => {
    expect(
      checkTransition({
        ...favourable('manager', 'open', 'cancelled'),
        note: undefined,
      }),
    ).toEqual({ allowed: true });
  });

  it('refuses assigned or in progress with nobody assigned', () => {
    for (const to of ['assigned', 'in_progress'] as const) {
      expect(
        checkTransition({
          ...favourable('manager', 'open', to),
          hasAssignee: false,
        }),
      ).toEqual({ allowed: false, reason: 'no_assignee' });
    }

    expect(
      checkTransition({
        ...favourable('manager', 'open', 'done'),
        hasAssignee: false,
      }),
    ).toEqual({ allowed: true });
  });
});
