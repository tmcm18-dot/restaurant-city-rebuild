# Phase 2 — Block 19: monitoring, logs and observability

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 10, 11, 16, 17 and 18.  
**Scope:** operational logs, metrics, traces, health checks, alerts, deployments and client diagnostics.

## 1. Objective

Make it possible to determine what failed, when it failed, which service was affected, whether players or restaurant sessions were impacted, and which evidence is available for diagnosis.

Observability is not a replacement for domain history. Existing request audits, simulation metrics, performance tests, security audits and recovery incidents remain their specialized records.

## 2. Existing telemetry reused

- `api_request_audit`: request outcomes, response status, latency and hashed source IP.
- `simulation_ticks` and `simulation_session_metrics`: tick execution and simulation measurements.
- `performance_test_runs` and `performance_measurements`: controlled performance testing.
- `runtime_quality_issues`: tracked compatibility and runtime defects.
- `security_audit_events` and `security_risk_signals`: security-specific activity.
- `recovery_incidents`: outage and recovery lifecycle.
- `server_events`: ordered domain events for synchronization and reconstruction.

Do not duplicate these records into a generic log table as the only source of truth.

## 3. New tables

| Table | Responsibility |
|---|---|
| `observability_environments` | Local, test, staging, production and recovery environments. |
| `service_components` | Catalog of API, database, simulation, client and supporting services. |
| `service_deployments` | Build/commit deployment history per environment and component. |
| `observability_metric_definitions` | Metric names, types, units and dimensions. |
| `observability_metric_samples` | Selected metric samples with environment and component context. |
| `operational_log_events` | Searchable structured events and external log references. |
| `distributed_traces` | End-to-end request or operation traces. |
| `distributed_trace_spans` | Individual service operations inside a trace. |
| `service_health_checks` | Liveness, readiness, dependency and synthetic checks. |
| `observability_alert_rules` | Versionable alert conditions and notification policy. |
| `observability_alert_events` | Firing, acknowledgement and resolution history. |
| `client_diagnostic_reports` | Sanitized crash, freeze, network and rendering reports. |

## 4. Logs, metrics and traces

- Logs describe discrete events and failures.
- Metrics describe values over time, such as request duration, error count, tick duration, queue depth or dependency availability.
- Traces correlate work across components for one request or operation.
- Health checks describe whether a component is alive, ready to accept traffic or able to reach a dependency.

Use a shared request/trace correlation identifier across the API, workers, database operations and simulation tasks. Avoid player identifiers as metric dimensions because they create high-cardinality data and privacy exposure.

High-volume telemetry should normally be sent to a dedicated observability backend. The relational tables here provide metadata, selected records and references rather than requiring every log line or metric point to remain in the game database forever.

## 5. Restaurant City diagnostic scenarios

The monitoring design should make these cases diagnosable:

1. A restaurant session stops advancing simulation ticks.
2. A worker repeatedly retries or loses a task lease.
3. An API request is slow, rejected or duplicated.
4. A client loses synchronization and requests a resync.
5. An asset package fails to load.
6. A player reports a crash, freeze, rendering or input problem.
7. Database or storage dependencies become unavailable.
8. A deployment introduces a regression in a specific build or platform.

Each issue should link to the relevant request, trace, session, deployment, diagnostic report or runtime quality issue where available.

## 6. Alerts and runbooks

An alert rule must define its condition, evaluation window, required repeated breaches, severity and notification policy. An alert should move through firing, acknowledgement and resolution states.

Every production alert should have a runbook that explains:
- what the alert means;
- how to confirm impact;
- which dashboards/logs/traces to inspect;
- safe mitigation steps;
- escalation owner;
- how to verify recovery.

No production thresholds are hardcoded in this block. They must be selected from baseline measurements and service requirements.

## 7. Privacy, security and retention

- Never log passwords, bearer tokens, recovery secrets or full payment credentials.
- Redact sensitive fields before telemetry leaves the application.
- Restrict access to player-linked diagnostics and security records.
- Define retention and deletion schedules by data category.
- Treat client reports and attachments as untrusted input; sanitize and review them.
- Apply sampling and bounded retention to high-volume traces and logs.

## 8. Historical evidence limits

The recovered client and community server material expose selected client-side errors, RPC flows and simulation structures, but do not establish the original Playfish production monitoring stack, dashboards, alert thresholds, tracing system or retention policies.

This block specifies observability for the reconstruction. It does not claim to recover historical operational tooling.

## 9. Acceptance and validation

1. Apply the schema after client-session, game-version and simulation tables.
2. Verify foreign keys, indexes and retention partitions/strategy.
3. Emit structured logs with request and trace correlation IDs.
4. Verify redaction of tokens, secrets and sensitive payload fields.
5. Test metric ingestion and bounded-cardinality dimensions.
6. Trace one request across API, worker and simulation components.
7. Test liveness, readiness and dependency failure separately.
8. Trigger a test alert, acknowledge it and resolve it through a runbook.
9. Submit a client diagnostic report and verify sanitization/privacy review.
10. Correlate a failed simulation tick with its task, request, trace and deployment.
11. Validate telemetry volume, sampling and cost before production rollout.

**Completion criterion for this block:** schema and documentation are published and retrievable. Instrumentation, dashboards, alert delivery, runbooks, retention automation and PostgreSQL validation remain pending. Phase 2 remains in progress.
