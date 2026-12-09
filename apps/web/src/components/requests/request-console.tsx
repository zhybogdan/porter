'use client';

import { useInfiniteQuery, useQuery } from '@tanstack/react-query';
import Link from 'next/link';
import { usePathname, useRouter, useSearchParams } from 'next/navigation';
import { useEffect, useId, useMemo, useState } from 'react';
import { Button } from '@/components/ui/button';
import { NativeSelect, NativeSelectOption } from '@/components/ui/native-select';
import { namesById, useBuildings, useTechnicians, useUnitLabels } from '@/lib/lookups';
import { dueText, placeOf, useNow } from '@/lib/request-format';
import {
  ACTIVE_STATUSES,
  byUrgency,
  getRequestCounts,
  isOverdue,
  listRequests,
  type RequestCounts,
  type RequestFilters,
  requestKeys,
  type RequestStatus,
  type RequestSummary,
  STATUS_LABEL,
} from '@/lib/requests';
import { cn } from '@/lib/utils';
import { type PanelLookups, RequestPanel } from './request-panel';

/** Wide enough for the menu, the list and the open request side by side: Tailwind's `xl`. */
const SIDE_BY_SIDE = '(min-width: 1280px)';

function useSideBySide(): boolean {
  const [wide, setWide] = useState(true);
  useEffect(() => {
    const query = window.matchMedia(SIDE_BY_SIDE);
    setWide(query.matches);
    const update = () => setWide(query.matches);
    query.addEventListener('change', update);
    return () => query.removeEventListener('change', update);
  }, []);
  return wide;
}

/**
 * The manager's requests screen, A · Dispatch: what is on fire on top, the
 * work grouped by status below, the request picked open on the right.
 *
 * The groups are one list, not one call per status. The API answers "the
 * requests in work" in one page, newest first; the screen sorts them into
 * groups. A request moved in another tab lands in its new group on the next
 * read of that one list, with no two calls to keep in step.
 *
 * Everything the screen is narrowed to lives in the URL: the building, the
 * technician and the open request. A reload, the back button and a link
 * sent to a colleague all land on the same view.
 */
