# Phase 2 — Block 19: monitoring, operational logs and observability

**Status:** schema and architecture documentation published; not executed or validated in PostgreSQL.  
**Scope:** service health, structured operational events, metrics, alert evaluation, incident tracking and correlation across API and simulation workflows.

## 1. Purpose

Provide a diagnosable operational model for the reconstructed game. Operators should be able to identify service degradation, trace a player action through API processing and simulation work, detect recurring failures, and document incident resolution.

This is a modern reconstruction design. It does not claim that Playfish used these table names, vendors, thresholds or monitoring practices.

## 2. Reused structures

The block deliberately references existing records instead of duplicating them:

- `player_client_sessions`, `api_command_receipts` and `api_request_audit` for authenticated requests and command outcomes.
- `restaurant_sessions`, `simulation_tasks` and `simulation_task_attempts` for game simulation execution.
- `performance_test_runs` and `performance_measurements` for controlled performance tests.
- `security_audit_events` and `security_risk_signals` for security-specific evidence and review.
- `recovery_incidents` for data-loss and restoration incidents.

Operational observability incidents are linked to recovery incidents when the same event requires restoration work. They are not replacements for the recovery workflow.

## 3. New tables

| Table | Responsibility |
|---|---|
| `observability_services` | Inventory of monitored services and environments. |
| `observability_event_records` | Structured, sanitized operational events with correlation and trace identifiers. |
| `observability_service_metric_samples` | Timestamped service-scoped samples linked to the canonical metric catalogue from the diagnostics schema. |
| `observability_health_checks` | Health/dependency check outcomes and latency. |
| `observability_alert_evaluations` | Results of evaluating an alert rule; may reference an incident. |
| `observability_incidents` | Operational incident lifecycle and impact snapshot. |
| `observability_incident_updates` | Investigation, mitigation, resolution and postmortem timeline. |

## 3.1 Shared observability catalogue and collision resolution

The companion schema `phase-2-observability-monitoring-diagnostics.sql` is the canonical owner of:
- `observability_metric_definitions`
- `observability_metric_samples`
- `observability_alert_rules`

This incident-management schema reuses those definitions and rules. Its service-specific metric series is named `observability_service_metric_samples` to preserve the service-level grain without creating a second table with the same name. The incident evaluation and incident tables reference the canonical alert-rule table. This separation resolves the duplicate DDL definitions discovered during integration review.

## 4. Traceability model

A request should carry a correlation identifier from the API edge through command handling, domain mutation, event publication and any asynchronous simulation task. Trace and span identifiers connect distributed service work where tracing is available.

The model supports investigation of:

1. Request latency and error outcome.
2. Command receipt and idempotency result.
3. Simulation task attempts and worker failures.
4. Related restaurant session and game build.
5. Health checks and metric changes around the same time.
6. Alert evaluation and incident response.

Do not create metric dimensions from player IDs, restaurant IDs, session IDs or other unbounded values. Use those identifiers only in access-controlled event/trace context when needed for a specific investigation.

## 5. Metrics and alerting

Metric definitions declare a type and unit. Samples retain service, timestamp, optional count, and bounded dimensions. Controlled performance test measurements remain separate because they have a known test run and environment; live operational samples do not automatically have that reproducibility.

Alert rules define a condition, evaluation window, minimum sample count and cooldown. Thresholds must be measured and approved for the actual deployment. No FPS, latency, memory, error-rate or availability target is invented in this block.

## 6. Incident lifecycle

An operational incident moves through open, acknowledged, investigating, mitigating, monitoring, resolved and closed states (or false positive). Updates record the timeline and the operator/automation actor. Closure requires a resolution timestamp; major incidents should receive a postmortem.

A detected alert is not proof of cheating or abuse. Player restrictions remain governed by the security block and require its evidence and review controls.

## 7. Privacy, retention and scale

- Never log passwords, bearer tokens, recovery secrets, payment credentials or raw authentication headers.
- Sanitize event attributes before persistence; redact personal data and sensitive request payloads.
- Player-linked telemetry and IP hashes are sensitive and require access controls and retention limits.
- Use external log, metrics and tracing infrastructure for high-volume telemetry. These tables are a metadata and investigation index, not an unlimited log warehouse.
- Plan partitioning, retention, sampling, aggregation and deletion before production volume.
- Health checks must be read-only and must not reveal secrets or destructive internal details.

## 8. Historical evidence and unknowns

The inspected community client source and the general Playfish architecture interview support studying client/server requests, server-side validation and asynchronous work. They do not establish the original Restaurant City monitoring stack, vendor, log schema, tracing implementation, alert rules, thresholds or incident procedures.

Accordingly, this block defines operational observability for the reconstruction. Historical monitoring details remain unknown unless supported by direct source code, captured artifacts or reliable documentation.

## 9. Validation required

1. Apply the diagnostics schema before this incident-management schema, then apply migrations in dependency order to a clean PostgreSQL database.
2. Verify all foreign keys and query plans at expected event/metric volumes.
3. Test correlation across API requests, command receipts, server events and simulation task attempts.
4. Test alert windows, minimum sample counts, cooldowns, suppression and incident deduplication.
5. Verify health checks remain read-only and do not expose secrets.
6. Test retention, partitioning, sampling, aggregation and deletion policies.
7. Verify personal data and credentials are redacted from logs, traces and incident updates.
8. Exercise incident acknowledgement, mitigation, resolution, closure and postmortem workflow.

**Completion criterion for this block:** SQL and architecture documentation are published and retrieved from GitHub. This is a documentation milestone only; no telemetry pipeline, dashboard, alert delivery or monitoring service has been deployed. Phase 2 remains in progress until PostgreSQL validation and integration tests are complete.
