-- CreateTable
CREATE TABLE "attachments" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "org_id" UUID NOT NULL,
    "request_id" UUID NOT NULL,
    "request_event_id" UUID,
    "uploaded_by" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "storage_key" TEXT NOT NULL,
    "mime" TEXT NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "confirmed_at" TIMESTAMPTZ(3),
    CONSTRAINT "attachments_pkey" PRIMARY KEY ("id")
);
-- CreateIndex
CREATE UNIQUE INDEX "attachments_storage_key_key" ON "attachments"("storage_key");
-- CreateIndex
CREATE INDEX "attachments_org_id_request_id_idx" ON "attachments"("org_id", "request_id");
-- CreateIndex
CREATE INDEX "attachments_request_event_id_idx" ON "attachments"("request_event_id");
-- CreateIndex
CREATE INDEX "attachments_uploaded_by_idx" ON "attachments"("uploaded_by");
-- CreateIndex
CREATE UNIQUE INDEX "request_events_id_request_id_key" ON "request_events"("id", "request_id");
-- AddForeignKey
ALTER TABLE "attachments" ADD CONSTRAINT "attachments_request_id_org_id_fkey" FOREIGN KEY ("request_id", "org_id") REFERENCES "requests"("id", "org_id") ON DELETE CASCADE ON UPDATE CASCADE;
-- AddForeignKey
ALTER TABLE "attachments" ADD CONSTRAINT "attachments_request_event_id_request_id_fkey" FOREIGN KEY ("request_event_id", "request_id") REFERENCES "request_events"("id", "request_id") ON DELETE CASCADE ON UPDATE CASCADE;
-- AddForeignKey
ALTER TABLE "attachments" ADD CONSTRAINT "attachments_uploaded_by_org_id_fkey" FOREIGN KEY ("uploaded_by", "org_id") REFERENCES "users"("id", "org_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Written by hand: Prisma cannot express CHECKs (step 32, 02.12.2026).
-- The unique index on request_events (id, request_id) above cannot fail on
-- existing rows: `id` alone is already the primary key.

ALTER TABLE "attachments" ADD CONSTRAINT "attachments_status_valid"
  CHECK ("status" IN ('pending', 'confirmed'));

-- Confirmed exactly when it has the moment it was confirmed, the way
-- `requests_closed_at_matches_status` ties `closed_at` to the status.
ALTER TABLE "attachments" ADD CONSTRAINT "attachments_confirmed_at_matches_status"
  CHECK (("status" = 'confirmed') = ("confirmed_at" IS NOT NULL));

-- An empty file is no attachment. The upper limit and the allowed types are
-- step 33's, decided with the owner there.
ALTER TABLE "attachments" ADD CONSTRAINT "attachments_size_positive"
  CHECK ("size_bytes" > 0);

ALTER TABLE "attachments" ADD CONSTRAINT "attachments_mime_not_blank"
  CHECK (btrim("mime") <> '');

ALTER TABLE "attachments" ADD CONSTRAINT "attachments_storage_key_not_blank"
  CHECK (btrim("storage_key") <> '');
