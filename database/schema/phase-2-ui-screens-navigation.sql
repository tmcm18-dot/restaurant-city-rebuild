-- Restaurant City Rebuild
-- Phase 2 / Block 13: versioned UI screens, components and navigation.
-- Reconstruction design only. Reuses rc2 game versions, players, client sessions and assets.
-- No original screen layout or interaction is asserted without version-scoped evidence.

CREATE TABLE rc2.ui_screen_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  screen_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  screen_kind TEXT NOT NULL
    CHECK (screen_kind IN ('boot','loading','login','home','restaurant','catalog',
      'shop','recipe_book','profile','social','settings','modal','tutorial','other')),
  route_key TEXT,
  presentation_mode TEXT NOT NULL DEFAULT 'screen'
    CHECK (presentation_mode IN ('screen','overlay','embedded_panel','system_layer')),
  viewport_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  screen_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  availability_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, screen_key),
  UNIQUE(game_version_id, route_key)
);

CREATE TABLE rc2.ui_component_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  component_key TEXT NOT NULL,
  component_type TEXT NOT NULL
    CHECK (component_type IN ('container','button','icon_button','label','text_input',
      'image','sprite','animation','list','grid','tab_bar','toolbar','panel','tooltip',
      'progress_bar','counter','avatar','custom','other')),
  display_name TEXT,
  default_properties JSONB NOT NULL DEFAULT '{}'::jsonb,
  interaction_contract JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, component_key)
);

CREATE TABLE rc2.ui_screen_components (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  screen_id BIGINT NOT NULL REFERENCES rc2.ui_screen_definitions(id) ON DELETE CASCADE,
  component_definition_id BIGINT NOT NULL REFERENCES rc2.ui_component_definitions(id),
  parent_component_id BIGINT REFERENCES rc2.ui_screen_components(id) ON DELETE CASCADE,
  instance_key TEXT NOT NULL,
  display_order INTEGER NOT NULL DEFAULT 0,
  layout_spec JSONB NOT NULL DEFAULT '{}'::jsonb,
  property_overrides JSONB NOT NULL DEFAULT '{}'::jsonb,
  visibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  enabled_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  state_binding JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(screen_id, instance_key),
  CHECK (parent_component_id IS NULL OR parent_component_id <> id)
);

CREATE INDEX idx_ui_screen_components_order
  ON rc2.ui_screen_components(screen_id, parent_component_id, display_order);

CREATE TABLE rc2.ui_component_assets (
  component_instance_id BIGINT NOT NULL REFERENCES rc2.ui_screen_components(id) ON DELETE CASCADE,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE RESTRICT,
  asset_variant_id BIGINT REFERENCES rc2.asset_variants(id) ON DELETE RESTRICT,
  usage_role TEXT NOT NULL DEFAULT 'visual'
    CHECK (usage_role IN ('visual','icon','background','sound','animation','font','cursor','other')),
  state_key TEXT NOT NULL DEFAULT 'default',
  display_order INTEGER NOT NULL DEFAULT 0,
  asset_binding JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(component_instance_id, asset_id, usage_role, state_key)
);

CREATE TABLE rc2.ui_actions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  action_key TEXT NOT NULL,
  action_type TEXT NOT NULL
    CHECK (action_type IN ('navigate','open_overlay','close_overlay','submit_command',
      'change_tab','select_item','purchase','place_item','move_item','rotate_item',
      'toggle_setting','show_tooltip','play_animation','external_link','custom','other')),
  command_key TEXT,
  action_parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
  confirmation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, action_key)
);

CREATE TABLE rc2.ui_component_action_bindings (
  component_instance_id BIGINT NOT NULL REFERENCES rc2.ui_screen_components(id) ON DELETE CASCADE,
  action_id BIGINT NOT NULL REFERENCES rc2.ui_actions(id) ON DELETE RESTRICT,
  event_key TEXT NOT NULL DEFAULT 'activate',
  action_order SMALLINT NOT NULL DEFAULT 0,
  guard_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(component_instance_id, event_key, action_order)
);

CREATE TABLE rc2.ui_navigation_transitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  from_screen_id BIGINT REFERENCES rc2.ui_screen_definitions(id) ON DELETE CASCADE,
  to_screen_id BIGINT REFERENCES rc2.ui_screen_definitions(id) ON DELETE CASCADE,
  trigger_key TEXT NOT NULL,
  action_id BIGINT REFERENCES rc2.ui_actions(id) ON DELETE SET NULL,
  transition_kind TEXT NOT NULL DEFAULT 'navigate'
    CHECK (transition_kind IN ('navigate','overlay_open','overlay_close','back','replace','reload','external')),
  guard_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  transition_parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
  display_order INTEGER NOT NULL DEFAULT 0,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  CHECK (from_screen_id IS NULL OR to_screen_id IS NULL OR from_screen_id <> to_screen_id)
);

CREATE INDEX idx_ui_transitions_from
  ON rc2.ui_navigation_transitions(game_version_id, from_screen_id, display_order);

CREATE TABLE rc2.ui_localized_strings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  locale_code TEXT NOT NULL,
  string_key TEXT NOT NULL,
  string_value TEXT NOT NULL,
  context_note TEXT,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, locale_code, string_key)
);

CREATE TABLE rc2.ui_overlay_flows (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  flow_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  entry_screen_id BIGINT NOT NULL REFERENCES rc2.ui_screen_definitions(id),
  exit_policy TEXT NOT NULL DEFAULT 'explicit'
    CHECK (exit_policy IN ('explicit','backdrop','escape','server_result','automatic','unknown')),
  modal_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  flow_steps JSONB NOT NULL DEFAULT '[]'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, flow_key)
);

CREATE TABLE rc2.ui_navigation_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  platform TEXT NOT NULL,
  viewport_width INTEGER CHECK (viewport_width IS NULL OR viewport_width > 0),
  viewport_height INTEGER CHECK (viewport_height IS NULL OR viewport_height > 0),
  coordinate_system TEXT NOT NULL DEFAULT 'unknown'
    CHECK (coordinate_system IN ('stage_pixels','normalized','responsive_constraints','unknown')),
  input_modes TEXT[] NOT NULL DEFAULT '{}',
  navigation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  accessibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, profile_key, platform)
);

-- Integrity checks requiring application validation:
-- 1. Every screen/component/action/transition in a navigation graph must belong to the same game version.
-- 2. A component parent must belong to the same screen; parent cycles must be rejected.
-- 3. ui_component_assets.asset_variant_id must belong to the same asset_id.
-- 4. A transition's from/to screens and action must match its game_version_id.
-- 5. Overlay flow entry screens must belong to the same game version as the flow.
-- 6. State bindings and command_key values are declarative references; resolve them against domain/API registries.
-- 7. UI actions only express intent. Authoritative mutations, prices, rewards and permissions remain server-side.
-- 8. Layouts, labels, screen order and transitions remain provisional until supported by screenshots or client code.
-- 9. This design has not been executed; validate SQL, migration order and constraints in PostgreSQL.
