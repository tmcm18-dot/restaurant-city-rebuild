-- Restaurant City Rebuild
-- Phase 2 / Block 24: advanced regionalization and locale runtime profiles.
-- Extends Block 15 localization; intentionally does not duplicate locale_definitions,
-- locale_fallbacks, localization_keys, text entries, plural forms or domain bindings.
-- Proposed reconstruction schema; no historical regional values are seeded.

CREATE TABLE rc2.regional_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  region_key TEXT NOT NULL UNIQUE,
  region_name TEXT NOT NULL,
  default_locale_code TEXT REFERENCES rc2.locale_definitions(locale_code) ON DELETE RESTRICT,
  region_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (region_status IN ('planned','active','deprecated','restricted')),
  region_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.locale_runtime_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE CASCADE,
  profile_version TEXT NOT NULL,
  calendar_system TEXT NOT NULL DEFAULT 'gregory',
  numbering_system TEXT,
  date_format_pattern TEXT,
  time_format_pattern TEXT,
  date_time_format_pattern TEXT,
  decimal_separator TEXT,
  grouping_separator TEXT,
  grouping_size SMALLINT CHECK (grouping_size IS NULL OR grouping_size BETWEEN 1 AND 9),
  week_start_day SMALLINT CHECK (week_start_day IS NULL OR week_start_day BETWEEN 1 AND 7),
  weekend_days SMALLINT[] NOT NULL DEFAULT '{}',
  measurement_system TEXT
    CHECK (measurement_system IS NULL OR measurement_system IN ('metric','us_customary','uk_imperial','mixed','unknown')),
  text_direction TEXT NOT NULL DEFAULT 'inherit'
    CHECK (text_direction IN ('inherit','ltr','rtl')),
  profile_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (profile_status IN ('draft','reviewed','approved','retired')),
  source_reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(locale_code, profile_version)
);

CREATE TABLE rc2.regional_runtime_settings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  regional_profile_id BIGINT NOT NULL REFERENCES rc2.regional_profiles(id) ON DELETE CASCADE,
  settings_version TEXT NOT NULL,
  timezone_id TEXT,
  default_locale_code TEXT REFERENCES rc2.locale_definitions(locale_code) ON DELETE RESTRICT,
  currency_definition_id BIGINT REFERENCES rc2.currency_definitions(id) ON DELETE RESTRICT,
  legal_age_threshold SMALLINT CHECK (legal_age_threshold IS NULL OR legal_age_threshold BETWEEN 0 AND 120),
  settings_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  settings_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (settings_status IN ('draft','reviewed','approved','retired')),
  valid_from TIMESTAMPTZ,
  valid_to TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(regional_profile_id, settings_version),
  CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from)
);

CREATE TABLE rc2.locale_currency_display_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE CASCADE,
  currency_definition_id BIGINT NOT NULL REFERENCES rc2.currency_definitions(id) ON DELETE RESTRICT,
  display_version TEXT NOT NULL,
  symbol_override TEXT,
  symbol_position TEXT NOT NULL DEFAULT 'locale_default'
    CHECK (symbol_position IN ('locale_default','prefix','suffix')),
  spacing_rule TEXT NOT NULL DEFAULT 'locale_default'
    CHECK (spacing_rule IN ('locale_default','none','space','narrow_no_break_space')),
  decimal_digits SMALLINT CHECK (decimal_digits IS NULL OR decimal_digits BETWEEN 0 AND 6),
  display_pattern TEXT,
  display_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (display_status IN ('draft','reviewed','approved','retired')),
  UNIQUE(locale_code, currency_definition_id, display_version)
);

