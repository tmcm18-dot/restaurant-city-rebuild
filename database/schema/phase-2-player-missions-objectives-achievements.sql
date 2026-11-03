-- Restaurant City Rebuild
-- Phase 2 / Block 28: player missions, objectives, challenges and achievement links.
-- Modern reconstruction schema; historical mission catalog/rules must be evidence-backed.
-- Reuses event objectives, social achievements, progression, unlocks and reward ledgers.

CREATE TABLE rc2.mission_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mission_key TEXT NOT NULL UNIQUE,
  mission_family TEXT NOT NULL
    CHECK (mission_family IN ('tutorial','permanent','daily','weekly','seasonal','chain','challenge','other')),
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.mission_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mission_definition_id BIGINT NOT NULL REFERENCES rc2.mission_definitions(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  version_number INTEGER NOT NULL CHECK (version_number >= 1),
  display_name TEXT NOT NULL,
  description TEXT,
  availability_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  eligibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  repeat_policy TEXT NOT NULL DEFAULT 'once'
    CHECK (repeat_policy IN ('once','per_period','repeatable','unlimited')),
  period_key TEXT,
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  publication_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (publication_status IN ('draft','review','published','retired')),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(mission_definition_id, game_version_id, version_number),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (repeat_policy <> 'per_period' OR period_key IS NOT NULL)
);

CREATE INDEX idx_mission_versions_game_status
  ON rc2.mission_versions(game_version_id, publication_status);

CREATE TABLE rc2.mission_objectives (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mission_version_id BIGINT NOT NULL REFERENCES rc2.mission_versions(id) ON DELETE CASCADE,
  objective_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  objective_type TEXT NOT NULL
    CHECK (objective_type IN ('collect','cook','serve','visit','purchase','upgrade','social',
      'score','level_reach','unlock','login','other')),
  target_value NUMERIC(18,3) CHECK (target_value IS NULL OR target_value > 0),
  objective_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  sequence_order INTEGER NOT NULL DEFAULT 0,
  is_required BOOLEAN NOT NULL DEFAULT true,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(mission_version_id, objective_key)
);

CREATE INDEX idx_mission_objectives_version_order
  ON rc2.mission_objectives(mission_version_id, sequence_order);

CREATE TABLE rc2.mission_objective_dependencies (
  objective_id BIGINT NOT NULL REFERENCES rc2.mission_objectives(id) ON DELETE CASCADE,
  depends_on_objective_id BIGINT NOT NULL REFERENCES rc2.mission_objectives(id) ON DELETE RESTRICT,
  dependency_type TEXT NOT NULL DEFAULT 'completed'
    CHECK (dependency_type IN ('completed','claimed','unlocked')),
  PRIMARY KEY(objective_id, depends_on_objective_id),
  CHECK (objective_id <> depends_on_objective_id)
);

CREATE TABLE rc2.mission_achievement_links (
  mission_version_id BIGINT NOT NULL REFERENCES rc2.mission_versions(id) ON DELETE CASCADE,
  achievement_definition_id BIGINT NOT NULL REFERENCES rc2.achievement_definitions(id) ON DELETE RESTRICT,
  link_type TEXT NOT NULL DEFAULT 'unlocks'
    CHECK (link_type IN ('unlocks','contributes_to','requires')),
  PRIMARY KEY(mission_version_id, achievement_definition_id, link_type)
);

CREATE TABLE rc2.player_mission_assignments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  mission_version_id BIGINT NOT NULL REFERENCES rc2.mission_versions(id) ON DELETE RESTRICT,
  instance_key TEXT NOT NULL,
  assignment_status TEXT NOT NULL DEFAULT 'active'
    CHECK (assignment_status IN ('active','completed','claimed','abandoned','expired','rejected')),
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  available_until TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  claimed_at TIMESTAMPTZ,
  assignment_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(player_id, mission_version_id, instance_key),
  CHECK (available_until IS NULL OR available_until > assigned_at),
  CHECK (completed_at IS NULL OR completed_at >= assigned_at),
  CHECK (claimed_at IS NULL OR (completed_at IS NOT NULL AND claimed_at >= completed_at))
);

