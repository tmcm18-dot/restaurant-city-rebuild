-- Restaurant City Rebuild
-- Phase 2 / Block 30: customer feedback, complaints and resolution workflow.
-- Reconstruction proposal. No historical review/rating/support feature is asserted.
-- Reuses canonical visits and satisfaction events; does not duplicate service outcomes.

CREATE TABLE rc2.customer_feedback_categories (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  category_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  category_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, category_key)
);

CREATE TABLE rc2.customer_feedback_submissions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  feedback_category_id BIGINT REFERENCES rc2.customer_feedback_categories(id) ON DELETE SET NULL,
  source_satisfaction_event_id BIGINT REFERENCES rc2.customer_satisfaction_events(id) ON DELETE SET NULL,
  feedback_source TEXT NOT NULL
    CHECK (feedback_source IN ('customer_submitted','simulation_derived','moderator_entered','imported','unknown')),
  feedback_kind TEXT NOT NULL
    CHECK (feedback_kind IN ('comment','rating','compliment','complaint','suggestion','other')),
  rating_value SMALLINT,
  rating_scale_min SMALLINT,
  rating_scale_max SMALLINT,
  message TEXT,
  locale_code TEXT,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  moderation_status TEXT NOT NULL DEFAULT 'unreviewed'
    CHECK (moderation_status IN ('unreviewed','visible','hidden','redacted','rejected')),
  feedback_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (
    (rating_value IS NULL AND rating_scale_min IS NULL AND rating_scale_max IS NULL)
    OR
    (rating_value IS NOT NULL AND rating_scale_min IS NOT NULL
      AND rating_scale_max IS NOT NULL AND rating_scale_max > rating_scale_min
      AND rating_value BETWEEN rating_scale_min AND rating_scale_max)
  ),
  CHECK (message IS NULL OR length(message) <= 4000)
);

CREATE INDEX idx_customer_feedback_visit_time
  ON rc2.customer_feedback_submissions(customer_visit_id, submitted_at DESC);

CREATE INDEX idx_customer_feedback_restaurant_time
  ON rc2.customer_feedback_submissions(restaurant_id, submitted_at DESC);

CREATE TABLE rc2.customer_complaint_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  feedback_submission_id BIGINT UNIQUE
    REFERENCES rc2.customer_feedback_submissions(id) ON DELETE SET NULL,
  originating_satisfaction_event_id BIGINT
    REFERENCES rc2.customer_satisfaction_events(id) ON DELETE SET NULL,
  complaint_category_id BIGINT REFERENCES rc2.customer_feedback_categories(id) ON DELETE SET NULL,
  case_status TEXT NOT NULL DEFAULT 'open'
    CHECK (case_status IN ('open','acknowledged','investigating','resolved','dismissed','closed')),
  severity_key TEXT NOT NULL DEFAULT 'unspecified'
    CHECK (severity_key IN ('unspecified','low','normal','high','critical')),
  assigned_actor_type TEXT
    CHECK (assigned_actor_type IS NULL OR assigned_actor_type IN ('system','player','moderator','support')),
  assigned_actor_key TEXT,
  opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  acknowledged_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  resolution_code TEXT,
  resolution_notes TEXT,
  resolution_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (acknowledged_at IS NULL OR acknowledged_at >= opened_at),
  CHECK (resolved_at IS NULL OR resolved_at >= opened_at),
  CHECK (closed_at IS NULL OR closed_at >= opened_at),
  CHECK (resolution_notes IS NULL OR length(resolution_notes) <= 4000)
);

CREATE INDEX idx_customer_complaint_restaurant_status
  ON rc2.customer_complaint_cases(restaurant_id, case_status, opened_at DESC);

CREATE INDEX idx_customer_complaint_visit
  ON rc2.customer_complaint_cases(customer_visit_id, opened_at DESC);

CREATE TABLE rc2.customer_complaint_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  complaint_case_id BIGINT NOT NULL
    REFERENCES rc2.customer_complaint_cases(id) ON DELETE CASCADE,
  event_key TEXT NOT NULL
    CHECK (event_key IN ('opened','acknowledged','assigned','investigation_started',
      'note_added','resolution_proposed','resolved','dismissed','reopened','closed')),
  actor_type TEXT
    CHECK (actor_type IS NULL OR actor_type IN ('system','player','moderator','support')),
  actor_key TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_customer_complaint_events_case_time
  ON rc2.customer_complaint_events(complaint_case_id, occurred_at);

-- Integrity and interpretation requirements:
-- 1. customer_visits and customer_satisfaction_events remain canonical visit/satisfaction data.
--    Feedback submissions and complaint cases are optional extensions, not replacements.
-- 2. A satisfaction event of type 'complaint' is not automatically a customer-authored review.
--    Link it as an origin only when the workflow explicitly creates a case from that event.
-- 3. Feedback ratings are scale-defined per submission; do not assume a historical 1-5 scale.
-- 4. Categories, severity, moderation, assignment and resolution codes are configurable proposals.
--    Populate historical values only with evidence tied to an exact game version.
-- 5. Do not store unnecessary personal data. Message text is optional, length-limited and subject
--    to moderation/retention policy; prefer structured categories for analytics.
-- 6. Case status changes and event insertion must occur in one transaction. Idempotency keys
--    prevent duplicate submissions and duplicate workflow events.
-- 7. Complaint counts and feedback sentiment are not interchangeable with satisfaction scores,
--    service outcomes or popularity observations from Block 29.
-- 8. No automatic reputation, popularity, demand, wallet or progression effect is implied.
-- 9. Validate FK targets, migration order, indexes, retention and concurrency behavior in PostgreSQL.
