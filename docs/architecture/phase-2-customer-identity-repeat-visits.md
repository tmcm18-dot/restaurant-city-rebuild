# Phase 2 — Block 31: persistent NPC identity and repeat visits

## Purpose

Model an optional persistent identity for simulated NPC customers so multiple visits can be linked to the same customer and a restaurant can analyze repeat visits. This is a modern reconstruction proposal. It does **not** establish that the original Restaurant City preserved NPC identities across visits or offered loyalty tiers, relationship scores or return bonuses.

## Dependency review

Retrieved existing schemas before design:

- Block 2: `players`, `restaurants`, `restaurant_sessions`, `customer_visits`.
- Block 8: `customer_archetypes`, `customer_visit_behavior`, `customer_satisfaction_events`.
- Block 29: `customer_service_outcomes`, service-quality and popularity observations.
- Block 30: feedback and complaint records.
- Block 4: existing reward definitions/grants and progression ledgers.

The canonical `customer_visits` table remains unchanged. This block adds optional identity links and relationship/return analysis; it does not create a second visit ledger or reward ledger.

## New tables

| Table | Responsibility |
|---|---|
| `customer_identity_profiles` | Persistent opaque NPC identity scoped to a restaurant/world/session. |
| `customer_visit_identity_links` | Links a canonical visit to at most one persistent identity, with match provenance. |
| `customer_relationship_definitions` | Version-scoped definitions for optional relationship dimensions. |
| `customer_relationship_states` | Current relationship state for an identity and definition. |
| `customer_relationship_events` | Idempotent event history behind relationship changes. |
| `customer_return_metrics` | Cohort/window-based repeat-visit observations. |

## Identity and repeat-visit flow

1. The simulation creates a canonical customer visit.
2. If the runtime has a stable server-issued NPC identity, it may link the visit to an existing profile or create one.
3. The link records how the match was made and optional confidence.
4. Identity visit count and first/last-seen timestamps update in the same transaction as the link.
5. Relationship events may update version-scoped relationship state when an explicit rule exists.
6. Return metrics are calculated from linked visits under a documented cohort and observation-window definition.

Do not link customers using display name, archetype, appearance or generic customer type alone. Those values are not unique identifiers.

## Relationship and loyalty boundary

This block models relationship state generically. It does not introduce a new points balance, currency, unlock catalog or reward ledger. If a verified loyalty mechanic later requires a reward, reuse Block 4's `reward_definitions` and `reward_grants`; do not create parallel grants.

A relationship score is not automatically a historical loyalty score. Tiers, thresholds, benefits, return bonuses and effects on popularity or customer demand remain unpopulated until evidence supports them for an exact game version.

## Return metrics

A repeat-visit rate is meaningful only when its calculation specifies:

- Which identities are eligible.
- What qualifies as a repeat visit.
- Cohort start/end and observation window.
- Whether the same restaurant or a broader game-world scope is measured.
- How merged, retired or deleted identities are treated.
- How incomplete identity links and late-arriving visits are handled.

Player retention and login/session analytics are separate from NPC repeat visits and must not be conflated.

## Privacy and integrity

- Identity keys are opaque and must not contain real-world personal information.
- Each visit links to at most one identity.
- Relationship event ingestion is idempotent.
- Identity counters and timestamps must update transactionally.
- Keep the canonical visit record authoritative.
- Preserve source snapshots and calculation rules for reproducible metrics.

## Historical evidence status

No version-specific primary evidence has been established here for persistent NPC identities, repeat-visit tracking, customer loyalty levels or return bonuses in Restaurant City. The schema is an optional reconstruction capability, not a recovered historical mechanic.

## Validation status

- [x] Dependency schemas retrieved from GitHub before design.
- [x] Canonical customer visits reused.
- [x] Persistent identity and visit-link provenance separated.
- [x] Relationship state and event history separated.
- [x] Return metrics require explicit cohort/window rules.
- [x] Existing reward ledger reused by design; no duplicate reward tables.
- [ ] Execute migration against PostgreSQL and validate all FK targets.
- [ ] Test concurrent visit linking, idempotency and identity merge behavior.
- [ ] Test cohort calculations and late-arriving events.
- [ ] Verify any claimed historical NPC persistence/loyalty feature against exact-version sources.

## Files

- `database/schema/phase-2-customer-identity-repeat-visits.sql`
- `docs/architecture/phase-2-customer-identity-repeat-visits.md`

## Acceptance checklist

- [x] Optional persistent NPC identity model defined.
- [x] Visit links preserve matching provenance.
- [x] Relationship changes have an auditable event history.
- [x] Repeat-visit metrics are cohort/window-scoped.
- [ ] PostgreSQL migration and constraint validation.
- [ ] Runtime identity assignment, merge process and metric jobs are not implemented.
