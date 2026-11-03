# Phase 2 — Block 12: asset catalog, packages and delivery

**Status:** design documented and published; not executed or validated in PostgreSQL.  
**Scope:** asset metadata, symbol inventory, dependencies, package manifests, delivery groups, cache policy and processing history.

## 1. Purpose

Extend the canonical asset registry from Block 1 so the reconstruction can inventory, inspect, version, package and deliver visual/audio resources without embedding the files themselves in the database.

This is a proposed reconstruction model. It does not claim that the original Playfish asset pipeline used these table names or the same packaging/cache strategy.

## 2. Historical evidence and boundaries

The inspected community client for build **0.9.143a** documents separate SWF resource libraries, including names such as `game_asset.swf`, `avatar_asset.swf`, `indoor_asset.swf`, `outdoor_asset.swf`, `ingredient_asset.swf` and `sound_asset.swf`. The code inspection also found an Away3D-based avatar animation path with cached isometric representations.

These findings justify tracking separate asset files, symbols, media families and dependencies for that build. They do not prove that every asset library was recovered, that every furniture item was 3D, or that later 2011–2012 builds used an identical package layout.

The earlier `rc2.assets` table remains the canonical registry for filename, asset type, game version, SHA-256, file size, origin, rights status and recovery status.

## 3. New tables

| Table | Responsibility |
|---|---|
| `asset_metadata` | Typed media metadata: MIME, dimensions, frames, frame rate, duration and inspection status. |
| `asset_variants` | Source, optimized, preview or derived byte variants with independent hashes and rights. |
| `asset_symbols` | Exported symbols/classes and their geometry or timeline metadata within an asset file. |
| `asset_dependencies` | Links between asset files and their runtime/embedded dependencies. |
| `asset_packages` | Version-scoped package identity and manifest metadata. |
| `asset_package_entries` | Assets contained in a package and their stable entry paths/order. |
| `asset_delivery_profiles` | Platform-specific delivery and cache policy for a game version. |
| `asset_delivery_groups` | Logical groups such as startup, restaurant scene, avatar, UI and audio. |
| `asset_delivery_group_entries` | Assets/packages included in each delivery group. |
| `asset_processing_jobs` | Inspection, hashing, extraction, preview/transcode and validation job history. |
| `asset_usage_bindings` | Version-scoped links from assets to the game entities/components that use them. |

## 4. Ingestion and inspection workflow

1. Register the source file in `rc2.assets`; record its origin, version, file size, SHA-256, recovery state and rights status.
2. Create `asset_metadata` only after inspecting the file. Leave unknown dimensions, frame rates and formats null rather than guessing.
3. Record exported symbols/classes in `asset_symbols`, including the source locator and evidence reference where available.
4. Register file-to-file dependencies in `asset_dependencies`; do not infer dependencies from filenames alone.
5. Add the file to a version-scoped `asset_packages` manifest and its ordered entries.
6. Record any permitted derivatives in `asset_variants`, with a new hash and explicit transformation metadata.
7. Build delivery groups and cache rules only after the target client/runtime and its loading behavior are established.
8. Keep every inspection/transformation operation in `asset_processing_jobs` so the result is reproducible.

## 5. Runtime delivery model

The model supports eager, on-demand, progressive or hybrid delivery without choosing one as historical fact.

A future client can load a minimal startup group, then request scene/avatar/UI/audio groups as needed. The server or static asset host should provide immutable, content-addressed resources; cache keys should include content hash and compatibility/build context. A manifest change must be detectable independently of the filename.

A package manifest should be deterministic: stable entry ordering, explicit required/optional status, version, total size when known and a hash of the manifest itself.

## 6. Rights and preservation controls

- SHA-256 proves byte identity, not permission to redistribute.
- The existing `rights_status` and `recovery_status` fields remain authoritative for the file record.
- Derived previews and transcodes do not automatically become free of the source asset's restrictions.
- Do not commit original SWF files, protected images, models, sounds or fonts to this repository without explicit authorization.
- Metadata, hashes, source references and original research notes can be stored separately where lawful.
- Keep private caches isolated; do not upload browser profiles or unrelated user data.

## 7. What is not yet known

- Complete list and contents of every asset SWF for all 2009–2012 builds.
- Full exported symbol inventory, linked class map and file dependency graph.
- Exact texture/model/bitmap formats and compression settings.
- Whether late builds changed package boundaries, naming or loading behavior.
- Original CDN/cache headers, preload groups, retry rules and invalidation strategy.
- Exact association between every item/recipe/avatar and its visual/audio resources.

No values are seeded for these unknowns. The schema records evidence and inspection results when obtained.

## 8. Validation required

1. Apply all Phase 2 SQL files in dependency order to a clean PostgreSQL database.
2. Check uniqueness behavior for nullable version fields and package paths.
3. Add validation for dependency cycles, cross-version references and polymorphic usage bindings.
4. Test deterministic manifest generation and checksum verification.
5. Test interrupted processing jobs, retry/idempotency and partial extraction.
6. Verify cache invalidation when bytes or compatibility metadata change.
7. Review rights inheritance for every derivative and delivery package.
8. Confirm no protected binary or asset has been committed without authorization.

**Completion criterion for this block:** SQL and architecture documentation are published and retrieved from GitHub. This is a documentation milestone only; Phase 2 remains in progress until PostgreSQL validation and integration tests are complete.
