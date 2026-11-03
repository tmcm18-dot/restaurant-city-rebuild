-- Restaurant City Rebuild
-- Phase 2 / Block 15: localization, languages and translations.
-- Reuses versioned recipe/ingredient/item names and the UI string table from block 13.
-- Design only: no unverified translations or locale coverage are seeded.

CREATE TABLE rc2.locale_definitions (
  locale_code TEXT PRIMARY KEY,
  language_name TEXT NOT NULL,
  native_language_name TEXT NOT NULL,
  script_code TEXT,
  region_code TEXT,
  text_direction TEXT NOT NULL DEFAULT 'ltr'
    CHECK (text_direction IN ('ltr','rtl','unknown')),
  locale_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (locale_status IN ('planned','active','deprecated','unknown')),
  locale_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.locale_fallbacks (
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE CASCADE,
  fallback_locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE RESTRICT,
  priority SMALLINT NOT NULL DEFAULT 0,
  fallback_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(locale_code, fallback_locale_code),
  CHECK(locale_code <> fallback_locale_code)
);

CREATE TABLE rc2.localization_keys (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  namespace TEXT NOT NULL,
  string_key TEXT NOT NULL,
  description TEXT,
  content_kind TEXT NOT NULL DEFAULT 'plain'
    CHECK (content_kind IN ('plain','rich_text','label','description','message',
      'tooltip','notification','dialog','pluralizable','formatted','other')),
  parameter_schema JSONB NOT NULL DEFAULT '{}'::jsonb,
  is_user_visible BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(namespace, string_key)
);

CREATE TABLE rc2.localization_text_entries (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE CASCADE,
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code),
  entry_role TEXT NOT NULL
    CHECK (entry_role IN ('source','translation','fallback','community_suggestion')),
  source_locale_code TEXT REFERENCES rc2.locale_definitions(locale_code),
  text_value TEXT NOT NULL,
  translator_or_source TEXT,
  translation_status TEXT NOT NULL DEFAULT 'unreviewed'
    CHECK (translation_status IN ('unreviewed','machine_draft','human_draft',
      'reviewed','approved','rejected','obsolete','disputed')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  valid_from TIMESTAMPTZ,
  valid_to TIMESTAMPTZ,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK(valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from),
  CHECK(entry_role <> 'source' OR source_locale_code IS NULL OR source_locale_code = locale_code)
);

CREATE UNIQUE INDEX uq_localization_text_entry_version
  ON rc2.localization_text_entries(localization_key_id, game_version_id, locale_code, entry_role)
  WHERE valid_to IS NULL;

CREATE TABLE rc2.localization_plural_forms (
  text_entry_id BIGINT NOT NULL REFERENCES rc2.localization_text_entries(id) ON DELETE CASCADE,
  plural_category TEXT NOT NULL
    CHECK (plural_category IN ('zero','one','two','few','many','other')),
  text_value TEXT NOT NULL,
  PRIMARY KEY(text_entry_id, plural_category)
);

CREATE TABLE rc2.localization_recipe_bindings (
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id) ON DELETE CASCADE,
  field_key TEXT NOT NULL,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE RESTRICT,
  PRIMARY KEY(recipe_version_id, field_key),
  CHECK(field_key IN ('display_name','description','unlock_hint','special_note'))
);

CREATE TABLE rc2.localization_ingredient_bindings (
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id) ON DELETE CASCADE,
  field_key TEXT NOT NULL,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE RESTRICT,
  PRIMARY KEY(ingredient_version_id, field_key),
  CHECK(field_key IN ('display_name','description','rarity_label'))
);

CREATE TABLE rc2.localization_item_bindings (
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id) ON DELETE CASCADE,
  field_key TEXT NOT NULL,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE RESTRICT,
  PRIMARY KEY(item_version_id, field_key),
  CHECK(field_key IN ('display_name','description','category_label','unlock_hint'))
);

CREATE TABLE rc2.localization_ui_bindings (
  ui_string_id BIGINT NOT NULL REFERENCES rc2.ui_localized_strings(id) ON DELETE CASCADE,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE RESTRICT,
  PRIMARY KEY(ui_string_id)
);

CREATE TABLE rc2.localization_review_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  text_entry_id BIGINT NOT NULL REFERENCES rc2.localization_text_entries(id) ON DELETE CASCADE,
  previous_status TEXT,
  new_status TEXT NOT NULL
    CHECK (new_status IN ('unreviewed','machine_draft','human_draft',
      'reviewed','approved','rejected','obsolete','disputed')),
  reviewer_reference TEXT,
  review_notes TEXT,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  reviewed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_localization_text_lookup
  ON rc2.localization_text_entries(locale_code, game_version_id, localization_key_id);

CREATE INDEX idx_localization_review_queue
  ON rc2.localization_text_entries(translation_status, locale_code, game_version_id);

-- Integrity checks requiring application validation:
-- 1. Fallback chains must be acyclic; locale resolution must stop deterministically.
-- 2. Only one active approved text per key/version/locale should be served at runtime.
-- 3. Every binding's key namespace and expected content_kind must match its domain field.
-- 4. Bound text version must match the bound recipe/ingredient/item/UI version.
-- 5. Placeholder names/types must match source and translation entries.
-- 6. Rich text must be sanitized and use an allowlisted markup format.
-- 7. Do not silently substitute a translation when source evidence is disputed.
-- 8. The existing ui_localized_strings table remains as the block-13 UI source inventory;
--    localization_ui_bindings connects those records to the shared translation catalog.
-- 9. This design has not been executed; validate SQL, migration order and constraints in PostgreSQL.
