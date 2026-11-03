# Reconstruction core — vertical slice 0.1

Standalone deterministic domain engine for the independent Restaurant City reconstruction.

## Scope
- Restaurant open/close lifecycle.
- Grid-based furniture placement, rotation and collision checks.
- Ingredient stock adjustments.
- Customer arrival, seating and capacity checks.
- Recipe orders, ingredient consumption and preparation ticks.
- Serving, payment settlement and an append-only in-memory ledger.
- Command idempotency for retries.

## Run
Requires Node.js 20 or newer.

    npm test
    npm run check

No runtime dependencies are required.

## Boundaries
- New reconstruction code; not recovered Playfish code.
- Configuration defaults are development fixtures, not historical values.
- Recipe prices, ingredient quantities and preparation ticks must be supplied by versioned content/configuration.
- This core is currently in-memory. PostgreSQL persistence, authentication, network API, rendering, pathfinding, staff AI, customer patience, popularity, offline progression and multiplayer/social features are not implemented.
- The server must remain authoritative; a client submits commands and renders accepted state, but does not award currency or consume inventory locally.
