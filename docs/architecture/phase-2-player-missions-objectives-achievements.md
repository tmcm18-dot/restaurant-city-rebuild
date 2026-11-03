# Phase 2 — Block 28: player missions, objectives, challenges and achievements

## Purpose

Model player-facing missions and challenges that exist outside a specific timed event. The schema supports tutorial tasks, permanent goals, repeatable daily/weekly activities, seasonal missions and multi-step chains without asserting that every category existed in every historical build.

This is a **modern reconstruction design**, not a recovered Playfish database schema. No mission catalog, thresholds, cadence, reward values or historical eligibility rules are seeded without evidence.

## Existing structures reused

| Existing block | Existing structures | Reuse |
|---|---|---|
| 2 — Player and restaurant state | `players`, `player_progress`, `player_unlocks` | Player identity, progress and unlock state |
| 4 — Economy and progression | `progression_events`, `reward_definitions`, `reward_grants` | Progression and authoritative reward ledger |
| 5 — Social systems | `achievement_definitions`, `player_achievements` | Single achievement catalog and player achievement state |
| 6 — Events and promotions | `event_objectives`, `player_event_objective_progress`, `event_participations` | Objectives that belong to a timed event remain event-scoped |
| 10 — Simulation lifecycle | `simulation_ticks`, `simulation_task_attempts` | Potential authoritative sources for server-side activity signals |
| 26 — Player telemetry | `analytics_events` | Aggregate behavioral analysis only; telemetry is not proof of rewards |

## New tables

- `mission_definitions`: stable mission identity and broad family.
- `mission_versions`: version-scoped presentation, eligibility, availability and repeat policy.
- `mission_objectives`: ordered objectives, targets and versioned rules.
- `mission_objective_dependencies`: prerequisites between objectives.
- `mission_achievement_links`: links mission completion to the existing achievement catalog.
- `player_mission_assignments`: a player's concrete mission instance, with idempotent assignment.
- `player_mission_objective_progress`: authoritative progress state per assignment/objective.
- `mission_progress_events`: deduplicated evidence events used to advance progress.
- `mission_reward_claims`: idempotent claims linked to the existing reward definitions/grants.

## Separation rules

1. A mission objective is not an event objective. Goals tied to an `event_participations` record stay in block 6.
2. Achievements are not redefined here. This block links to block 5's `achievement_definitions` and leaves `player_achievements` as the player achievement state.
3. XP, unlocks, currency and item grants are not stored as duplicate balances or reward payloads. They flow through the existing progression and reward ledgers.
4. Analytics events may help measure aggregate behavior, but mission completion must be based on validated server-side domain events.

## Lifecycle

1. Publish an immutable `mission_version` for a specific game version.
2. Evaluate availability and eligibility on the server.
3. Create a player assignment with a unique instance key and idempotency key.
4. Initialize objective progress and unlock objectives only when dependencies are met.
5. Consume authoritative server events, deduplicate them and update progress transactionally.
6. Complete the assignment only when the required objectives satisfy their rules.
7. Claim the reward atomically with creation of the corresponding `reward_grant`.
8. Record achievement progress through the existing achievement system when a configured link applies.

## Integrity and abuse prevention

- Never trust a client-supplied progress total or completion flag.
- Enforce assignment/objective/version consistency, eligibility windows and dependency acyclicity in the service layer.
- Use idempotency keys for assignment, progress ingestion and reward claims.
- Published mission versions are immutable; corrections create a new version.
- Do not use missions to pressure excessive purchases or create misleading urgency.
- Minimize personal data in snapshots; do not store chat text, credentials, payment details or precise location.
- Retention and privacy controls must follow current legal review; they are not claims about the original 2009–2012 game.

## Validation status

- Existing SQL dependencies were retrieved from the repository before design.
- The schema reuses existing event objectives and social achievements rather than duplicating them.
- The SQL file has **not** been executed against PostgreSQL.
- No mission catalog or historical challenge rules have been verified as part of this architecture block.
- No application handlers, scheduler, UI or reward-claim endpoint have been implemented.

## Files

- `database/schema/phase-2-player-missions-objectives-achievements.sql`
- `docs/architecture/phase-2-player-missions-objectives-achievements.md`

## Acceptance checklist

- [x] Mission identity and versioning separated.
- [x] Objective steps and prerequisites modeled.
- [x] Player assignments and progress modeled.
- [x] Progress evidence is server-event based and idempotent.
- [x] Existing achievement catalog reused.
- [x] Existing progression and reward ledgers reused.
- [x] Event objectives remain event-scoped.
- [ ] PostgreSQL migration execution and constraint validation.
- [ ] Service-level tests for eligibility, dependencies, deduplication and claims.
- [ ] Historical mission inventory with source-backed version coverage.
