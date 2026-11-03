-- Restaurant City Rebuild
-- Phase 2 / Block 14: audio, music, sound effects and player preferences.
-- Reuses rc2.assets / asset_metadata / asset_variants and versioned UI definitions.
-- Design only: no original audio files or unverified playback behavior are asserted.

CREATE TABLE rc2.audio_bus_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  bus_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  bus_kind TEXT NOT NULL
    CHECK (bus_kind IN ('master','music','ambience','effects','voice','ui','other')),
  default_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0
    CHECK (default_gain >= 0 AND default_gain <= 4),
  is_mutable BOOLEAN NOT NULL DEFAULT true,
  bus_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, bus_key)
);

CREATE TABLE rc2.audio_cues (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  cue_key TEXT NOT NULL,
  display_name TEXT,
  cue_kind TEXT NOT NULL
    CHECK (cue_kind IN ('music','ambience','sound_effect','voice','ui_feedback','other')),
  bus_id BIGINT REFERENCES rc2.audio_bus_definitions(id) ON DELETE SET NULL,
  playback_mode TEXT NOT NULL DEFAULT 'one_shot'
    CHECK (playback_mode IN ('one_shot','loop','randomized','sequence','adaptive','unknown')),
  default_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0
    CHECK (default_gain >= 0 AND default_gain <= 4),
  cooldown_ms INTEGER CHECK (cooldown_ms IS NULL OR cooldown_ms >= 0),
  priority SMALLINT NOT NULL DEFAULT 0,
  cue_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, cue_key)
);

CREATE TABLE rc2.audio_cue_variants (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cue_id BIGINT NOT NULL REFERENCES rc2.audio_cues(id) ON DELETE CASCADE,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  asset_variant_id BIGINT REFERENCES rc2.asset_variants(id) ON DELETE RESTRICT,
  variant_key TEXT NOT NULL DEFAULT 'default',
  locale_code TEXT,
  platform TEXT,
  codec TEXT,
  sample_rate_hz INTEGER CHECK (sample_rate_hz IS NULL OR sample_rate_hz > 0),
  channel_count SMALLINT CHECK (channel_count IS NULL OR channel_count > 0),
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  loop_start_ms BIGINT CHECK (loop_start_ms IS NULL OR loop_start_ms >= 0),
  loop_end_ms BIGINT CHECK (loop_end_ms IS NULL OR loop_end_ms >= 0),
  gain_adjustment NUMERIC(6,4) NOT NULL DEFAULT 1.0
    CHECK (gain_adjustment >= 0 AND gain_adjustment <= 4),
  variant_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (variant_status IN ('planned','available','verified','rejected','unavailable')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(cue_id, variant_key, locale_code, platform),
  CHECK (loop_start_ms IS NULL OR loop_end_ms IS NULL OR loop_end_ms > loop_start_ms)
);

CREATE TABLE rc2.audio_mix_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  platform TEXT NOT NULL,
  max_concurrent_voices INTEGER CHECK (max_concurrent_voices IS NULL OR max_concurrent_voices > 0),
  music_enabled_by_default BOOLEAN NOT NULL DEFAULT true,
  effects_enabled_by_default BOOLEAN NOT NULL DEFAULT true,
  ambience_enabled_by_default BOOLEAN NOT NULL DEFAULT true,
  ducking_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  concurrency_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  focus_loss_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, profile_key, platform)
);

CREATE TABLE rc2.audio_contexts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  context_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  context_kind TEXT NOT NULL
    CHECK (context_kind IN ('boot','loading','login','restaurant','shop','recipe_book',
      'profile','social','event','overlay','paused','other')),
  context_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, context_key)
);

CREATE TABLE rc2.audio_context_cues (
  context_id BIGINT NOT NULL REFERENCES rc2.audio_contexts(id) ON DELETE CASCADE,
  cue_id BIGINT NOT NULL REFERENCES rc2.audio_cues(id) ON DELETE RESTRICT,
  activation_mode TEXT NOT NULL DEFAULT 'enter'
    CHECK (activation_mode IN ('enter','exit','while_active','event','random_interval','manual')),
  priority SMALLINT NOT NULL DEFAULT 0,
  selection_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(context_id, cue_id, activation_mode)
);

CREATE TABLE rc2.audio_event_bindings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  cue_id BIGINT NOT NULL REFERENCES rc2.audio_cues(id) ON DELETE CASCADE,
  source_type TEXT NOT NULL
    CHECK (source_type IN ('ui_action','navigation_transition','service_event',
      'customer_event','employee_event','simulation_event','economy_event',
      'social_event','game_event','other')),
  source_key TEXT NOT NULL,
  trigger_key TEXT NOT NULL,
  binding_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  debounce_ms INTEGER CHECK (debounce_ms IS NULL OR debounce_ms >= 0),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, cue_id, source_type, source_key, trigger_key)
);

CREATE TABLE rc2.audio_player_preferences (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  platform TEXT NOT NULL,
  master_enabled BOOLEAN NOT NULL DEFAULT true,
  music_enabled BOOLEAN NOT NULL DEFAULT true,
  effects_enabled BOOLEAN NOT NULL DEFAULT true,
  ambience_enabled BOOLEAN NOT NULL DEFAULT true,
  voice_enabled BOOLEAN NOT NULL DEFAULT true,
  master_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0 CHECK (master_gain >= 0 AND master_gain <= 1),
  music_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0 CHECK (music_gain >= 0 AND music_gain <= 1),
  effects_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0 CHECK (effects_gain >= 0 AND effects_gain <= 1),
  ambience_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0 CHECK (ambience_gain >= 0 AND ambience_gain <= 1),
  voice_gain NUMERIC(6,4) NOT NULL DEFAULT 1.0 CHECK (voice_gain >= 0 AND voice_gain <= 1),
  preference_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(player_id, game_version_id, platform)
);

CREATE TABLE rc2.audio_playback_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  cue_id BIGINT REFERENCES rc2.audio_cues(id) ON DELETE SET NULL,
  cue_key_snapshot TEXT NOT NULL,
  playback_action TEXT NOT NULL
    CHECK (playback_action IN ('requested','started','completed','stopped','interrupted','failed','skipped')),
  playback_reason TEXT,
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  playback_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audio_playback_player_time
  ON rc2.audio_playback_records(player_id, occurred_at DESC);

-- Integrity and rights invariants requiring application validation:
-- 1. A cue's bus and all cue/context/event bindings must belong to the same game version.
-- 2. A cue variant's asset_variant_id must belong to its asset_id.
-- 3. Audio assets must pass the same rights checks as all other assets; hashes are not licenses.
-- 4. Playback telemetry is optional and must not store raw user/device secrets.
-- 5. Client preferences are user experience settings, not authoritative game economy state.
-- 6. Event bindings use source_type/source_key; validate keys against the corresponding domain registry.
-- 7. Prevent duplicate/overlapping loops and enforce concurrency/ducking rules in the audio runtime.
-- 8. Unknown original volume levels, track lists, codec settings and triggers must remain unset.
-- 9. This design has not been executed; validate SQL, migration order and constraints in PostgreSQL.
