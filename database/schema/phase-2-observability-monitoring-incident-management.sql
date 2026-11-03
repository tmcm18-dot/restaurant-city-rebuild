-- Restaurant City Rebuild
-- Phase 2 / Block 19: operational monitoring, telemetry and observability.
-- Reconstruction design. Reuses API audit, client sessions, simulation tasks,
-- runtime profiles, performance tests, security signals and recovery incidents.
-- This schema stores operational metadata; collection/export/alerting run in services.

CREATE TABLE rc2.observability_services (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_key TEXT NOT NULL UNIQUE,
  service_name TEXT NOT NULL,
  service_type TEXT NOT NULL
    CHECK (service_type IN ('api','game_server','simulation_worker','database','asset_delivery',
      'authentication','scheduler','web_client','admin','external_dependency','other')),
  environment_key TEXT NOT NULL,
  owner_team TEXT,
  service_status TEXT NOT NULL DEFAULT 'active'
    CHECK (service_status IN ('active','maintenance','degraded','retired')),
  service_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.observability_event_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_id BIGINT NOT NULL REFERENCES rc2.observability_services(id) ON DELETE RESTRICT,
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  simulation_task_id BIGINT REFERENCES rc2.simulation_tasks(id) ON DELETE SET NULL,
  command_receipt_id BIGINT REFERENCES rc2.api_command_receipts(id) ON DELETE SET NULL,
  event_key TEXT NOT NULL,
  severity TEXT NOT NULL
    CHECK (severity IN ('debug','info','notice','warning','error','critical','alert')),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  correlation_id TEXT,
  trace_id TEXT,
  span_id TEXT,
  error_code TEXT,
  message_template TEXT NOT NULL,
  sanitized_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  fingerprint_sha256 CHAR(64),
  CHECK (trace_id IS NULL OR length(trace_id) <= 128),
  CHECK (span_id IS NULL OR length(span_id) <= 128)
);

CREATE INDEX idx_observability_events_service_time
  ON rc2.observability_event_records(service_id, occurred_at DESC);
CREATE INDEX idx_observability_events_severity_time
  ON rc2.observability_event_records(severity, occurred_at DESC);
CREATE INDEX idx_observability_events_correlation
  ON rc2.observability_event_records(correlation_id)
  WHERE correlation_id IS NOT NULL;
CREATE INDEX idx_observability_events_fingerprint
  ON rc2.observability_event_records(fingerprint_sha256, occurred_at DESC)
  WHERE fingerprint_sha256 IS NOT NULL;

CREATE TABLE rc2.observability_metric_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  metric_key TEXT NOT NULL UNIQUE,
  metric_name TEXT NOT NULL,
  metric_kind TEXT NOT NULL
    CHECK (metric_kind IN ('counter','gauge','histogram','summary')),
  unit TEXT NOT NULL,
  description TEXT,
  allowed_dimensions TEXT[] NOT NULL DEFAULT '{}',
  metric_status TEXT NOT NULL DEFAULT 'active'
    CHECK (metric_status IN ('draft','active','deprecated','retired'))
);

CREATE TABLE rc2.observability_metric_samples (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_id BIGINT NOT NULL REFERENCES rc2.observability_services(id) ON DELETE RESTRICT,
  metric_definition_id BIGINT NOT NULL REFERENCES rc2.observability_metric_definitions(id) ON DELETE RESTRICT,
  sampled_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  metric_value NUMERIC(24,6) NOT NULL,
  sample_count BIGINT CHECK (sample_count IS NULL OR sample_count >= 0),
  dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  source_run_id BIGINT REFERENCES rc2.performance_test_runs(id) ON DELETE SET NULL,
  CHECK (jsonb_typeof(dimensions) = 'object')
);

CREATE INDEX idx_observability_metric_samples_lookup
  ON rc2.observability_metric_samples(metric_definition_id, service_id, sampled_at DESC);

CREATE TABLE rc2.observability_health_checks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_id BIGINT NOT NULL REFERENCES rc2.observability_services(id) ON DELETE CASCADE,
  check_key TEXT NOT NULL,
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  check_status TEXT NOT NULL
    CHECK (check_status IN ('healthy','degraded','unhealthy','unknown')),
  duration_ms INTEGER CHECK (duration_ms IS NULL OR duration_ms >= 0),
  dependency_key TEXT,
  result_summary TEXT,
  sanitized_details JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(service_id, check_key, checked_at)
);

CREATE INDEX idx_observability_health_latest
  ON rc2.observability_health_checks(service_id, checked_at DESC);

