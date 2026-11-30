-- CreateTable
CREATE TABLE "requests" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "org_id" UUID NOT NULL,
    "property_id" UUID NOT NULL,
    "unit_id" UUID,
    "created_by" UUID NOT NULL,
    "assigned_to" UUID,
    "status" TEXT NOT NULL DEFAULT 'open',
    "category" TEXT NOT NULL,
    "location_kind" TEXT NOT NULL,
    "priority" TEXT NOT NULL DEFAULT 'normal',
    "title" TEXT NOT NULL,
    "description" TEXT,
    "due_at" TIMESTAMPTZ(3),
    "closed_at" TIMESTAMPTZ(3),
    "client_request_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request_events" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "org_id" UUID NOT NULL,
    "request_id" UUID NOT NULL,
    "actor_id" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "from_status" TEXT,
    "to_status" TEXT,
    "note" TEXT,
    "occurred_at" TIMESTAMPTZ(3) NOT NULL,
    "received_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "client_event_id" UUID,

    CONSTRAINT "request_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "requests_org_id_status_idx" ON "requests"("org_id", "status");

-- CreateIndex
CREATE INDEX "requests_org_id_assigned_to_idx" ON "requests"("org_id", "assigned_to");

-- CreateIndex
CREATE INDEX "requests_org_id_property_id_idx" ON "requests"("org_id", "property_id");

-- CreateIndex
CREATE INDEX "requests_org_id_created_by_idx" ON "requests"("org_id", "created_by");

-- CreateIndex
CREATE UNIQUE INDEX "requests_created_by_client_request_id_key" ON "requests"("created_by", "client_request_id");

-- CreateIndex
CREATE UNIQUE INDEX "requests_id_org_id_key" ON "requests"("id", "org_id");

-- CreateIndex
CREATE INDEX "request_events_request_id_occurred_at_idx" ON "request_events"("request_id", "occurred_at");

-- CreateIndex
CREATE INDEX "request_events_org_id_idx" ON "request_events"("org_id");

-- CreateIndex
CREATE UNIQUE INDEX "request_events_actor_id_client_event_id_key" ON "request_events"("actor_id", "client_event_id");

-- CreateIndex
CREATE UNIQUE INDEX "units_id_property_id_key" ON "units"("id", "property_id");

-- AddForeignKey
ALTER TABLE "requests" ADD CONSTRAINT "requests_property_id_org_id_fkey" FOREIGN KEY ("property_id", "org_id") REFERENCES "properties"("id", "org_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "requests" ADD CONSTRAINT "requests_unit_id_property_id_fkey" FOREIGN KEY ("unit_id", "property_id") REFERENCES "units"("id", "property_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "requests" ADD CONSTRAINT "requests_created_by_org_id_fkey" FOREIGN KEY ("created_by", "org_id") REFERENCES "users"("id", "org_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "requests" ADD CONSTRAINT "requests_assigned_to_org_id_fkey" FOREIGN KEY ("assigned_to", "org_id") REFERENCES "users"("id", "org_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_request_id_org_id_fkey" FOREIGN KEY ("request_id", "org_id") REFERENCES "requests"("id", "org_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_actor_id_org_id_fkey" FOREIGN KEY ("actor_id", "org_id") REFERENCES "users"("id", "org_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Hand-written: Prisma cannot express a CHECK constraint or a trigger.

-- The four lists, decided 30.11.2026. Text with a CHECK rather than an enum:
-- a value is added or dropped by replacing one constraint, while a Postgres
-- enum cannot drop a value without recreating the type.
ALTER TABLE "requests" ADD CONSTRAINT "requests_status_valid"
  CHECK ("status" IN ('open', 'assigned', 'in_progress', 'done', 'cancelled'));

ALTER TABLE "requests" ADD CONSTRAINT "requests_category_valid"
  CHECK ("category" IN ('plumbing', 'electrical', 'heating', 'appliances', 'common_areas', 'other'));

ALTER TABLE "requests" ADD CONSTRAINT "requests_location_kind_valid"
  CHECK ("location_kind" IN ('unit', 'common_area', 'parking'));

ALTER TABLE "requests" ADD CONSTRAINT "requests_priority_valid"
  CHECK ("priority" IN ('low', 'normal', 'high', 'urgent'));

-- A flat exactly when the problem is in a flat. A "unit" request with no unit
-- sends a technician nowhere, and a lift request pinned to 12B shows up in
-- that resident's list as theirs.
ALTER TABLE "requests" ADD CONSTRAINT "requests_unit_matches_location"
  CHECK (("location_kind" = 'unit') = ("unit_id" IS NOT NULL));

-- Closed exactly when finished. Reopening a request has to clear the date,
-- and a request marked done with no date, or open with one, is refused.
ALTER TABLE "requests" ADD CONSTRAINT "requests_closed_at_matches_status"
  CHECK (("status" IN ('done', 'cancelled')) = ("closed_at" IS NOT NULL));

ALTER TABLE "requests" ADD CONSTRAINT "requests_title_not_blank"
  CHECK (btrim("title") <> '');

ALTER TABLE "request_events" ADD CONSTRAINT "request_events_type_valid"
  CHECK ("type" IN ('created', 'status_changed', 'assigned', 'comment'));

ALTER TABLE "request_events" ADD CONSTRAINT "request_events_statuses_valid"
  CHECK (
    ("from_status" IS NULL OR "from_status" IN ('open', 'assigned', 'in_progress', 'done', 'cancelled'))
    AND ("to_status" IS NULL OR "to_status" IN ('open', 'assigned', 'in_progress', 'done', 'cancelled'))
  );

-- The shape each type needs. The status is replayed from these rows, so a
-- `status_changed` without a target, or a `created` that starts anywhere but
-- `open`, would make the replay disagree with the column it feeds. Whether a
-- given move is allowed is not here: that depends on who makes it, and lives
-- in code (step 27).
ALTER TABLE "request_events" ADD CONSTRAINT "request_events_created_shape"
  CHECK ("type" <> 'created' OR ("from_status" IS NULL AND "to_status" = 'open'));

ALTER TABLE "request_events" ADD CONSTRAINT "request_events_status_changed_shape"
  CHECK (
    "type" <> 'status_changed'
    OR ("from_status" IS NOT NULL AND "to_status" IS NOT NULL AND "from_status" <> "to_status")
  );

ALTER TABLE "request_events" ADD CONSTRAINT "request_events_comment_shape"
  CHECK ("type" <> 'comment' OR btrim(coalesce("note", '')) <> '');

-- Append-only, held by the database: an event is a record of what happened,
-- and editing one rewrites history the request's status was built from.
-- UPDATE only. DELETE stays possible because removing a request removes its
-- events by cascade, and no endpoint deletes an event on its own.
CREATE FUNCTION "request_events_forbid_update"() RETURNS trigger
  LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'request_events is append-only: rows are never updated';
END;
$$;

CREATE TRIGGER "request_events_no_update"
  BEFORE UPDATE ON "request_events"
  FOR EACH ROW EXECUTE FUNCTION "request_events_forbid_update"();
