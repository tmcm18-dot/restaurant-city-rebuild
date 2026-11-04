# Reconstruction API — development server

PostgreSQL-backed HTTP API for the independent reconstruction prototype.

## Prerequisites

- Node.js 20+
- PostgreSQL 16 with the Phase 2 schema and Phase 4 runtime migration applied.
- Environment variables: DATABASE_URL and RC_API_TOKEN.

From the repository root:

    cd reconstruction/server
    npm install
    RC_API_TOKEN=local-dev-secret DATABASE_URL=postgresql://... npm start

The server listens on PORT (default 3000).

## Endpoints

- GET /health — health check.
- GET /metrics — protected Prometheus exposition for HTTP request counts, duration histograms, in-flight requests and process uptime. Requires `Authorization: Bearer RC_API_TOKEN`; route labels are normalized and never include session/player IDs. Metrics are in-memory and reset on process restart.
- POST /v1/sessions — create player, restaurant and durable reconstruction session. Body: playerKey, optional displayName and restaurantName.
- GET /v1/sessions/:id — read session state. Requires x-player-key.
- POST /v1/sessions/:id/commands — apply a validated command. Requires x-player-key. Body: commandId, type and payload.

Supported command types: OPEN_RESTAURANT, CLOSE_RESTAURANT, PLACE_FURNITURE, ADD_INGREDIENT_STOCK, ADMIT_CUSTOMER, SEAT_CUSTOMER, CREATE_ORDER, START_PREPARATION, ADVANCE_SIMULATION, SERVE_ORDER, SETTLE_CUSTOMER.

All mutating commands use a database transaction, session row lock, payload hash and command receipt. Accepted commands append one domain event and update the durable state snapshot. Repeated command IDs with identical payloads return the stored result; reusing an ID with a different payload returns HTTP 409.

## Security boundary

This is a development integration, not a production identity system. RC_API_TOKEN is a shared service token and x-player-key is an ownership selector, not a cryptographically authenticated user identity. Do not expose this server publicly. Production deployment requires a real identity provider, signed user sessions, rate limiting, origin policy, secrets management, abuse controls and operational monitoring.
