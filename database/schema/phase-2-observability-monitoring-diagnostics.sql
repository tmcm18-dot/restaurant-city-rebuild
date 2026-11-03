-- Restaurant City Rebuild
-- Phase 2 / Block 19: operational observability, diagnostics and alerting.
-- Reuses request audit, simulation metrics, performance measurements and quality issues.

CREATE TABLE rc2.observability_environments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  environment_key TEXT NOT NULL UNIQUE,
  environment_name TEXT NOT NULL,
  environment_type TEXT NOT NULL
    CHECK (environment_type IN ('local','development','test','staging','production','recovery','other')),
  region_key TEXT,
  environment_status TEXT NOT NULL DEFAULT 'active'
    CHECK (environment_status IN ('active','maintenance','retired')),
  environment_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.service_components (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  component_key TEXT NOT NULL UNIQUE,
  component_name TEXT NOT NULL,
  component_type TEXT NOT NULL
    CHECK (component_type IN ('web_client','game_client','api','database','worker',
      'simulation','asset_delivery','authentication','storage','messaging','other')),
  criticality TEXT NOT NULL DEFAULT 'normal'
    CHECK (criticality IN ('low','normal','high','critical')),
  component_status TEXT NOT NULL DEFAULT 'active'
    CHECK (component_status IN ('active','deprecated','retired')),
  component_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.service_deployments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_component_id BIGINT NOT NULL REFERENCES rc2.service_components(id) ON DELETE RESTRICT,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE RESTRICT,
  deployment_key TEXT NOT NULL UNIQUE,
  build_identifier TEXT,
  source_commit TEXT,
  deployed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  deployment_status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (deployment_status IN ('in_progress','succeeded','failed','rolled_back','cancelled')),
  deployed_by TEXT,
  release_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR completed_at >= deployed_at)
);

CREATE TABLE rc2.observability_metric_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  metric_key TEXT NOT NULL UNIQUE,
  metric_name TEXT NOT NULL,
  metric_type TEXT NOT NULL
    CHECK (metric_type IN ('counter','gauge','histogram','summary','availability','ratio')),
  unit TEXT,
  metric_domain TEXT NOT NULL
    CHECK (metric_domain IN ('application','api','database','simulation','client',
      'network','assets','security','economy','infrastructure','other')),
  description TEXT NOT NULL,
  aggregation_method TEXT,
  metric_dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  metric_status TEXT NOT NULL DEFAULT 'active'
    CHECK (metric_status IN ('active','deprecated','retired'))
);

CREATE TABLE rc2.observability_metric_samples (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  metric_definition_id BIGINT NOT NULL REFERENCES rc2.observability_metric_definitions(id) ON DELETE RESTRICT,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE RESTRICT,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE SET NULL,
  deployment_id BIGINT REFERENCES rc2.service_deployments(id) ON DELETE SET NULL,
  measured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  metric_value NUMERIC(24,8) NOT NULL,
  sample_count BIGINT CHECK (sample_count IS NULL OR sample_count >= 0),
  dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  source_key TEXT,
  UNIQUE(metric_definition_id, environment_id, measured_at, dimensions)
);

CREATE TABLE rc2.operational_log_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE RESTRICT,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE SET NULL,
  deployment_id BIGINT REFERENCES rc2.service_deployments(id) ON DELETE SET NULL,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  request_id TEXT,
  trace_id TEXT,
  span_id TEXT,
  event_key TEXT NOT NULL,
  severity TEXT NOT NULL
    CHECK (severity IN ('debug','info','notice','warning','error','critical','alert','emergency')),
  message_template TEXT NOT NULL,
  error_code TEXT,
  error_fingerprint CHAR(64),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  log_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  external_log_reference TEXT
);

