/**
 * What an upload may be. Decided with the owner 07.12.2026.
 *
 * 10 MB: a phone photo is 3-5 MB, so there is room, and a video or an
 * archive does not fit. No `heic`: Chrome cannot show it, and a manager's
 * board with empty pictures is worse than a phone converting to `jpeg`
 * before it uploads.
 */
export const MAX_ATTACHMENT_BYTES = 10 * 1024 * 1024;
export const ATTACHMENT_TYPES = ['image/jpeg', 'image/png', 'image/webp'] as const;
export type AttachmentType = (typeof ATTACHMENT_TYPES)[number];

/** The upload starts right after the link is handed out. */
export const UPLOAD_LINK_SECONDS = 5 * 60;
/** Long enough to look at a card; the web asks again each time it opens one. */
export const VIEW_LINK_SECONDS = 15 * 60;

export const ATTACHMENT_STATUSES = ['pending', 'confirmed'] as const;
export type AttachmentStatus = (typeof ATTACHMENT_STATUSES)[number];
