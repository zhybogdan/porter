'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import Link from 'next/link';
import { useEffect, useRef, useState } from 'react';
import { Button } from '@/components/ui/button';
import { dueText, exactTime, placeOf } from '@/lib/request-format';
import {
  getRequest,
  isOverdue,
  MANAGER_MOVES,
  moveProblemText,
  moveRequest,
  requestKeys,
  type RequestStatus,
  STATUS_LABEL,
} from '@/lib/requests';
import { cn } from '@/lib/utils';

export interface PanelLookups {
  building: (id: string) => { name: string; timezone: string } | undefined;
  technician: (id: string) => string | undefined;
  unit: (id: string) => string | undefined;
}

/**
 * The request open beside the list. Step 36 gives it what the list needs to
 * be worked: the facts and the status moves. The history, comments,
 * assignment, priority and due date come on step 37.
 */
export function RequestPanel({
  id,
  closeHref,
  lookups,
  now,
  focusOnOpen,
}: {
  id: string;
  closeHref: string;
  lookups: PanelLookups;
  now: number;
  /** Move focus to the heading when opened: on a phone, where the list is gone. */
  focusOnOpen: boolean;
}) {
  const queryClient = useQueryClient();
  const heading = useRef<HTMLHeadingElement>(null);
  const [confirmingCancel, setConfirmingCancel] = useState(false);

  const request = useQuery({ queryKey: requestKeys.detail(id), queryFn: () => getRequest(id) });

  const move = useMutation({
    mutationFn: (to: RequestStatus) => moveRequest(id, to),
    // Success or refusal, the lists, the counters and this request are all
    // re-read: a refusal for `status_changed` means what is on screen is old.
    onSettled: () => queryClient.invalidateQueries({ queryKey: requestKeys.all }),
    onSuccess: () => setConfirmingCancel(false),
  });

  // A new request opened: forget the last one's question and error.
  const { reset } = move;
  useEffect(() => {
    setConfirmingCancel(false);
    reset();
  }, [id, reset]);

  useEffect(() => {
    if (focusOnOpen && request.isSuccess) heading.current?.focus();
  }, [focusOnOpen, request.isSuccess, id]);

  if (request.isPending) {
    return <p className="text-muted-foreground">Loading the request…</p>;
  }

  if (request.isError) {
    return (
      <div role="alert" className="flex flex-col items-start gap-3 text-destructive">
        <p>{request.error.message}</p>
        <div className="flex gap-2">
          <Button variant="outline" size="sm" onClick={() => void request.refetch()}>
            Try again
          </Button>
          <Button variant="ghost" size="sm" asChild>
            <Link href={closeHref} scroll={false}>
              Close
            </Link>
          </Button>
        </div>
      </div>
    );
  }

  const r = request.data;
  const building = lookups.building(r.propertyId);
  const late = isOverdue(r, now);
  const moves = MANAGER_MOVES[r.status];
  const forward = moves.filter((m) => m.to !== 'cancelled');
  const canCancel = moves.some((m) => m.to === 'cancelled');

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-start justify-between gap-3">
        <ul aria-label="State" className="flex flex-wrap gap-2 font-mono text-xs">
          {late && (
            <li className="rounded bg-destructive/15 px-2 py-0.5 text-destructive">
              {dueText(r.dueAt, true, now)}
            </li>
          )}
          <li
            className={cn(
              'rounded border px-2 py-0.5',
              r.priority === 'urgent' && 'border-destructive/50 text-destructive',
              r.priority === 'high' && 'border-warning/50 text-warning',
            )}
          >
            {r.priority}
          </li>
          <li className="rounded border px-2 py-0.5">{STATUS_LABEL[r.status].toLowerCase()}</li>
        </ul>
        <Link
          href={closeHref}
          scroll={false}
          className="-mt-1 shrink-0 rounded-md px-2 py-1 text-sm text-muted-foreground hover:text-foreground"
        >
          Close<span className="sr-only"> the request</span>
        </Link>
      </div>

      <h2 ref={heading} tabIndex={-1} className="text-xl leading-snug font-semibold outline-none">
        {r.title}
      </h2>

      <dl className="grid grid-cols-[7rem_1fr] gap-x-3 gap-y-2 text-sm">
        <dt className="text-muted-foreground">Where</dt>
        <dd>{placeOf(r, building?.name, r.unitId ? lookups.unit(r.unitId) : undefined)}</dd>
        <dt className="text-muted-foreground">Technician</dt>
        <dd>
          {r.assignedToId === null ? (
            <span className="text-warning">Nobody yet</span>
          ) : (
            (lookups.technician(r.assignedToId) ?? 'A technician')
          )}
        </dd>
        <dt className="text-muted-foreground">Due</dt>
        <dd className={cn('font-mono', late && 'text-destructive')}>
          {r.dueAt === null ? 'no date' : exactTime(r.dueAt, building?.timezone)}
        </dd>
        <dt className="text-muted-foreground">Filed</dt>
        <dd className="font-mono">{exactTime(r.createdAt, building?.timezone)}</dd>
      </dl>

      {r.description && <p className="text-sm whitespace-pre-line">{r.description}</p>}

      {(forward.length > 0 || canCancel) && (
        <div className="flex flex-col gap-2">
          {forward.length > 0 && (
            <div className="flex flex-wrap gap-2">
              {forward.map(({ to, label }) => (
                <Button
                  key={to}
                  variant="secondary"
                  className="flex-1"
                  disabled={move.isPending}
                  onClick={() => move.mutate(to)}
                >
                  {label}
                </Button>
              ))}
            </div>
          )}

          {canCancel && !confirmingCancel && (
            <Button
              variant="ghost"
              className="self-start text-muted-foreground"
              disabled={move.isPending}
              onClick={() => setConfirmingCancel(true)}
            >
              Cancel the request
            </Button>
          )}

          {confirmingCancel && (
            <div role="group" aria-label="Confirm cancelling" className="flex flex-col gap-2 rounded-md border p-3">
              <p className="text-sm">A cancelled request stays closed for good. Cancel it?</p>
              <div className="flex gap-2">
                <Button
                  variant="destructive"
                  size="sm"
                  disabled={move.isPending}
                  onClick={() => move.mutate('cancelled')}
                >
                  Yes, cancel it
                </Button>
                <Button variant="outline" size="sm" onClick={() => setConfirmingCancel(false)}>
                  Keep it
                </Button>
              </div>
            </div>
          )}
        </div>
      )}

      {move.isError && (
        <p role="alert" className="text-sm text-destructive">
          {moveProblemText(move.error)}
        </p>
      )}
    </div>
  );
}
