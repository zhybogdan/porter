-- AlterTable
ALTER TABLE "request_events" ADD COLUMN     "assignee_id" UUID;

-- CreateIndex
CREATE INDEX "request_events_assignee_id_idx" ON "request_events"("assignee_id");

-- AddForeignKey
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_assignee_id_org_id_fkey" FOREIGN KEY ("assignee_id", "org_id") REFERENCES "users"("id", "org_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Written by hand: Prisma cannot express CHECKs (step 31, 02.12.2026).

-- Only an assignment names an assignee. A comment or a status change that
-- carried one would put a technician into the history who was never
-- assigned.
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_assignee_only_on_assigned"
  CHECK ("assignee_id" IS NULL OR "type" = 'assigned');

-- An assignment either moves the status or leaves it, never half of each:
-- `open → assigned` when a technician is put on, `assigned → open` when taken
-- off, `in_progress → assigned` on a hand-over, and no statuses at all when
-- one assigned technician is swapped for another. The status is replayed
-- from these rows, the same reason `request_events_status_changed_shape`
-- gives.
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_assigned_shape"
  CHECK (
    "type" <> 'assigned'
    OR ("from_status" IS NULL AND "to_status" IS NULL)
    OR ("from_status" IS NOT NULL AND "to_status" IS NOT NULL AND "from_status" <> "to_status")
  );
