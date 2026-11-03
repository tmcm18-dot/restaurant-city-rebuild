# Phase 2 — Block 11: client-server communication and synchronization

**Status:** design documented and published; not executed or validated in PostgreSQL.  
**Scope:** API contracts, authenticated client sessions, commands, server events, synchronization cursors, conflict handling and request audit.

## 1. Purpose

Define a transport-neutral contract between the game client and authoritative server. The client requests actions and renders the resulting state; the server authenticates, validates, applies domain rules and publishes authoritative outcomes.

This is a reconstruction architecture. It does not claim that the original Playfish service used these table names, endpoint paths, JSON shapes or transport protocols.

## 2. Reused domain structures

No duplicate player, restaurant, session or simulation state is introduced. The communication layer references:

- `players` and `player_auth_identities` for account identity.
- `restaurants` and `restaurant_sessions` for ownership and runtime context.
- `simulation_tasks` and lifecycle events for deferred work and session transitions.
- Existing orders, service jobs, inventory, wallet, progression and social records for domain effects.
- Existing append-only domain ledgers as the source of truth for stock, currency and progression.

## 3. New tables

| Table | Responsibility |
|---|---|
| `api_contract_versions` | Versioned client/server contract and compatibility capabilities. |
| `client_build_registrations` | Known client builds and whether they are allowed, restricted or blocked. |
| `player_client_sessions` | Authenticated device/client sessions; only a token hash is stored. |
| `api_command_definitions` | Versioned command names, required scopes and payload validation rules. |
| `api_command_receipts` | Idempotent record of each client command and its outcome. |
| `server_event_streams` | Ordered event streams scoped to player, restaurant, session or system. |
| `server_events` | Server-authored events with per-stream sequence numbers. |
| `client_sync_cursors` | Last durably applied and acknowledged event sequence per client stream. |
| `client_sync_batches` | Issued event ranges and their acknowledgement state. |
| `api_conflict_records` | Stale writes, duplicate actions, invalid transitions and explicit resolution. |
| `api_request_audit` | Operational request/response metadata without raw credentials. |

## 4. Command-response flow

1. Client establishes an authenticated session and identifies its client build/contract version.
2. Client sends a command with request ID, idempotency key, contract version and payload.
3. Server authenticates the session, checks expiry/revocation/scopes and validates build compatibility.
4. Server validates ownership, payload schema, current state and allowed state transitions.
5. Server checks the idempotency key and payload hash. A retry with the same payload returns the original outcome; a different payload using the same key is rejected as a conflict.
6. Server applies the domain mutation and writes its ledger records.
7. Server records the command receipt and publishes resulting events atomically through a transactional outbox or equivalent.
8. Client receives the command result and later applies ordered server events to its local projection.

## 5. Synchronization model

- Each event stream has a monotonically increasing sequence.
- A client asks for events after its last durably applied sequence.
- The server may deliver an event more than once; clients deduplicate by stream and sequence/event identity.
- The client acknowledges only after it has durably applied the batch.
- A sequence gap triggers resynchronization rather than silently advancing the cursor.
- When an event range is no longer available or a client is too far behind, the server may send a fresh authoritative snapshot and then resume event delivery.
- The client is a cache/projection, not the source of truth.

The schema supports polling, long-polling or a persistent transport. It intentionally does not mandate WebSocket, HTTP polling or a particular RPC protocol.

## 6. Conflict and security rules

- A client can mutate only resources it owns or is explicitly authorized to access.
- The server calculates prices, balances, rewards, XP, inventory consumption, satisfaction and rankings.
- Stale revisions and concurrent updates are reported and resolved explicitly.
- Session revocation, expiry and build restrictions are checked server-side.
- Raw access tokens are never stored; only token hashes are retained.
- Logs must redact tokens, authentication headers, personal data and payment secrets.
- Rate limits, payload limits, replay protection, TLS and secret rotation belong in the API gateway/service implementation.
- Command effects, ledger writes and event publication must be atomic or recoverable through an outbox.

## 7. Historical evidence and unknowns

The inspected 0.9.143a client source contains RPC response/profile parsing and Facebook Connect integration. The Playfish architecture interview describes a general pattern in which clients submit actions and the server validates them. These sources support a server-authoritative client/server boundary at a broad level.

They do **not** establish the original endpoint catalogue, exact request/response payloads, token format, event-stream protocol, sequence numbers, retry policy or synchronization implementation for every Restaurant City version.

Therefore this block defines a robust reconstruction contract, not a recovered copy of the original wire protocol. Exact historical routes and payloads should be added only when supported by captured traffic, source code or reliable documentation.

## 8. Validation required

1. Apply Phase 2 migrations in dependency order to a clean PostgreSQL database.
2. Add transactional outbox delivery and sequence allocation implementation.
3. Test duplicate commands, same-key/different-payload conflicts and concurrent retries.
4. Test token expiry, revocation, scope checks and unauthorized restaurant access.
5. Test ordered event delivery, duplicate delivery, gaps, acknowledgement and snapshot resync.
6. Verify client contract compatibility and blocked/retired build behavior.
7. Verify logs never retain raw tokens or sensitive request payloads.
8. Test that domain mutations, financial/inventory/progression ledgers and emitted events cannot partially commit.

**Completion criterion for this block:** SQL and architecture documentation are published and retrieved from GitHub. This is a documentation milestone only; Phase 2 remains in progress until PostgreSQL validation and integration tests are complete.
