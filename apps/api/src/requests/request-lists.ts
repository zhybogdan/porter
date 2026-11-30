/**
 * The lists a request's text columns are held to, in the order the CHECKs in
 * migration 20261130094154_requests name them. Decided with the owner
 * 30.11.2026. A value added here needs a migration replacing that CHECK in
 * the same change, or the database refuses what the API just accepted.
 *
 * Statuses live in `request-transitions.ts`, beside the rules that move
 * between them.
 */

export const REQUEST_CATEGORIES = [
  'plumbing',
  'electrical',
  'heating',
  'appliances',
  'common_areas',
  'other',
] as const;
export type RequestCategory = (typeof REQUEST_CATEGORIES)[number];

export const LOCATION_KINDS = ['unit', 'common_area', 'parking'] as const;
export type LocationKind = (typeof LOCATION_KINDS)[number];

export const REQUEST_PRIORITIES = ['low', 'normal', 'high', 'urgent'] as const;
export type RequestPriority = (typeof REQUEST_PRIORITIES)[number];

export const REQUEST_EVENT_TYPES = [
  'created',
  'status_changed',
  'assigned',
  'comment',
] as const;
export type RequestEventType = (typeof REQUEST_EVENT_TYPES)[number];
