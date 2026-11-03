-- Restaurant City Rebuild
-- Phase 2 / Block 12: asset catalog extensions, packages and delivery metadata.
-- Reuses rc2.assets as the canonical file registry. No copyrighted binary is embedded here.
-- Reconstruction design only; formats and bundle composition require version-scoped evidence.

CREATE TABLE rc2.asset_metadata (
  asset_id BIGINT PRIMARY KEY REFERENCES rc2.assets(id) ON DELETE CASCADE,
  media_family TEXT NOT NULL
    CHECK (media_family IN ('image','sprite','vector','movie_clip','model_3d','animation',
      'audio','font','texture','ui','data','other','unknown')),
  mime_type TEXT,
  file_extension TEXT,
  pixel_width INTEGER CHECK (pixel_width IS NULL OR pixel_width > 0),
  pixel_height INTEGER CHECK (pixel_height IS NULL OR pixel_height > 0),
  frame_count INTEGER CHECK (frame_count IS NULL OR frame_count >= 0),
  frame_rate NUMERIC(8,3) CHECK (frame_rate IS NULL OR frame_rate > 0),
  audio_duration_ms BIGINT CHECK (audio_duration_ms IS NULL OR audio_duration_ms >= 0),
  color_space TEXT,
  alpha_channel BOOLEAN,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  inspected_at TIMESTAMPTZ,
  inspection_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (inspection_status IN ('pending','partial','inspected','failed','not_applicable'))
);

CREATE TABLE rc2.asset_variants (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE CASCADE,
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  variant_key TEXT NOT NULL,
  variant_role TEXT NOT NULL DEFAULT 'source'
    CHECK (variant_role IN ('source','optimized','thumbnail','preview','transcoded','derived','other')),
  parent_variant_id BIGINT REFERENCES rc2.asset_variants(id) ON DELETE SET NULL,
  sha256 CHAR(64),
  file_size_bytes BIGINT CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
  mime_type TEXT,
  storage_key TEXT,
  transformation_spec JSONB NOT NULL DEFAULT '{}'::jsonb,
  rights_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK (rights_status IN ('owned','licensed','permission_pending','restricted','unknown')),
  variant_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (variant_status IN ('planned','available','verified','rejected','unavailable')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(asset_id, game_version_id, variant_key)
);

CREATE INDEX idx_asset_variants_hash ON rc2.asset_variants(sha256);

CREATE TABLE rc2.asset_symbols (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE CASCADE,
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  symbol_key TEXT NOT NULL,
  export_name TEXT,
  linked_class_name TEXT,
  symbol_type TEXT NOT NULL
    CHECK (symbol_type IN ('bitmap','vector','movie_clip','button','font','sound',
      'model','animation','other','unknown')),
  width NUMERIC(12,3),
  height NUMERIC(12,3),
  origin_x NUMERIC(12,3),
  origin_y NUMERIC(12,3),
  frame_count INTEGER CHECK (frame_count IS NULL OR frame_count >= 0),
  frame_rate NUMERIC(8,3) CHECK (frame_rate IS NULL OR frame_rate > 0),
  symbol_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(asset_id, game_version_id, symbol_key)
);

CREATE INDEX idx_asset_symbols_export_name ON rc2.asset_symbols(export_name);

CREATE TABLE rc2.asset_dependencies (
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE CASCADE,
  depends_on_asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  dependency_kind TEXT NOT NULL DEFAULT 'runtime'
    CHECK (dependency_kind IN ('runtime','embedded','linked_symbol','font','audio','model','other')),
  dependency_order INTEGER,
  dependency_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  PRIMARY KEY(asset_id, depends_on_asset_id, dependency_kind),
  CHECK (asset_id <> depends_on_asset_id)
);

CREATE TABLE rc2.asset_packages (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  package_key TEXT NOT NULL,
  display_name TEXT,
  package_type TEXT NOT NULL
    CHECK (package_type IN ('bootstrap','core','scene','avatar','audio','locale',
      'event','patch','optional','unknown')),
  package_version TEXT,
  manifest_format TEXT,
  manifest_sha256 CHAR(64),
  total_size_bytes BIGINT CHECK (total_size_bytes IS NULL OR total_size_bytes >= 0),
  package_status TEXT NOT NULL DEFAULT 'catalogued'
    CHECK (package_status IN ('catalogued','available','partial','missing','restricted','retired')),
  source_asset_id BIGINT REFERENCES rc2.assets(id),
  rights_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK (rights_status IN ('owned','licensed','permission_pending','restricted','unknown')),
  package_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, package_key, package_version)
);