CREATE TABLE rc2.observability_alert_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rule_key TEXT NOT NULL UNIQUE,
  service_id BIGINT REFERENCES rc2.observability_services(id) ON DELETE CASCADE,
  metric_definition_id BIGINT REFERENCES rc2.observability_metric_definitions(id) ON DELETE SET NULL,
  event_key TEXT,
  severity TEXT NOT NULL
    CHECK (severity IN ('warning','error','critical')),
  condition_definition JSONB NOT NULL,
  evaluation_window_seconds INTEGER CHECK (evaluation_window_seconds IS NULL OR evaluation_window_seconds > 0),
  minimum_sample_count INTEGER CHECK (minimum_sample_count IS NULL OR minimum_sample_count > 0),
  cooldown_seconds INTEGER NOT NULL DEFAULT 300 CHECK (cooldown_seconds >= 0),
  rule_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (rule_status IN ('draft','active','paused','retired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (metric_definition_id IS NOT NULL OR event_key IS NOT NULL)
);

CREATE TABLE rc2.observability_alert_evaluations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  alert_rule_id BIGINT NOT NULL REFERENCES rc2.observability_alert_rules(id) ON DELETE CASCADE,
  evaluated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  evaluation_status TEXT NOT NULL
    CHECK (evaluation_status IN ('no_match','matched','insufficient_data','error','suppressed')),
  observed_value NUMERIC(24,6),
  threshold_value NUMERIC(24,6),
  evaluation_context JSONB NOT NULL DEFAULT '{}'::jsonb,
  incident_id BIGINT REFERENCES rc2.recovery_incidents(id) ON DELETE SET NULL
);

CREATE INDEX idx_observability_alert_evaluations_rule_time
  ON rc2.observability_alert_evaluations(alert_rule_id, evaluated_at DESC);

CREATE TABLE rc2.observability_incidents (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  incident_key TEXT NOT NULL UNIQUE,
  service_id BIGINT REFERENCES rc2.observability_services(id) ON DELETE SET NULL,
  alert_rule_id BIGINT REFERENCES rc2.observability_alert_rules(id) ON DELETE SET NULL,
  recovery_incident_id BIGINT REFERENCES rc2.recovery_incidents(id) ON DELETE SET NULL,
  severity TEXT NOT NULL
    CHECK (severity IN ('warning','minor','major','critical')),
  incident_status TEXT NOT NULL DEFAULT 'open'
    CHECK (incident_status IN ('open','acknowledged','investigating','mitigating',
      'monitoring','resolved','closed','false_positive')),
  title TEXT NOT NULL,
  summary TEXT,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  acknowledged_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  primary_correlation_id TEXT,
  impact_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (acknowledged_at IS NULL OR acknowledged_at >= detected_at),
  CHECK (resolved_at IS NULL OR resolved_at >= detected_at),
  CHECK (closed_at IS NULL OR (resolved_at IS NOT NULL AND closed_at >= resolved_at))
);

CREATE INDEX idx_observability_incidents_status_time
  ON rc2.observability_incidents(incident_status, severity, detected_at DESC);

CREATE TABLE rc2.observability_incident_updates (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  incident_id BIGINT NOT NULL REFERENCES rc2.observability_incidents(id) ON DELETE CASCADE,
  update_type TEXT NOT NULL
    CHECK (update_type IN ('acknowledgement','investigation','mitigation','status_change',
      'resolution','postmortem','note')),
  update_text TEXT NOT NULL,
  actor_type TEXT NOT NULL DEFAULT 'system'
    CHECK (actor_type IN ('system','operator','automation')),
  actor_reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  update_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_observability_incident_updates_time
  ON rc2.observability_incident_updates(incident_id, created_at);

-- Operational invariants and implementation requirements:
-- 1. Use correlation_id/trace_id to connect API requests, commands, simulation work and incidents.
-- 2. Keep high-volume telemetry in an external log/metrics/tracing backend; this schema is a
--    metadata and investigation index, not an unlimited time-series or log warehouse.
-- 3. Apply retention, partitioning, sampling and aggregation policies before production volume.
-- 4. Never store passwords, bearer tokens, session secrets, payment credentials or raw recovery tokens.
-- 5. Redact or pseudonymize personal data; IP hashes and player-linked telemetry remain sensitive.
-- 6. Do not use player_id, restaurant_id, session_id or other unbounded values as metric labels.
-- 7. Alert rules require tested thresholds, minimum sample counts, cooldowns and ownership.
-- 8. An alert is a signal, not proof of player misconduct; account sanctions remain in security workflows.
-- 9. Health checks must not expose internal secrets or make destructive changes.
-- 10. Incident closure requires a recorded resolution; major incidents should receive a postmortem.
-- 11. Performance measurements remain distinct from live telemetry samples and must preserve test context.
-- 12. Historical source code does not establish the original monitoring vendor, metrics or alert thresholds.
-- 13. This is a design artifact. Validate dependencies, indexes, retention and query plans in PostgreSQL.