export function RequestConsole() {
  const router = useRouter();
  const pathname = usePathname();
  const params = useSearchParams();
  const now = useNow();
  const sideBySide = useSideBySide();

  const filters: RequestFilters = {
    property: params.get('property') ?? undefined,
    assignee: params.get('assignee') ?? undefined,
  };
  const openId = params.get('request') ?? undefined;

  /** This page's URL with some parameters changed; `null` removes one. */
  function hrefWith(changes: Record<string, string | null>): string {
    const next = new URLSearchParams(params.toString());
    for (const [key, value] of Object.entries(changes)) {
      if (value === null || value === '') next.delete(key);
      else next.set(key, value);
    }
    const query = next.toString();
    return query ? `${pathname}?${query}` : pathname;
  }

  const buildings = useBuildings();
  const technicians = useTechnicians();

  const active = useInfiniteQuery({
    queryKey: requestKeys.list('active', filters),
    queryFn: ({ pageParam }) => listRequests('active', filters, pageParam),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (last) => last.nextCursor ?? undefined,
  });

  const counts = useQuery({
    queryKey: requestKeys.counts(filters.property),
    queryFn: () => getRequestCounts(filters.property),
  });

  const [closedOpen, setClosedOpen] = useState(false);
  const closed = useInfiniteQuery({
    queryKey: requestKeys.list('closed', filters),
    queryFn: ({ pageParam }) => listRequests('closed', filters, pageParam),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (last) => last.nextCursor ?? undefined,
    // Folded by default: a closed request is not on fire, and nobody pays
    // for a list they did not open.
    enabled: closedOpen,
  });

  const activeRows = useMemo(() => active.data?.pages.flatMap((p) => p.items) ?? [], [active.data]);
  const closedRows = useMemo(() => closed.data?.pages.flatMap((p) => p.items) ?? [], [closed.data]);

  const buildingById = useMemo(
    () => new Map((buildings.data ?? []).map((b) => [b.id, b])),
    [buildings.data],
  );
  const technicianNames = useMemo(
    () => namesById(technicians.data, (t) => t.fullName),
    [technicians.data],
  );
  const propertiesOnScreen = useMemo(
    () => [...new Set([...activeRows, ...closedRows].map((r) => r.propertyId))].sort(),
    [activeRows, closedRows],
  );
  const unitLabels = useUnitLabels(propertiesOnScreen);

  const lookups: PanelLookups = {
    building: (id) => buildingById.get(id),
    technician: (id) => technicianNames.get(id),
    unit: (id) => unitLabels.get(id),
  };

  const groups = ACTIVE_STATUSES.map((status) => ({
    status,
    rows: activeRows.filter((r) => r.status === status).sort(byUrgency(now)),
  }));

  const filtered = filters.property !== undefined || filters.assignee !== undefined;
  const scope = filters.property
    ? `in ${buildingById.get(filters.property)?.name ?? 'this building'}`
    : 'in all buildings';

  const rowProps = { lookups, now, openId, hrefWith };
  const showList = sideBySide || openId === undefined;

  return (
    <div className="flex flex-col gap-5 xl:flex-row xl:items-start">
      <div className={cn('@container flex min-w-0 flex-1 flex-col gap-5', !showList && 'hidden')}>
        <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
          <h1 className="text-2xl font-semibold">Requests</h1>
          {counts.data && (
            <p className="text-muted-foreground">
              {counts.data.active} in work {scope}
            </p>
          )}
        </div>

        <Filters
          filters={filters}
          buildings={buildings.data ?? []}
          technicians={technicians.data ?? []}
          onChange={(changes) => router.replace(hrefWith(changes), { scroll: false })}
        />

        <Counters counts={counts.data} error={counts.error} scope={scope} />

        {active.isPending && <p className="text-muted-foreground">Loading requests…</p>}

        {active.isError && (
          <div role="alert" className="flex flex-wrap items-center gap-2 text-destructive">
            <p>{active.error.message}</p>
            <Button variant="outline" size="sm" onClick={() => void active.refetch()}>
              Try again
            </Button>
          </div>
        )}

        {active.isSuccess && activeRows.length === 0 && (
          <div className="rounded-md border border-dashed p-8 text-center">
            <p className="font-medium">
              {filtered ? 'No requests in work match these filters.' : 'Nothing in work right now.'}
            </p>
            <p className="text-sm text-muted-foreground">
              {filtered
                ? 'Choose another building or technician, or clear the filters.'
                : 'Requests residents file show up here as they come in.'}
            </p>
          </div>
        )}

        {activeRows.length > 0 &&
          groups.map(({ status, rows }) => (
            <RequestGroup key={status} title={STATUS_LABEL[status]} rows={rows} {...rowProps} />
          ))}

        {active.hasNextPage && (
          <Button
            variant="outline"
            className="self-center"
            disabled={active.isFetchingNextPage}
            onClick={() => void active.fetchNextPage()}
          >
            {active.isFetchingNextPage ? 'Loading…' : 'Show more'}
          </Button>
        )}

        <section aria-labelledby="closed-heading" className="flex flex-col gap-2">
          <h2 id="closed-heading">
            <button
              type="button"
              aria-expanded={closedOpen}
              aria-controls="closed-list"
              onClick={() => setClosedOpen((open) => !open)}
              className="flex items-center gap-2 rounded-md text-xs font-semibold tracking-wider text-muted-foreground uppercase hover:text-foreground"
            >
              <span aria-hidden="true">{closedOpen ? '▾' : '▸'}</span>
              Done and cancelled
            </button>
          </h2>
          <div id="closed-list" hidden={!closedOpen} className="flex flex-col gap-2">
            {closed.isPending && closedOpen && (
              <p className="text-sm text-muted-foreground">Loading closed requests…</p>
            )}
            {closed.isError && (
              <p role="alert" className="text-sm text-destructive">
                {closed.error.message}
              </p>
            )}
            {closed.isSuccess && closedRows.length === 0 && (
              <p className="text-sm text-muted-foreground">No closed requests yet.</p>
            )}
            {closedRows.length > 0 && (
              <ul className="flex flex-col">
                {closedRows.map((row) => (
                  <RequestRow key={row.id} row={row} {...rowProps} />
                ))}
              </ul>
            )}
            {closed.hasNextPage && (
              <Button
                variant="outline"
                size="sm"
                className="self-center"
                disabled={closed.isFetchingNextPage}
                onClick={() => void closed.fetchNextPage()}
              >
                {closed.isFetchingNextPage ? 'Loading…' : 'Show more'}
              </Button>
            )}
          </div>
        </section>
      </div>

      {openId !== undefined && (
        <aside
          aria-label="Open request"
          className="rounded-lg border bg-sidebar p-5 xl:sticky xl:top-6 xl:w-96 xl:shrink-0"
        >
          <RequestPanel
            id={openId}
            closeHref={hrefWith({ request: null })}
            lookups={lookups}
            now={now}
            focusOnOpen={!sideBySide}
          />
        </aside>
      )}
    </div>
  );
}