CREATE TABLE rc2.asset_package_entries (
  package_id BIGINT NOT NULL REFERENCES rc2.asset_packages(id) ON DELETE CASCADE,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  entry_key TEXT NOT NULL,
  entry_path TEXT,
  entry_order INTEGER,
  is_required BOOLEAN NOT NULL DEFAULT true,
  entry_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(package_id, asset_id, entry_key),
  UNIQUE(package_id, entry_path)
);

CREATE TABLE rc2.asset_delivery_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  platform TEXT NOT NULL,
  delivery_mode TEXT NOT NULL
    CHECK (delivery_mode IN ('eager','on_demand','progressive','hybrid','unknown')),
  cache_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  preload_groups JSONB NOT NULL DEFAULT '[]'::jsonb,
  compatibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, profile_key, platform)
);

CREATE TABLE rc2.asset_delivery_groups (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  delivery_profile_id BIGINT NOT NULL REFERENCES rc2.asset_delivery_profiles(id) ON DELETE CASCADE,
  group_key TEXT NOT NULL,
  group_purpose TEXT NOT NULL
    CHECK (group_purpose IN ('startup','restaurant_scene','avatar','ui','audio',
      'event','locale','optional','other')),
  load_priority INTEGER,
  required_for_start BOOLEAN NOT NULL DEFAULT false,
  group_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(delivery_profile_id, group_key)
);

CREATE TABLE rc2.asset_delivery_group_entries (
  delivery_group_id BIGINT NOT NULL REFERENCES rc2.asset_delivery_groups(id) ON DELETE CASCADE,
  package_id BIGINT REFERENCES rc2.asset_packages(id) ON DELETE RESTRICT,
  asset_id BIGINT REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  entry_role TEXT NOT NULL DEFAULT 'content',
  entry_order INTEGER,
  PRIMARY KEY(delivery_group_id, entry_role, entry_order),
  CHECK (package_id IS NOT NULL OR asset_id IS NOT NULL)
);

CREATE TABLE rc2.asset_processing_jobs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE CASCADE,
  job_type TEXT NOT NULL
    CHECK (job_type IN ('inspect','hash','extract_metadata','generate_preview','transcode',
      'validate_dependencies','package_manifest','other')),
  job_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (job_status IN ('queued','running','succeeded','failed','cancelled','skipped')),
  tool_name TEXT,
  tool_version TEXT,
  input_sha256 CHAR(64),
  output_sha256 CHAR(64),
  parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
  result_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  error_detail TEXT,
  queued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (started_at IS NULL OR started_at >= queued_at),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE INDEX idx_asset_processing_jobs_queue
  ON rc2.asset_processing_jobs(job_status, queued_at);

CREATE TABLE rc2.asset_usage_bindings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  entity_type TEXT NOT NULL
    CHECK (entity_type IN ('item_version','recipe_version','event_version','ui_component',
      'avatar_component','scene','other')),
  entity_id BIGINT NOT NULL,
  usage_role TEXT NOT NULL,
  usage_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(asset_id, game_version_id, entity_type, entity_id, usage_role)
);

CREATE INDEX idx_asset_usage_entity
  ON rc2.asset_usage_bindings(entity_type, entity_id);

-- Integrity and rights invariants:
-- 1. rc2.assets remains the canonical asset identity; these tables only add typed metadata.
-- 2. SHA-256 identifies bytes, not legal ownership. Rights must be assessed independently.
-- 3. Never commit restricted game binaries or copyrighted art/audio to this repository
--    without explicit authorization. Store metadata, hashes and lawful source references instead.
-- 4. A derived preview/transcode inherits restrictions unless rights review explicitly permits it.
-- 5. Do not treat a filename, symbol name or package label as proof of asset contents.
-- 6. Dependency cycles and cross-version package references require ingestion validation.
-- 7. Package manifests must be deterministic and hashed; entry ordering must be stable.
-- 8. Cache invalidation must key on content hash and contract/build compatibility, not filename alone.
-- 9. Delivery groups are a proposed reconstruction abstraction; no original preload strategy is asserted.
-- 10. Polymorphic asset_usage_bindings.entity_id requires application validation against entity_type.
-- 11. This is a design artifact; validate PostgreSQL syntax, migration order and constraints before use.
