# Phase 2 — Block 25: release, deployment and client updates

**Status:** schema and documentation published; no CI/CD, distribution service or client updater deployed.  
**Dependencies:** Blocks 11 (client/server contracts), 12 (assets and packages), 16 (compatibility/performance), 18 (backup/recovery), 19 (observability), 20 (QA), 21 (admin), 22 (configuration) and 23 (migrations).

## 1. Purpose

Define a controlled path from a source revision to a validated release, publication channel, gradual rollout and verified client installation.

This is a modern reconstruction architecture. It does not claim that the original Restaurant City used these exact tables, channels, manifests or deployment practices.

## 2. New tables

| Table | Responsibility |
|---|---|
| `release_channels` | Development, test, beta, production and legacy archive channels. |
| `release_definitions` | Immutable identity and lifecycle of each release. |
| `release_channel_assignments` | Channel publication and status. |
| `release_artifacts` | Build outputs, migration files, manifests, packages and checksums. |
| `release_asset_package_bindings` | Asset packages required or optional for a release. |
| `release_dependency_rules` | Required application, API, schema, platform and configuration versions. |
| `release_validation_runs` | QA, integrity, compatibility and migration validation evidence. |
| `release_rollout_plans` | Approved target cohorts, platforms, regions and rollback target. |
| `release_rollout_steps` | Ordered rollout percentages, health gates and outcomes. |
| `client_update_manifests` | Platform-specific update manifest and strategy. |
| `client_update_manifest_entries` | Ordered download/replace/add/remove/verify operations. |
| `release_installation_events` | Update and installation lifecycle telemetry. |
| `release_compatibility_gates` | Allow, warn, block, require-update and read-only decisions. |
| `release_incident_links` | Links releases to operational incidents. |

## 3. Release lifecycle

1. Create a release definition tied to a game version and, where applicable, a registered client build and API contract.
2. Build artifacts in a controlled CI environment.
3. Store artifact references, sizes, SHA-256 checksums, signatures and rights status.
4. Bind the required asset packages and declare runtime dependencies.
5. Run automated QA, compatibility, migration and artifact-integrity validation.
6. Obtain explicit release approval.
7. Publish to a non-production channel first.
8. Run a staged rollout with health gates.
9. Promote to wider cohorts only after the preceding step succeeds.
10. Mark the release complete only after installation and runtime verification criteria are met.

Published releases are immutable. Fixes create a new release rather than silently replacing artifacts.

## 4. Client update strategy

The manifest describes a platform-specific update. Supported strategies are full package, delta, hybrid, asset-only and mandatory reinstall.

Each entry identifies a release artifact and a controlled operation. The client must verify the downloaded artifact before applying it. A failed checksum or signature blocks installation.

A delta update must declare its minimum installed build and target build. If the installed build is outside the supported range, the updater must use a compatible full update or a documented recovery path.

## 5. Compatibility gates

Before serving or installing a release, evaluate:
- Client build and platform.
- API contract version and capabilities.
- Database schema version.
- Required asset packages and delivery profile.
- Configuration publication.
- Maintenance or security restrictions.

A client that is no longer safe to write may be restricted to read-only or required to update. Do not block an old build solely because it is old; the gate must be based on a documented compatibility or security rule.

## 6. Gradual rollout and health gates

A rollout plan defines target cohorts, platforms, regions and ordered steps. Each step records its target percentage and health conditions.

Operational signals should include:
- Installation and launch success.
- Client/server protocol errors.
- API error rates and latency.
- Simulation and persistence failures.
- Asset download and integrity failures.
- Database migration and reconciliation status.
- Player-state anomalies and incident rate.

The actual thresholds belong in approved operational configuration; this schema does not invent thresholds or claim they have been measured.

## 7. Database and player-state safety

- Database migrations execute through Block 23's trusted migration runner.
- Verify a usable backup/restore point before destructive migrations.
- Do not run migration SQL from the client.
- Do not delete player progress as an update shortcut.
- Keep release artifacts and migration checksums traceable.
- If a release is rolled back, distinguish application rollback from data rollback. Irreversible data changes require forward repair or a tested compensation/recovery procedure.

## 8. Security and rights

- Sign release manifests and verify signatures before installation.
- Verify SHA-256 for every artifact.
- Keep storage references private where appropriate; do not expose secrets in manifests.
- Restrict release approval and production publication to authorized roles.
- Preserve audit records for approval, rollout, pause, abort and rollback.
- Record rights status for client binaries, assets and other packaged material. Do not redistribute protected historical game files without authorization.

## 9. Historical evidence boundary

Research has identified a decompiled Restaurant City client build and separately named SWF asset packages in community materials. This does not establish the complete original build pipeline, official update manifest format, distribution channels, signing process or CDN behavior. The release model here is a proposed implementation architecture.

## 10. Validation required

1. Apply the DDL after all referenced schema tables exist.
2. Test release immutability and artifact checksum/signature verification.
3. Test required dependency and compatibility gates.
4. Build and verify full and delta manifests using authorized test artifacts.
5. Simulate interrupted downloads, corrupted artifacts and insufficient storage.
6. Test rollout pause, abort, promotion and rollback.
7. Verify database migration ordering and backup readiness.
8. Confirm old-client policy does not permit unsafe writes or discard valid player progress.
9. Verify installation events and incidents are correlated and sanitized.

**Completion criterion:** SQL and documentation are published and fetched from GitHub. No build pipeline, signing service, CDN, updater, production rollout or PostgreSQL validation has been executed. Phase 2 remains in progress.