CREATE TABLE rc2.player_locale_preferences (
  player_id BIGINT PRIMARY KEY REFERENCES rc2.players(id) ON DELETE CASCADE,
  preferred_locale_code TEXT REFERENCES rc2.locale_definitions(locale_code) ON DELETE SET NULL,
  preferred_region_id BIGINT REFERENCES rc2.regional_profiles(id) ON DELETE SET NULL,
  timezone_id TEXT,
  calendar_override TEXT,
  number_format_override JSONB NOT NULL DEFAULT '{}'::jsonb,
  accessibility_locale_settings JSONB NOT NULL DEFAULT '{}'::jsonb,
  preference_source TEXT NOT NULL DEFAULT 'system'
    CHECK (preference_source IN ('system','player_selected','region_default','migration')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.localized_content_release_sets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_key TEXT NOT NULL UNIQUE,
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE RESTRICT,
  release_version TEXT NOT NULL,
  release_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (release_status IN ('draft','validating','approved','published','withdrawn')),
  content_checksum CHAR(64),
  approved_by_reference TEXT,
  approved_at TIMESTAMPTZ,
  published_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(locale_code, game_version_id, release_version),
  CHECK (published_at IS NULL OR (approved_at IS NOT NULL AND published_at >= approved_at))
);

CREATE TABLE rc2.localized_content_release_entries (
  release_set_id BIGINT NOT NULL REFERENCES rc2.localized_content_release_sets(id) ON DELETE CASCADE,
  text_entry_id BIGINT NOT NULL REFERENCES rc2.localization_text_entries(id) ON DELETE RESTRICT,
  entry_checksum CHAR(64),
  PRIMARY KEY(release_set_id, text_entry_id)
);

CREATE TABLE rc2.localization_parameter_contracts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  localization_key_id BIGINT NOT NULL REFERENCES rc2.localization_keys(id) ON DELETE CASCADE,
  parameter_name TEXT NOT NULL,
  parameter_type TEXT NOT NULL
    CHECK (parameter_type IN ('string','integer','decimal','date','time','datetime','currency','duration','percent','entity','other')),
  required BOOLEAN NOT NULL DEFAULT true,
  format_options JSONB NOT NULL DEFAULT '{}'::jsonb,
  contract_version TEXT NOT NULL DEFAULT '1',
  UNIQUE(localization_key_id, parameter_name, contract_version)
);

CREATE TABLE rc2.localization_runtime_test_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  locale_code TEXT NOT NULL REFERENCES rc2.locale_definitions(locale_code) ON DELETE CASCADE,
  localization_key_id BIGINT REFERENCES rc2.localization_keys(id) ON DELETE SET NULL,
  test_key TEXT NOT NULL,
  test_category TEXT NOT NULL
    CHECK (test_category IN ('plural','number','date','time','currency','placeholder','fallback',
      'rtl_layout','truncation','font_coverage','regional_content','other')),
  input_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  expected_output TEXT,
  expected_behavior JSONB NOT NULL DEFAULT '{}'::jsonb,
  test_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (test_status IN ('draft','active','retired')),
  UNIQUE(locale_code, test_key)
);

CREATE TABLE rc2.localization_runtime_test_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_case_id BIGINT NOT NULL REFERENCES rc2.localization_runtime_test_cases(id) ON DELETE CASCADE,
  application_build TEXT,
  locale_profile_version TEXT,
  release_set_id BIGINT REFERENCES rc2.localized_content_release_sets(id) ON DELETE SET NULL,
  run_status TEXT NOT NULL
    CHECK (run_status IN ('passed','failed','warning','skipped')),
  actual_output TEXT,
  diagnostic_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  executed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_locale_release_lookup
  ON rc2.localized_content_release_sets(locale_code, game_version_id, release_status);

CREATE INDEX idx_locale_runtime_tests
  ON rc2.localization_runtime_test_cases(locale_code, test_category, test_status);

-- Regionalization rules:
-- 1. Locale controls language and formatting conventions; region controls jurisdictional defaults.
-- 2. Player preferences override defaults only where product policy permits.
-- 3. Store timestamps as instants (TIMESTAMPTZ); format them for display using the selected
--    IANA timezone. Never store a locale-formatted date as the canonical event timestamp.
-- 4. Locale currency display profiles affect presentation only. They do not convert wallet
--    balances, transaction amounts, offer prices or historical financial records.
-- 5. currency_definition_id points to the game's version-scoped currency; it is not an FX rate.
-- 6. Any real-money or exchange conversion requires a separately sourced, timestamped FX model.
-- 7. Validate plural categories and placeholder contracts using a locale-aware runtime library.
-- 8. Fallback chains remain in Block 15 and must be cycle-free and deterministic.
-- 9. Published release sets are immutable snapshots; corrections create a new release version.
-- 10. RTL rendering, font coverage, text expansion and truncation require client-side tests.
-- 11. Region-specific legal settings require authoritative review; no legal thresholds are seeded.
-- 12. This schema does not contain complete translations or claim historical locale coverage.
