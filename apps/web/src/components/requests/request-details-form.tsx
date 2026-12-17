'use client';

import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useId, useState } from 'react';
import { Button } from '@/components/ui/button';
import { Field, FieldDescription, FieldGroup, FieldLabel } from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import { NativeSelect, NativeSelectOption } from '@/components/ui/native-select';
import { useTechnicians } from '@/lib/lookups';
import { ApiProblem } from '@/lib/problem';
import { fromLocalInput, toLocalInput } from '@/lib/request-format';
import {
  changeProblemText,
  PRIORITIES,
  type RequestChanges,
  type RequestPriority,
  requestKeys,
  updateRequest,
  type VersionedRequest,
} from '@/lib/requests';

/** No technician, as a select value: a select cannot hold `null`. */
const NOBODY = '';

/**
 * Technician, priority and due date, changed together on the version the
 * manager opened the form with.
 *
 * The form takes a copy of the request when it opens and keeps it: the card
 * behind it may be re-read meanwhile (a comment, a status move, the window
 * regaining focus), and a form that followed those re-reads would throw away
 * what the manager picked. The copy's ETag goes out as `If-Match`, so if the
 * request did change, the save is refused with 412 instead of overwriting
 * it -- the same rule as the buildings' form.
 */
export function RequestDetailsForm({
  opened,
  timeZone,
  onDone,
  onReloadLatest,
}: {
  /** The request as it was when the form opened. */
  opened: VersionedRequest;
  /** The building's, so the date is typed in the residents' clock. */
  timeZone: string;
  onDone: () => void;
  onReloadLatest: () => void;
}) {
  const queryClient = useQueryClient();
  const technicians = useTechnicians();
  const ids = useId();
  const { request, etag } = opened;

  const initial = {
    assignedToId: request.assignedToId ?? NOBODY,
    priority: request.priority,
    dueAt: request.dueAt === null ? '' : toLocalInput(request.dueAt, timeZone),
  };
  const [assignedToId, setAssignedToId] = useState(initial.assignedToId);
  const [priority, setPriority] = useState<RequestPriority>(initial.priority);
  const [dueAt, setDueAt] = useState(initial.dueAt);
  const [nothingChanged, setNothingChanged] = useState(false);

  const save = useMutation({
    mutationFn: (changes: RequestChanges) => updateRequest(request.id, etag, changes),
    onSuccess: (saved) => {
      queryClient.setQueryData(requestKeys.detail(request.id), saved);
      onDone();
    },
    // The lists and counters follow an assignment; a 412 means the card is old.
    onSettled: () => queryClient.invalidateQueries({ queryKey: requestKeys.all }),
  });

  function submit(event: React.FormEvent<HTMLFormElement>): void {
    event.preventDefault();
    const changes: RequestChanges = {};
    if (assignedToId !== initial.assignedToId) {
      changes.assignedToId = assignedToId === NOBODY ? null : assignedToId;
    }
    if (priority !== initial.priority) changes.priority = priority;
    if (dueAt !== initial.dueAt) changes.dueAt = dueAt === '' ? null : fromLocalInput(dueAt, timeZone);

    // The API answers an empty change with 422; saying so here is kinder.
    if (Object.keys(changes).length === 0) {
      setNothingChanged(true);
      return;
    }
    setNothingChanged(false);
    save.mutate(changes);
  }

  const stale = save.error instanceof ApiProblem && save.error.status === 412;
  // A technician who has since left the list is still shown, by id, rather
  // than silently becoming "nobody" in the select.
  const listed = technicians.data ?? [];
  const missing = request.assignedToId !== null && !listed.some((t) => t.id === request.assignedToId);

  return (
    <form onSubmit={submit} aria-label="Change technician, priority and date" className="flex flex-col gap-4 rounded-md border p-3">
      <FieldGroup className="gap-4">
        <Field>
          <FieldLabel htmlFor={`${ids}-technician`}>Technician</FieldLabel>
          <NativeSelect
            id={`${ids}-technician`}
            // The button that opened the form is gone; without this, focus
            // falls to the top of the page.
            autoFocus
            className="w-full"
            value={assignedToId}
            onChange={(e) => setAssignedToId(e.target.value)}
            disabled={technicians.isPending}
          >
            <NativeSelectOption value={NOBODY}>Nobody</NativeSelectOption>
            {listed.map((t) => (
              <NativeSelectOption key={t.id} value={t.id}>
                {t.fullName}
              </NativeSelectOption>
            ))}
            {missing && request.assignedToId !== null && (
              <NativeSelectOption value={request.assignedToId}>A technician no longer listed</NativeSelectOption>
            )}
          </NativeSelect>
          {technicians.isError && (
            <FieldDescription className="text-destructive">
              The list of technicians did not load: {technicians.error.message}
            </FieldDescription>
          )}
        </Field>

        <Field>
          <FieldLabel htmlFor={`${ids}-priority`}>Priority</FieldLabel>
          <NativeSelect
            id={`${ids}-priority`}
            className="w-full"
            value={priority}
            onChange={(e) => setPriority(e.target.value as RequestPriority)}
          >
            {PRIORITIES.map((p) => (
              <NativeSelectOption key={p} value={p}>
                {p}
              </NativeSelectOption>
            ))}
          </NativeSelect>
        </Field>

        <Field>
          <FieldLabel htmlFor={`${ids}-due`}>Due</FieldLabel>
          <Input
            id={`${ids}-due`}
            type="datetime-local"
            value={dueAt}
            onChange={(e) => setDueAt(e.target.value)}
            aria-describedby={`${ids}-due-hint`}
          />
          <FieldDescription id={`${ids}-due-hint`}>
            In the building’s time, {timeZone}. Leave empty for no date.
          </FieldDescription>
        </Field>
      </FieldGroup>

      {nothingChanged && (
        <p role="status" className="text-sm text-muted-foreground">
          Nothing changed yet.
        </p>
      )}

      {save.isError && (
        <div role="alert" className="flex flex-col items-start gap-2 text-sm text-destructive">
          <p>{changeProblemText(save.error)}</p>
          {stale && (
            // `type="button"`: inside the form a button without a type submits
            // it, and the stale values would earn a second 412.
            <Button type="button" variant="outline" size="sm" onClick={onReloadLatest}>
              Load the latest version
            </Button>
          )}
        </div>
      )}

      <div className="flex gap-2">
        <Button type="submit" size="sm" disabled={save.isPending || stale}>
          {save.isPending ? 'Saving…' : 'Save'}
        </Button>
        <Button type="button" variant="ghost" size="sm" onClick={onDone}>
          Cancel
        </Button>
      </div>
    </form>
  );
}
