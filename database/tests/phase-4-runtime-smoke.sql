BEGIN;

DO $$
DECLARE
  player_id BIGINT;
  restaurant_id BIGINT;
  v_session_id BIGINT;
  receipt_count BIGINT;
  event_count BIGINT;
BEGIN
  INSERT INTO rc2.players(public_key, display_name)
  VALUES ('phase4-smoke-player', 'Phase 4 Smoke Player')
  RETURNING id INTO player_id;

  INSERT INTO rc2.restaurants(public_key, owner_player_id, display_name)
  VALUES ('phase4-smoke-restaurant', player_id, 'Phase 4 Smoke Restaurant')
  RETURNING id INTO restaurant_id;

  INSERT INTO rc2.reconstruction_sessions(player_id, restaurant_id, state_payload)
  VALUES (player_id, restaurant_id, '{"status":"closed"}'::jsonb)
  RETURNING id INTO v_session_id;

  INSERT INTO rc2.runtime_command_receipts(
    session_id, command_id, command_type, actor_player_id,
    payload_sha256, command_status, result_payload, completed_at
  ) VALUES (
    v_session_id, 'smoke-open-command', 'OPEN_RESTAURANT', player_id,
    repeat('a',64), 'accepted', '{"status":"open"}'::jsonb, now()
  );

  -- A retry with the same session/command key must not create a second receipt.
  INSERT INTO rc2.runtime_command_receipts(
    session_id, command_id, command_type, actor_player_id,
    payload_sha256, command_status
  ) VALUES (
    v_session_id, 'smoke-open-command', 'OPEN_RESTAURANT', player_id,
    repeat('a',64), 'accepted'
  ) ON CONFLICT(session_id, command_id) DO NOTHING;

  INSERT INTO rc2.runtime_domain_events(
    session_id, event_sequence, command_id, event_type, event_payload
  ) VALUES (
    v_session_id, 1, 'smoke-open-command', 'restaurant.opened', '{"status":"open"}'::jsonb
  );

  SELECT count(*) INTO receipt_count
  FROM rc2.runtime_command_receipts
  WHERE session_id = v_session_id AND command_id = 'smoke-open-command';

  SELECT count(*) INTO event_count
  FROM rc2.runtime_domain_events
  WHERE session_id = v_session_id AND event_sequence = 1;

  IF receipt_count <> 1 THEN
    RAISE EXCEPTION 'command idempotency smoke test failed: receipts=%', receipt_count;
  END IF;
  IF event_count <> 1 THEN
    RAISE EXCEPTION 'domain event append smoke test failed: events=%', event_count;
  END IF;
END $$;

ROLLBACK;
