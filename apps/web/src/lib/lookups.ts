import type { components } from '@porter/contract';
import { useQueries, useQuery } from '@tanstack/react-query';
import { api } from './api';
import { callApi } from './problem';

type Property = components['schemas']['Property'];
type Technician = components['schemas']['Technician'];
type Unit = components['schemas']['Unit'];

/**
 * Names for the ids a request carries. The request list gives
 * `propertyId`, `unitId` and `assignedToId` only (decided with the owner
 * 09.12.2026: the web looks the names up, the API stays as it is), so the
 * console reads the buildings, the technicians and the units of the
 * buildings on screen once, and keeps them in the cache.
 *
 * A name that has not arrived yet is `undefined`, and the screen shows a
 * placeholder rather than an id: an id means nothing to a manager.
 */

/** Every page, one after another: these lists are short, and all of it is needed. */
async function everyPage<T>(
  read: (cursor: string | undefined) => Promise<{ items: T[]; nextCursor?: string | null }>,
): Promise<T[]> {
  const items: T[] = [];
  let cursor: string | undefined;
  do {
    const page = await read(cursor);
    items.push(...page.items);
    cursor = page.nextCursor ?? undefined;
  } while (cursor !== undefined);
  return items;
}

const LOOKUP_STALE_MS = 5 * 60 * 1000;

export function useBuildings() {
  return useQuery({
    queryKey: ['lookups', 'buildings'],
    queryFn: () =>
      everyPage<Property>(async (cursor) =>
        (await callApi(() => api.GET('/properties', { params: { query: { cursor, limit: 100 } } }))).data,
      ),
    staleTime: LOOKUP_STALE_MS,
  });
}

export function useTechnicians() {
  return useQuery({
    queryKey: ['lookups', 'technicians'],
    queryFn: async (): Promise<Technician[]> =>
      (await callApi(() => api.GET('/technicians'))).data.items,
    staleTime: LOOKUP_STALE_MS,
  });
}

/** Unit labels by unit id, for the buildings asked about. */
export function useUnitLabels(propertyIds: readonly string[]): Map<string, string> {
  const results = useQueries({
    queries: propertyIds.map((propertyId) => ({
      queryKey: ['lookups', 'units', propertyId],
      queryFn: () =>
        everyPage<Unit>(async (cursor) =>
          (
            await callApi(() =>
              api.GET('/properties/{propertyId}/units', {
                params: { path: { propertyId }, query: { cursor, limit: 100 } },
              }),
            )
          ).data,
        ),
      staleTime: LOOKUP_STALE_MS,
    })),
  });

  const labels = new Map<string, string>();
  for (const result of results) {
    for (const unit of result.data ?? []) labels.set(unit.id, unit.label);
  }
  return labels;
}

/** `id → name` from a list, for reading names by id while rendering. */
export function namesById<T extends { id: string }>(
  items: readonly T[] | undefined,
  name: (item: T) => string,
): Map<string, string> {
  return new Map((items ?? []).map((item) => [item.id, name(item)]));
}