CREATE INDEX idx_player_mission_assignments_status
  ON rc2.player_mission_assignments(player_id, assignment_status, assigned_at DESC);

CREATE TABLE rc2.player_mission_objective_progress (
  assignment_id BIGINT NOT NULL REFERENCES rc2.player_mission_assignments(id) ON DELETE CASCADE,
  objective_id BIGINT NOT NULL REFERENCES rc2.mission_objectives(id) ON DELETE RESTRICT,
  progress_value NUMERIC(18,3) NOT NULL DEFAULT 0 CHECK (progress_value >= 0),
  objective_status TEXT NOT NULL DEFAULT 'locked'
    CHECK (objective_status IN ('locked','in_progress','completed','skipped')),
  started_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  progress_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(assignment_id, objective_id),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE INDEX idx_mission_objective_progress_status
  ON rc2.player_mission_objective_progress(objective_id, objective_status);

CREATE TABLE rc2.mission_progress_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  assignment_id BIGINT NOT NULL REFERENCES rc2.player_mission_assignments(id) ON DELETE CASCADE,
  objective_id BIGINT NOT NULL REFERENCES rc2.mission_objectives(id) ON DELETE RESTRICT,
  source_event_key TEXT NOT NULL,
  source_event_type TEXT NOT NULL,
  progress_delta NUMERIC(18,3) NOT NULL CHECK (progress_delta > 0),
  accepted BOOLEAN NOT NULL DEFAULT false,
  rejection_reason TEXT,
  occurred_at TIMESTAMPTZ NOT NULL,
  processed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  event_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (processed_at IS NULL OR processed_at >= occurred_at),
  CHECK (accepted OR rejection_reason IS NOT NULL)
);

CREATE INDEX idx_mission_progress_events_assignment_time
  ON rc2.mission_progress_events(assignment_id, occurred_at DESC);

CREATE TABLE rc2.mission_reward_claims (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  assignment_id BIGINT NOT NULL REFERENCES rc2.player_mission_assignments(id) ON DELETE RESTRICT,
  reward_definition_id BIGINT NOT NULL REFERENCES rc2.reward_definitions(id) ON DELETE RESTRICT,
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id) ON DELETE RESTRICT,
  claim_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (claim_status IN ('pending','claimed','rejected','reversed')),
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  claimed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  claim_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(assignment_id, reward_definition_id),
  CHECK (claimed_at IS NULL OR claimed_at >= requested_at)
);

CREATE INDEX idx_mission_reward_claims_status
  ON rc2.mission_reward_claims(claim_status, requested_at DESC);

-- Integrity and implementation requirements:
-- 1. Event-specific goals remain in event_objectives/player_event_objective_progress.
--    This model is for player missions/challenges outside an event participation.
-- 2. Reuse achievement_definitions/player_achievements from block 5; never create a
--    second achievement catalog or player-achievement state.
-- 3. Reuse progression_events, player_progress, player_unlocks, reward_definitions
--    and reward_grants; do not duplicate XP, unlock or reward ledgers here.
-- 4. Assignment eligibility, version compatibility, period boundaries and dependency
--    acyclicity must be validated by a transactional service.
-- 5. Progress must be derived from authoritative server events and deduplicated by
--    idempotency_key; client-reported totals are not proof of completion.
-- 6. Verify that every objective belongs to the same mission_version as its assignment.
-- 7. Reward claim, reward_grant creation and assignment status transition must be atomic.
-- 8. Published mission_versions are immutable; corrections create a new version.
-- 9. Do not seed mission names, quantities, schedules or rewards without historical evidence.
-- 10. This is a design artifact; validate migration order, constraints and queries in PostgreSQL.