CREATE TABLE rc2.distributed_traces (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  trace_id TEXT NOT NULL UNIQUE,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE RESTRICT,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE SET NULL,
  request_id TEXT,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  trace_status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (trace_status IN ('in_progress','succeeded','failed','cancelled','incomplete')),
  started_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ,
  total_duration_ms BIGINT CHECK (total_duration_ms IS NULL OR total_duration_ms >= 0),
  trace_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE TABLE rc2.distributed_trace_spans (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  trace_id BIGINT NOT NULL REFERENCES rc2.distributed_traces(id) ON DELETE CASCADE,
  span_key TEXT NOT NULL,
  parent_span_key TEXT,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE SET NULL,
  operation_key TEXT NOT NULL,
  span_status TEXT NOT NULL DEFAULT 'unset'
    CHECK (span_status IN ('unset','ok','error')),
  started_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ,
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  span_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(trace_id, span_key),
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE TABLE rc2.service_health_checks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_component_id BIGINT NOT NULL REFERENCES rc2.service_components(id) ON DELETE CASCADE,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE CASCADE,
  check_key TEXT NOT NULL,
  check_type TEXT NOT NULL
    CHECK (check_type IN ('liveness','readiness','dependency','synthetic_transaction','capacity','other')),
  check_status TEXT NOT NULL
    CHECK (check_status IN ('healthy','degraded','unhealthy','unknown','maintenance')),
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  response_code TEXT,
  check_details JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(service_component_id, environment_id, check_key, checked_at)
);

CREATE TABLE rc2.observability_alert_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  alert_key TEXT NOT NULL UNIQUE,
  alert_name TEXT NOT NULL,
  environment_id BIGINT REFERENCES rc2.observability_environments(id) ON DELETE CASCADE,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE CASCADE,
  metric_definition_id BIGINT REFERENCES rc2.observability_metric_definitions(id) ON DELETE SET NULL,
  alert_severity TEXT NOT NULL DEFAULT 'warning'
    CHECK (alert_severity IN ('info','warning','major','critical')),
  condition_definition JSONB NOT NULL,
  evaluation_window_seconds INTEGER CHECK (evaluation_window_seconds IS NULL OR evaluation_window_seconds > 0),
  required_breaches INTEGER NOT NULL DEFAULT 1 CHECK (required_breaches >= 1),
  notification_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  alert_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (alert_status IN ('draft','active','muted','disabled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.observability_alert_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  alert_rule_id BIGINT NOT NULL REFERENCES rc2.observability_alert_rules(id) ON DELETE RESTRICT,
  environment_id BIGINT NOT NULL REFERENCES rc2.observability_environments(id) ON DELETE RESTRICT,
  service_component_id BIGINT REFERENCES rc2.service_components(id) ON DELETE SET NULL,
  alert_status TEXT NOT NULL DEFAULT 'firing'
    CHECK (alert_status IN ('firing','acknowledged','resolved','suppressed','closed')),
  severity TEXT NOT NULL
    CHECK (severity IN ('info','warning','major','critical')),
  opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  acknowledged_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  occurrence_count INTEGER NOT NULL DEFAULT 1 CHECK (occurrence_count >= 1),
  observed_values JSONB NOT NULL DEFAULT '{}'::jsonb,
  resolution_summary TEXT,
  CHECK (acknowledged_at IS NULL OR acknowledged_at >= opened_at),
  CHECK (resolved_at IS NULL OR resolved_at >= opened_at)
);

CREATE TABLE rc2.client_diagnostic_reports (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  client_build_id BIGINT REFERENCES rc2.client_build_registrations(id) ON DELETE SET NULL,
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
  report_key TEXT NOT NULL UNIQUE,
  report_type TEXT NOT NULL
    CHECK (report_type IN ('crash','freeze','rendering','input','network','audio',
      'asset_load','simulation','performance','other')),
  report_status TEXT NOT NULL DEFAULT 'received'
    CHECK (report_status IN ('received','triaged','investigating','resolved','rejected','duplicate')),
  occurred_at TIMESTAMPTZ,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  error_fingerprint CHAR(64),
  reproduction_context JSONB NOT NULL DEFAULT '{}'::jsonb,
  diagnostic_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  privacy_review_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (privacy_review_status IN ('pending','approved','redacted','rejected'))
);

CREATE INDEX idx_observability_samples_metric_time
  ON rc2.observability_metric_samples(metric_definition_id, measured_at DESC);
CREATE INDEX idx_operational_logs_component_time
  ON rc2.operational_log_events(service_component_id, occurred_at DESC);
CREATE INDEX idx_operational_logs_trace
  ON rc2.operational_log_events(trace_id) WHERE trace_id IS NOT NULL;
CREATE INDEX idx_trace_spans_trace_time
  ON rc2.distributed_trace_spans(trace_id, started_at);
CREATE INDEX idx_health_checks_component_time
  ON rc2.service_health_checks(service_component_id, checked_at DESC);
CREATE INDEX idx_alert_events_status_time
  ON rc2.observability_alert_events(alert_status, opened_at DESC);
CREATE INDEX idx_client_diagnostics_status_time
  ON rc2.client_diagnostic_reports(report_status, received_at DESC);

-- Operational invariants:
-- 1. High-volume logs, traces and metric streams should normally live in an observability backend;
--    this schema stores searchable metadata, selected events and external references.
-- 2. Correlate events with request_id/trace_id; never use player IDs as metric labels.
-- 3. Do not log passwords, bearer tokens, recovery secrets, full payment data or raw sensitive payloads.
-- 4. Apply sampling, bounded retention, redaction and access controls to telemetry.
-- 5. Alert rules require tested thresholds and runbooks; do not invent production thresholds here.
-- 6. Liveness, readiness and dependency health are different signals and must not be conflated.
-- 7. Client diagnostic reports are untrusted input; validate, sanitize and privacy-review attachments.
-- 8. Existing api_request_audit, simulation_session_metrics, performance_measurements,
--    runtime_quality_issues and security_audit_events remain the domain-specific sources of truth.
-- 9. This schema has not been executed; validate PostgreSQL syntax, volume, indexes and retention strategy.
