# Phase 2 — Block 22: global configuration and game parameters

**Status:** schema and architecture documentation published; not executed or validated in PostgreSQL.  
**Purpose:** versioned, scoped and auditable configuration for the reconstructed game runtime.

## 1. Scope

This block defines how operators and authorized services manage game behavior without hardcoding every balance or runtime rule. It covers:

- Global and per-version configuration.
- Economy, progression and reward parameters.
- Simulation cadence and lifecycle parameters.
- Customer arrival and behavior profiles.
- Employee and service behavior.
- Recipe and content rules.
- Event and promotion settings.
- Platform/environment-specific settings.
- Feature flags and gradual rollout.
- Validation, approval, publication and rollback.

The schema stores configuration definitions and values. It does not decide historical values where evidence is missing.

## 2. New tables

| Table | Responsibility |
|---|---|
| `config_namespaces` | Organize configuration domains. |
| `config_parameter_definitions` | Define parameter type, default, allowed scopes and validation rules. |
| `config_sets` | Group related parameters into a manageable unit. |
| `config_set_versions` | Immutable, versioned snapshots scoped to build/environment/platform/region. |
| `config_values` | Values belonging to a specific immutable configuration version. |
| `config_validation_runs` | Record automated validation results and validator version. |
| `config_publications` | Approval, scheduling, activation, pause and rollback lifecycle. |
| `config_rollout_steps` | Ordered cohort or percentage rollout stages. |
| `config_feature_flags` | Registry of runtime feature switches. |
| `config_feature_flag_rules` | Scoped flag rules and targeting conditions. |

## 3. Configuration domains

Suggested namespaces and parameter families:

| Domain | Example parameter families |
|---|---|
| Economy | Currency rewards, purchase prices, costs, progression thresholds |
| Simulation | Tick policy, task limits, session lifecycle and scheduling |
| Customers | Arrival profiles, patience and behavior parameters |
| Employees | Movement, work profiles, service behavior and skills |
| Recipes | Unlock conditions, upgrade requirements and preparation rules |
| Events | Availability windows, objective rules and reward tiers |
| Runtime | Platform compatibility, performance limits and client capabilities |
| Social | Visit, gift, invitation and leaderboard settings |

These are categories, not historical numeric values. Values must be sourced from evidence or explicitly labeled as reconstruction design choices.

## 4. Versioning and resolution

A configuration set version identifies a complete snapshot and its intended target: game build, environment, platform and region. Published versions are immutable. A change creates a new version with a change summary and content hash.

Runtime resolution must be deterministic. Prefer the most specific matching scope (build + environment + platform + region), then apply an explicitly documented fallback chain, then the parameter default. If multiple candidates have the same priority, fail closed rather than selecting an arbitrary value.

Configuration must not silently cross incompatible game versions.

## 5. Validation and publication workflow

1. Create a draft configuration set version.
2. Add values and validate types, ranges, allowed scopes and cross-parameter invariants.
3. Run automated validation and retain the validator version and result.
4. Submit for approval; critical economy, reward, progression and simulation changes require an independent approver.
5. Publish immediately or schedule a controlled rollout.
6. Observe operational metrics and incidents during rollout.
7. Pause, complete or roll back based on explicit operational criteria.

Publication and rollback actions should also be recorded in the existing `admin_action_records` and security audit systems. This block does not duplicate the administrative audit ledger.

## 6. Feature flags and rollout

Feature flags support controlled activation by environment, build, platform or cohort. Rollout stages can increase exposure gradually. Cohort assignment must be deterministic and evaluated by trusted server-side logic.

A feature flag is not an authorization mechanism. It must never bypass account permissions, ownership checks, anti-abuse policies or server-side validation.

## 7. Security and reliability

- Never send secrets or privileged operational settings to game clients.
- Clients receive only the configuration subset compatible with their build and platform.
- Published versions remain immutable and traceable.
- Critical changes require separation of duties.
- Rollback creates a new publication referencing a known-good version; it does not erase history.
- Defaults and fallback behavior must be explicit.
- Parameter values require typed validation even though stored as JSONB.
- Runtime configuration should be cached with a known version/hash and a safe last-known-good policy.

## 8. Historical evidence boundary

The recovered client and community research establish that Restaurant City had versioned client behavior and data-driven content structures in at least some builds. They do not provide a complete original global configuration service, feature-flag system, rollout engine or parameter registry.

Therefore, this block is a modern reconstruction design. It does not claim that the original game used these table names, workflows or deployment mechanisms.

## 9. Validation required

1. Apply after the content, player, economy, simulation, security and admin schema dependencies.
2. Validate all foreign keys, unique constraints and migration ordering in PostgreSQL.
3. Test typed values, defaults, scope matching and deterministic fallback resolution.
4. Test incompatible-build rejection and client configuration filtering.
5. Test immutable published versions and rollback without history mutation.
6. Test approval separation for critical parameter changes.
7. Test deterministic feature-flag cohorts and staged rollout pause/resume.
8. Verify every publication and rollback is linked to administrative and security audit records.
9. Run simulation/economy regression tests against configuration changes before acceptance.

**Completion criterion:** files are published and verified in GitHub. No runtime configuration service, admin UI, feature flag evaluator or production rollout is deployed. Phase 2 remains in progress.
