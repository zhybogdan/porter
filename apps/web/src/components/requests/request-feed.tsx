'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useId, useState } from 'react';
import { Button } from '@/components/ui/button';
import { exactTime } from '@/lib/request-format';
import {
  COMMENT_MAX,
  commentOnRequest,
  getPhotoLink,
  type MaintenanceRequest,
  type RequestAttachment,
  type RequestEvent,
  requestKeys,
  ROLE_LABEL,
  STATUS_LABEL,
} from '@/lib/requests';

/**
 * A view link lives fifteen minutes (step 33). It is re-read a little before
 * that, so an image on screen never points at a link that has just died.
 */
const PHOTO_LINK_STALE_MS = 10 * 60 * 1000;

/** What happened, in words. The facts are the event's; only the wording is here. */
function whatHappened(event: RequestEvent, technician: (id: string) => string | undefined): string {
  switch (event.type) {
    case 'created':
      return 'filed the request';
    case 'status_changed':
      return event.fromStatus === null || event.toStatus === null
        ? 'changed the status'
        : `moved it from ${STATUS_LABEL[event.fromStatus].toLowerCase()} to ${STATUS_LABEL[event.toStatus].toLowerCase()}`;
    case 'assigned':
      return event.assigneeId === null
        ? 'took the technician off'
        : `assigned it to ${technician(event.assigneeId) ?? 'a technician'}`;
    case 'comment':
      return 'commented';
  }
}

/**
 * The history of a request, read from its events, oldest first, and a box to
 * add a comment. Photos that came with an event are shown under it; the
 * rest, after the history.
 */
export function RequestFeed({
  request,
  timeZone,
  technician,
}: {
  request: MaintenanceRequest;
  timeZone: string | undefined;
  technician: (id: string) => string | undefined;
}) {
  const byEvent = new Map<string, RequestAttachment[]>();
  const loose: RequestAttachment[] = [];
  for (const photo of request.attachments) {
    if (photo.requestEventId === null) loose.push(photo);
    else byEvent.set(photo.requestEventId, [...(byEvent.get(photo.requestEventId) ?? []), photo]);
  }

  return (
    <section aria-labelledby="request-history" className="flex flex-col gap-3">
      <h3 id="request-history" className="text-sm font-medium text-muted-foreground">
        History
      </h3>
      <ol className="flex flex-col gap-3 border-l pl-4">
        {request.events.map((event) => (
          <li key={event.id} className="flex flex-col gap-1 text-sm">
            <p>
              <span className="font-medium">{event.actor.fullName}</span>{' '}
              <span className="text-muted-foreground">({ROLE_LABEL[event.actor.role]})</span>{' '}
              {whatHappened(event, technician)}
            </p>
            <p className="font-mono text-xs text-muted-foreground">
              <time dateTime={event.occurredAt}>{exactTime(event.occurredAt, timeZone)}</time>
            </p>
            {event.note && (
              <p className="rounded-md bg-muted/40 px-3 py-2 whitespace-pre-line">{event.note}</p>
            )}
            {byEvent.has(event.id) && <Photos photos={byEvent.get(event.id) ?? []} timeZone={timeZone} />}
          </li>
        ))}
      </ol>

      {loose.length > 0 && (
        <div className="flex flex-col gap-2">
          <h3 className="text-sm font-medium text-muted-foreground">Photos</h3>
          <Photos photos={loose} timeZone={timeZone} />
        </div>
      )}

      <CommentBox requestId={request.id} />
    </section>
  );
}

function Photos({ photos, timeZone }: { photos: RequestAttachment[]; timeZone: string | undefined }) {
  return (
    <ul className="flex flex-wrap gap-2">
      {photos.map((photo) => (
        <li key={photo.id}>
          <Photo photo={photo} timeZone={timeZone} />
        </li>
      ))}
    </ul>
  );
}

/**
 * One photo, through a temporary link asked for when it is shown. The link
 * sits in the query cache under `['requests']`, which signing out clears:
 * after that the page has no link and gets no new one. A link copied
 * before still opens until it expires -- accepted with the owner 17.12.2026.
 */
function Photo({ photo, timeZone }: { photo: RequestAttachment; timeZone: string | undefined }) {
  const link = useQuery({
    queryKey: requestKeys.photo(photo.id),
    queryFn: () => getPhotoLink(photo.id),
    staleTime: PHOTO_LINK_STALE_MS,
    refetchInterval: PHOTO_LINK_STALE_MS,
  });
  const taken = photo.confirmedAt ?? photo.createdAt;
  const label = `Photo of ${exactTime(taken, timeZone)}`;

  if (link.isPending) {
    return <div className="size-24 animate-pulse rounded-md bg-muted" aria-label={`${label}, loading`} role="img" />;
  }
  if (link.isError) {
    return (
      <button
        type="button"
        onClick={() => void link.refetch()}
        className="flex size-24 items-center justify-center rounded-md border p-2 text-center text-xs text-destructive"
      >
        Photo did not load. Retry
      </button>
    );
  }
  return (
    <a
      href={link.data.url}
      target="_blank"
      rel="noreferrer"
      className="block overflow-hidden rounded-md border"
    >
      {/* A plain img: the link is signed and short-lived, there is nothing
          for an image optimizer to cache, and it would need the storage
          host allowed in the config. */}
      <img src={link.data.url} alt={label} className="size-24 object-cover" />
      <span className="sr-only"> (opens in a new tab)</span>
    </a>
  );
}

function CommentBox({ requestId }: { requestId: string }) {
  const queryClient = useQueryClient();
  const id = useId();
  const [note, setNote] = useState('');

  const send = useMutation({
    mutationFn: (text: string) => commentOnRequest(requestId, text),
    onSuccess: () => setNote(''),
    onSettled: () => queryClient.invalidateQueries({ queryKey: requestKeys.detail(requestId) }),
  });

  const text = note.trim();
  const tooLong = note.length > COMMENT_MAX;

  return (
    <form
      className="flex flex-col gap-2"
      onSubmit={(event) => {
        event.preventDefault();
        if (text !== '' && !tooLong) send.mutate(text);
      }}
    >
      <label htmlFor={`${id}-comment`} className="text-sm font-medium">
        Comment
      </label>
      <textarea
        id={`${id}-comment`}
        value={note}
        onChange={(event) => setNote(event.target.value)}
        rows={3}
        aria-invalid={tooLong || undefined}
        aria-describedby={tooLong ? `${id}-comment-error` : undefined}
        className="w-full rounded-md border border-input bg-transparent px-3 py-2 text-sm shadow-xs outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 aria-invalid:border-destructive dark:bg-input/30"
        placeholder="Seen by the resident and the technician too"
      />
      {tooLong && (
        <p id={`${id}-comment-error`} className="text-sm text-destructive">
          Keep the comment to {COMMENT_MAX} characters or fewer.
        </p>
      )}
      {send.isError && (
        <p role="alert" className="text-sm text-destructive">
          {send.error.message}
        </p>
      )}
      <Button type="submit" size="sm" variant="secondary" className="self-start" disabled={send.isPending || text === '' || tooLong}>
        {send.isPending ? 'Sending…' : 'Add comment'}
      </Button>
    </form>
  );
}