function Filters({
  filters,
  buildings,
  technicians,
  onChange,
}: {
  filters: RequestFilters;
  buildings: { id: string; name: string }[];
  technicians: { id: string; fullName: string }[];
  onChange: (changes: Record<string, string | null>) => void;
}) {
  const buildingId = useId();
  const technicianId = useId();

  return (
    <div className="flex flex-wrap items-end gap-3">
      <div className="flex flex-col gap-1.5">
        <label htmlFor={buildingId} className="text-xs text-muted-foreground">
          Building
        </label>
        <NativeSelect
          id={buildingId}
          value={filters.property ?? ''}
          // The open request may not be in the new building: close it.
          onChange={(e) => onChange({ property: e.target.value, request: null })}
        >
          <NativeSelectOption value="">All buildings</NativeSelectOption>
          {buildings.map((b) => (
            <NativeSelectOption key={b.id} value={b.id}>
              {b.name}
            </NativeSelectOption>
          ))}
        </NativeSelect>
      </div>
      <div className="flex flex-col gap-1.5">
        <label htmlFor={technicianId} className="text-xs text-muted-foreground">
          Technician
        </label>
        <NativeSelect
          id={technicianId}
          value={filters.assignee ?? ''}
          onChange={(e) => onChange({ assignee: e.target.value, request: null })}
        >
          <NativeSelectOption value="">Everyone</NativeSelectOption>
          {technicians.map((t) => (
            <NativeSelectOption key={t.id} value={t.id}>
              {t.fullName}
            </NativeSelectOption>
          ))}
        </NativeSelect>
      </div>
      {(filters.property !== undefined || filters.assignee !== undefined) && (
        <Button variant="ghost" onClick={() => onChange({ property: null, assignee: null })}>
          Clear filters
        </Button>
      )}
    </div>
  );
}

/**
 * What needs a manager's eye, counted by the API. They follow the building
 * filter, not the technician one: "nobody assigned" counted for one
 * technician would always be zero.
 */
function Counters({
  counts,
  error,
  scope,
}: {
  counts: RequestCounts | undefined;
  error: Error | null;
  scope: string;
}) {
  if (error) {
    return (
      <p role="alert" className="text-sm text-destructive">
        The counters could not be loaded: {error.message}
      </p>
    );
  }

  const tiles = [
    {
      value: counts?.overdue,
      label: 'overdue',
      tone: 'border-destructive/40 bg-destructive/10',
      number: 'text-destructive',
    },
    {
      value: counts?.unassigned,
      label: 'waiting for a technician',
      tone: 'border-warning/40 bg-warning/10',
      number: 'text-warning',
    },
    { value: counts?.urgent, label: 'urgent', tone: 'bg-card', number: '' },
  ];

  return (
    <section aria-label={`Needs attention ${scope}`}>
      <ul className="grid grid-cols-3 gap-2 @xl:gap-3">
        {tiles.map(({ value, label, tone, number }) => (
          <li
            key={label}
            className={cn('rounded-lg border px-3 py-3 text-sm leading-snug @xl:px-4 @xl:py-3.5 @xl:text-base', value ? tone : 'bg-card')}
          >
            <span className={cn('block font-mono text-2xl @xl:text-3xl', value ? number : 'text-muted-foreground')}>
              {value ?? '–'}
            </span>
            {label}
          </li>
        ))}
      </ul>
    </section>
  );
}

