# Phase 2 — Block 14: audio, music and sound system

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 1, 2, 10, 11, 12 and 13.  
**Scope:** versioned sound catalog, music/effects, playback contexts, event triggers, mixing rules and player preferences.

## 1. Objective

Create a version-aware audio model for the Restaurant City reconstruction. It distinguishes the audio file from the cue that requests playback, the context in which it is used, the event that triggers it and the player's preferences.

The schema does not assume that a sound or music track has been recovered merely because a filename, class reference or community recollection exists.

## 2. Reuse of existing asset and UI systems

- `rc2.assets` remains the canonical file registry.
- `rc2.asset_metadata` stores media metadata, including audio duration where inspected.
- `rc2.asset_variants` stores source/derived encodings and hashes.
- `rc2.asset_packages` and delivery groups organize resource packages.
- `rc2.ui_actions` and `rc2.ui_navigation_transitions` provide possible UI event sources.
- `rc2.players` and `rc2.player_client_sessions` identify players and client sessions.
- Existing simulation, service, customer, employee, event and economy systems remain the source of domain events.

This block does not duplicate audio files, package delivery or general UI action definitions.

## 3. New tables

| Table | Responsibility |
|---|---|
| `audio_bus_definitions` | Versioned output groups: master, music, ambience, effects, voice and UI. |
| `audio_cues` | Logical sound/music cue, playback mode, bus, priority and evidence. |
| `audio_cue_variants` | File/encoding variants linked to the canonical asset and optional asset variant. |
| `audio_mix_profiles` | Platform-specific concurrency, ducking, focus-loss and default mix rules. |
| `audio_contexts` | Game contexts such as loading, restaurant, shop, social or overlays. |
| `audio_context_cues` | Cues activated on entry, exit, while active or by a context event. |
| `audio_event_bindings` | Maps a domain/UI event key to a cue and trigger. |
| `audio_player_preferences` | Per-player, per-version, per-platform mute and gain preferences. |
| `audio_playback_records` | Optional operational history of requested, started, completed or interrupted playback. |

## 4. Audio inventory and ingestion

1. Register the original file in `rc2.assets`, with source, version, hash, size, recovery state and rights status.
2. Inspect the file and record MIME type, codec, duration, sample rate and channels in asset metadata or cue variant metadata.
3. Create an `audio_cues` record only when there is evidence for a distinct logical sound or track.
4. Link the cue to one or more verified file variants.
5. Record the game context and triggering event separately.
6. Keep unknown duration, codec, loop points, gain and trigger fields null or at explicitly unknown defaults.
7. Preserve source references and evidence confidence for every historical claim.

## 5. Playback behavior

The model supports:
- one-shot effects, such as a click or confirmation;
- looping music or ambience;
- randomized or sequenced cue selection;
- priority and cooldown controls;
- separate buses and player-controlled gains;
- optional ducking when a higher-priority cue plays;
- interruption when the game loses focus or changes context.

These are capabilities of the reconstruction schema, not verified descriptions of the original implementation. Actual runtime rules must be established from build-specific code, resource files or recordings.

## 6. Event integration

A UI click can be represented by a UI action key; service, customer, employee, simulation, economy and event systems can emit their own event keys. The audio runtime resolves those keys to cues through `audio_event_bindings`.

The binding is intentionally declarative. The application must validate `source_type/source_key` against the appropriate domain registry and ensure that cue, event and game version agree.

## 7. Player preferences and privacy

Mute toggles and gain settings are stored per player, game version and platform so that incompatible client generations do not overwrite each other's settings. Preference changes should be synchronized through the existing client-server contract when persistence is required.

Playback records are optional diagnostics. They should be sampled or retained only when useful, and must not include authentication tokens, raw device identifiers or unrelated personal data.

## 8. Historical limits

The inspected client repository references a separate `sound_asset.swf` resource library for build 0.9.143a. This supports treating sound resources as a distinct asset family for that build.

The current evidence does not provide a complete original soundtrack, complete sound-effect list, verified cue-to-event map, exact volume levels, codec inventory, loop points or complete loading/mixing behavior across 2009–2012. Those values are deliberately not seeded here.

The general Playfish architecture interview discusses CDN/object storage at platform level; it does not establish Restaurant City's exact audio delivery or caching implementation.

## 9. Acceptance and validation

1. Apply the Phase 2 SQL migrations in dependency order on a clean PostgreSQL database.
2. Verify cue/bus/context version consistency.
3. Verify that each asset variant belongs to the cue's asset.
4. Test one-shot, loop, randomized and interrupted playback in the runtime.
5. Test mute/gain preferences across sessions and platforms.
6. Test concurrency limits, cooldown and ducking without audio clipping.
7. Confirm UI/domain event bindings resolve to real registered events.
8. Confirm inaccessible or restricted assets cannot be packaged for redistribution.
9. Compare at least one cue and trigger against a preserved build before marking it historically confirmed.

**Completion criterion for this block:** schema and documentation are published and retrievable. Audio recovery, runtime playback, PostgreSQL validation and historical cue verification remain pending. Phase 2 remains in progress.
