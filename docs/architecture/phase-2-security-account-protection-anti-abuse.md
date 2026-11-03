# Phase 2 — Block 17: security, account protection and anti-abuse

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 2, 4, 5, 6, 9 and 11.  
**Scope:** identity/session controls, authorization, account recovery, abuse detection, auditability and economy integrity.

## 1. Objective

Protect player accounts and make the server authoritative for all persistent game state. A client may request an action, but cannot decide its own wallet balance, inventory, rewards, unlocks, purchase result or ownership.

This block extends the existing identity, session and command-receipt design. It does not replace those tables or claim to reproduce undocumented historical security internals.

## 2. Existing protections reused

- `player_auth_identities`: external identity links with unique provider subject.
- `player_client_sessions`: session token hashes, scopes, expiry and revocation state.
- `api_command_definitions`: command schemas, required scope and idempotency policy.
- `api_command_receipts`: request hash, idempotency key and execution outcome.
- `api_request_audit`: request outcome, latency and hashed source IP.
- `wallet_transactions`: idempotent currency ledger.
- `inventory_movements`: idempotent stock movement ledger.
- `shop_purchases` and `reward_grants`: purchase and reward idempotency.
- `player_relationships`: friend/block relationship state.

The new design adds policy and investigation layers around these existing domain records.

## 3. New tables

| Table | Responsibility |
|---|---|
| `security_roles` | Named roles and their scope. |
| `security_permissions` | Fine-grained permissions by domain and risk. |
| `security_role_permissions` | Permission grants attached to roles. |
| `player_role_assignments` | Scoped, expiring and revocable role assignments. |
| `command_security_policies` | Ownership, session, permission and rate-limit policy per API command. |
| `player_security_factors` | Metadata about external or additional authentication factors; no secrets. |
| `account_recovery_challenges` | Hashed, expiring, single-use recovery/verification challenges. |
| `security_audit_events` | Authentication, authorization and account security event history. |
| `security_risk_signals` | Suspicious activity indicators with confidence and review state. |
| `security_enforcement_actions` | Audited session revocation, restrictions, suspensions and reversals. |
| `economy_integrity_cases` | Investigations tied to wallet, purchase, reward and inventory ledger records. |

## 4. Authentication and session lifecycle

1. Authenticate through a supported identity provider or account mechanism.
2. Issue a high-entropy session token to the client once; persist only its cryptographic hash.
3. On every protected request, validate token, expiry, revocation, account status, client build and granted scope.
4. Revoke sessions server-side when compromised, expired or explicitly signed out.
5. Require recent authentication for sensitive account or identity changes where appropriate.
6. Keep recovery challenges hashed, single-use, expiring and rate limited.

The database stores references and lifecycle metadata. Passwords, raw tokens, recovery secrets and MFA seeds must live only in a suitable secrets/authentication system, never in these records.

## 5. Authorization and ownership

Authorization is deny-by-default. A command must pass:
- authenticated player and active session;
- command scope and permission policy;
- role assignment and scope, if elevated access is needed;
- ownership or explicit access to the target restaurant/resource;
- version-specific payload and legal state-transition checks.

Client-supplied player IDs, prices, balances, reward quantities or ownership claims are untrusted. The server derives them from authenticated identity and authoritative database state.

## 6. Anti-cheat and economy integrity

The server must calculate and commit:
- wallet debits/credits;
- purchases and refunds;
- ingredient and item movements;
- reward grants and unlocks;
- recipe upgrades and progression;
- social/event rewards.

Use transactions and row-level locking for concurrent balance/stock mutations. Idempotency keys prevent duplicate execution but do not replace authorization or payload validation. A reused key with a different payload hash is a conflict.

Risk signals can identify repeated requests, impossible state transitions, unusual rates, duplicate grants, balance mismatches or ownership violations. A signal is an investigative lead, not automatic proof of cheating.

## 7. Moderation and account enforcement

Enforcement actions have an explicit reason, status, issuer, effective time and optional expiry/reversal. Session revocation and command restrictions should be reversible where possible. Serious account sanctions require a review path and an auditable record.

Do not expose internal risk scores or security rules to ordinary clients. Avoid irreversible automated bans based solely on heuristic signals.

## 8. Privacy and audit retention

- Never log passwords, bearer tokens, recovery tokens or MFA secrets.
- Store IP-derived data only as a hash where needed for abuse investigation; treat it as sensitive and define retention limits.
- Restrict access to security and moderation records.
- Record actor, reason and time for privileged changes.
- Define retention, deletion and export policies before production deployment.

## 9. Historical evidence limits

The inspected 0.9.143a client and the general Playfish architecture material support a server-mediated game model and client/server communication. They do not establish the exact historical token format, password storage, MFA, anti-cheat rules, moderation workflow or account recovery implementation for every Restaurant City release.

The controls in this block are proposed modern reconstruction safeguards. They must not be described as recovered Playfish internals without build-specific evidence.

## 10. Acceptance and validation

1. Apply migrations after the identity, client-server, economy and inventory tables on a clean PostgreSQL database.
2. Verify foreign keys and role/permission scope consistency.
3. Test expired, revoked and compromised sessions.
4. Test unauthorized player/restaurant access and command scope denial.
5. Replay identical idempotent requests and reject same-key/different-payload requests.
6. Run concurrent purchase and inventory-consumption tests to detect double spending or negative stock.
7. Test recovery challenge expiry, single use, replay and rate limiting.
8. Verify audit logs never contain raw secrets.
9. Test false-positive review, enforcement expiry and reversal.
10. Confirm all balances and inventory quantities are derived from server-side transactions and ledger history.

**Completion criterion for this block:** schema and documentation are published and retrievable. Authentication integration, authorization middleware, abuse detection, account recovery, PostgreSQL validation and security testing remain pending. Phase 2 remains in progress.