interface RowProps {
  lookups: PanelLookups;
  now: number;
  openId: string | undefined;
  hrefWith: (changes: Record<string, string | null>) => string;
}

function RequestGroup({ title, rows, ...rowProps }: { title: string; rows: RequestSummary[] } & RowProps) {
  const headingId = useId();
  return (
    <section aria-labelledby={headingId} className="flex flex-col">
      <h2 id={headingId} className="mb-1.5 text-xs font-semibold tracking-wider text-muted-foreground uppercase">
        {title} · {rows.length}
      </h2>
      {rows.length === 0 ? (
        <p className="px-2.5 py-2 text-sm text-muted-foreground">None.</p>
      ) : (
        <ul className="flex flex-col">
          {rows.map((row) => (
            <RequestRow key={row.id} row={row} {...rowProps} />
          ))}
        </ul>
      )}
    </section>
  );
}

/** The status dot: hollow while waiting, filled once work has started. */
const DOT: Record<RequestStatus, string> = {
  open: 'border-warning',
  assigned: 'border-chart-2',
  in_progress: 'border-chart-2 bg-chart-2',
  done: 'border-success bg-success',
  cancelled: 'border-muted-foreground',
};

function RequestRow({ row, lookups, now, openId, hrefWith }: { row: RequestSummary } & RowProps) {
  const building = lookups.building(row.propertyId);
  const late = isOverdue(row, now);
  const who = row.assignedToId === null ? undefined : lookups.technician(row.assignedToId);
  const selected = row.id === openId;

  return (
    <li>
      <Link
        href={hrefWith({ request: selected ? null : row.id })}
        scroll={false}
        aria-current={selected ? 'true' : undefined}
        className={cn(
          'grid grid-cols-[0.75rem_minmax(0,1fr)_auto] items-center gap-x-3 gap-y-0.5 rounded-md border-b border-border/60 px-2.5 py-2.5 hover:bg-accent/60',
          '@2xl:grid-cols-[0.75rem_minmax(0,1fr)_9rem_7.5rem_4.5rem]',
          selected && 'bg-accent',
        )}
      >
        <span aria-hidden="true" className={cn('size-2.5 rounded-full border-2', DOT[row.status])} />
        <span className="truncate">
          <span className="font-medium">{row.title}</span>
          <span className="text-muted-foreground">
            {' · '}
            {placeOf(row, building?.name, row.unitId ? lookups.unit(row.unitId) : undefined)}
          </span>
        </span>
        <span
          className={cn(
            'col-start-2 row-start-2 truncate text-sm @2xl:col-start-auto @2xl:row-start-auto',
            row.assignedToId === null ? 'text-warning' : 'text-muted-foreground @2xl:text-foreground/80',
          )}
        >
          <span className="sr-only">, </span>
          {row.assignedToId === null ? 'Unassigned' : (who ?? 'A technician')}
        </span>
        <span
          className={cn(
            'col-start-3 row-start-2 text-right font-mono text-xs @2xl:col-start-auto @2xl:row-start-auto @2xl:text-left',
            late ? 'text-destructive' : 'text-muted-foreground',
          )}
        >
          <span className="sr-only">, due </span>
          {dueText(row.dueAt, late, now, building?.timezone)}
        </span>
        <span
          className={cn(
            'col-start-3 row-start-1 text-right font-mono text-xs @2xl:col-start-auto @2xl:row-start-auto',
            row.priority === 'urgent'
              ? 'text-destructive'
              : row.priority === 'high'
                ? 'text-warning'
                : 'text-muted-foreground',
          )}
        >
          <span className="sr-only">, priority </span>
          {row.priority}
        </span>
      </Link>
    </li>
  );
}
