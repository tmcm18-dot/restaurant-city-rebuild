# Phase 2 — Block 29: customer lifecycle, service cycle and restaurant popularity

## Purpose

Extend the customer and service model with reproducible visit outcomes, service-quality measurements and version-scoped popularity analysis. This block is an architecture proposal for the reconstruction; it does not claim that every proposed metric or popularity formula existed in the original game.

## Existing structures reused

| Block | Existing structures | Role in this block |
|---|---|---|
| 2 — Player and restaurant state | `restaurants`, `restaurant_sessions`, `customer_visits`, `customer_orders` | Canonical restaurant, session, visit and order records |
| 3 — Mechanics and service | `service_jobs`, `service_job_events`, `actor_state_history` | Service execution and actor transitions |
| 8 — Employees and customers | `customer_archetypes`, `customer_spawn_profiles`, `customer_visit_behavior`, `customer_satisfaction_events`, `customer_tips` | Customer behavior, patience, satisfaction events and tips |
| 10 — Simulation lifecycle | `simulation_ticks`, `simulation_session_metrics` | Server-side simulation timing and operational measurements |
| 19 — Observability | Existing service/metric infrastructure | Technical health and incidents, not customer popularity |
| 26 — Player analytics | `analytics_events`, `analytics_daily_metrics` | Aggregate player behavior; not authoritative service or economy facts |
| 27 — Economy analytics | `economy_metric_observations` | Economic analysis; do not duplicate revenue or wallet ledgers |

## New tables

- `customer_service_outcomes`: one reproducible outcome projection per customer visit. It summarizes the result, service timing, order completion, complaints and final satisfaction without replacing the underlying visit/order/job/event records.
- `customer_service_metric_definitions`: version-scoped metric definitions and calculation rules.
- `customer_service_metric_observations`: calculated service metrics by restaurant and time window, with sample counts and source snapshots.
- `restaurant_popularity_definitions`: version-scoped popularity formulas, allowed inputs and ranking rules.
- `restaurant_popularity_observations`: time-windowed popularity values and optional rank.
- `restaurant_popularity_components`: the component values and contributions used to explain a popularity observation.
- `customer_demand_profiles`: optional versioned configuration linking a verified demand/spawn profile to a popularity definition. It does not assume that popularity historically changed customer arrivals.

## Customer and service lifecycle

The operational lifecycle is reconstructed from existing authoritative records:

1. A simulation session opens and customer arrivals are generated.
2. A customer visit is created and its behavior/patience snapshot is recorded.
3. The customer is seated or otherwise progresses through actor states.
4. Orders are placed and service jobs are queued, prepared, delivered or cancelled.
5. Satisfaction events record service delays, successful service, mistakes, complaints and departure.
6. The visit closes with its final state and any supported spend/tip records.
7. A derived service outcome is calculated from the canonical records.
8. Service-quality observations are aggregated over explicit, versioned time windows.

The new outcome table is a projection, not a replacement for `customer_visits`, `customer_orders`, `service_jobs` or `customer_satisfaction_events`.

## Service-quality measurements

The model can represent, when evidence or reconstruction requirements support them:

- Arrival-to-first-service wait.
- Service duration and total visit duration.
- Order completion and cancellation rates.
- Complaint frequency.
- Final satisfaction distribution.
- Service reliability and failure rates.

Every metric needs a documented definition, unit, aggregation method, denominator, missing-data policy and game-version scope. Overlapping durations must not be summed. Monetary amounts must remain separated by currency and compatible version.

## Popularity model

Popularity is deliberately treated as a **measured, version-scoped concept**, not an assumed historical mechanic.

A popularity definition must state:
- Its formula and permitted inputs.
- Whether it is a score, count, rate or rank.
- Its measurement window and sample requirements.
- How missing data and ties are handled.
- Its evidence status and supporting source.

Visits, satisfaction, revenue, social activity and leaderboard position are distinct signals. They must not be combined unless a documented formula explicitly justifies the relationship. A calculated popularity observation does not automatically change customer spawn rates or game progression.

## Data integrity and privacy

- Derive outcomes from canonical server records and retain source snapshots/revisions for reproducibility.
- Do not treat client-reported totals as proof of completed service or rewards.
- Do not double-count a customer order, service job, tip or wallet transaction.
- Avoid collecting personal data or free-text customer details that are not needed for simulation.
- Use aggregates for popularity and keep any pseudonymous identifiers protected.
- Historical formulas, thresholds, weighting, windows and demand effects remain unpopulated until verified.

## Validation status

- Relevant dependency schemas were retrieved from the repository before design.
- The new model does not duplicate customer visits, orders, service jobs, satisfaction event logs, spawn profiles, tips, player analytics or economy ledgers.
- SQL has **not** been executed against PostgreSQL.
- No original Playfish popularity formula, customer satisfaction equation, exact service timing or demand multiplier has been established by this block.
- No runtime calculation jobs, dashboards or simulation effects have been implemented.

## Files

- `database/schema/phase-2-customer-lifecycle-service-popularity.sql`
- `docs/architecture/phase-2-customer-lifecycle-service-popularity.md`

## Acceptance checklist

- [x] Canonical customer and service records reused.
- [x] Per-visit service outcome projection defined.
- [x] Versioned service metric definitions and observations defined.
- [x] Popularity formulas separated from raw service and economy data.
- [x] Popularity components and provenance modeled.
- [x] Optional demand profile is not treated as a historical fact.
- [ ] PostgreSQL migration execution and constraint validation.
- [ ] Tests for duration boundaries, aggregation, currencies and duplicate source events.
- [ ] Historical customer/service/popularity formulas verified against version-specific sources.
