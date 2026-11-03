# Phase 2 — Block 13: interface, screens and navigation

**Status:** architecture and SQL design published; pending PostgreSQL execution and integration.  
**Dependencies:** Blocks 1, 2, 3, 7, 11 and 12.  
**Historical scope:** all 2009–2012 versions, with explicit build-level evidence where available.

## 1. Objective

Model the user interface as a versioned layer between the player and the game systems. This block describes screens, reusable components, their assets, user actions, navigation transitions, overlays, localized text and platform-specific navigation rules.

It does not prescribe an unverified pixel-perfect recreation. Screen names, positions, labels, routes and interaction sequences must be populated from screenshots, recordings, preserved client code or other traceable evidence.

## 2. Reuse of existing systems

The design reuses:
- `game_versions` and `evidence_records` for versioning and provenance.
- `players`, `player_client_sessions` and API command definitions for identity and server interactions.
- `assets`, `asset_variants` and asset delivery groups for visual/audio resources.
- `item_visual_profiles` for in-world item rendering; this block does not duplicate object visuals.
- Existing restaurant, inventory, economy, recipe and social models as data sources for UI state.

The interface must not become a second source of truth for balances, stock, unlocks, purchases or simulation outcomes.

## 3. New tables

| Table | Responsibility |
|---|---|
| `ui_screen_definitions` | Versioned screen identity, type, route, viewport and availability rules. |
| `ui_component_definitions` | Reusable component types and default interaction/property contracts. |
| `ui_screen_components` | Component instances, parent hierarchy, order, layout, visibility and state bindings. |
| `ui_component_assets` | Assets/variants attached to a component for visual, sound, font or animation roles. |
| `ui_actions` | Declarative user intents such as navigation, purchase, placement or tab changes. |
| `ui_component_action_bindings` | Connects component events to actions and guard rules. |
| `ui_navigation_transitions` | Directed screen/overlay transitions and their triggers. |
| `ui_localized_strings` | Versioned UI text by locale and stable string key. |
| `ui_overlay_flows` | Multi-step modal/dialog flows and their exit policies. |
| `ui_navigation_profiles` | Platform, viewport, input and accessibility behavior. |

## 4. Screen inventory to investigate

The following is a research checklist, not a claim that every version used these exact screen names or routes:

- Boot, preload and loading.
- Login/account connection.
- Main restaurant view.
- Build/place/move furniture mode.
- Shop/catalog and item details.
- Recipe book, recipe learning and upgrade.
- Inventory and ingredients.
- Player profile and progression.
- Friends, visits, gifts and social panels.
- Events, promotions and reward dialogs.
- Settings, help and tutorial.
- Confirmation, error, loading and result overlays.

Each discovered screen should receive a stable internal `screen_key`, a game version, a source/evidence reference and a confidence status.

## 5. Component hierarchy and layout

A screen is composed of reusable component definitions and screen-specific instances. Instances store parent/child hierarchy, display order, layout constraints, property overrides and visibility/enabled rules.

Layout data is JSON so the schema can represent legacy fixed-stage coordinates and later responsive layouts without assuming they are interchangeable. The inspected 0.9.143a client documents a 760×600 stage; this value is evidence for that build only, not a universal viewport rule for 2009–2012.

The component tree must reject parent cycles and cross-screen parent references. Rendering order in the UI is distinct from the in-world `drawPriority` system used by restaurant objects.

## 6. Actions and server boundary

UI actions represent user intent:
- navigate or open/close an overlay;
- select a tab or catalog item;
- request a purchase;
- request placement, movement or rotation;
- submit a recipe or settings command;
- display a tooltip, animation or external link.

For any action that changes persistent game state, the client submits a command through the existing client-server contract. The server validates authorization, build compatibility, current state, price, inventory and idempotency. The UI may display pending/success/failure states, but it cannot grant currency, unlocks, stock or rewards locally.

## 7. Navigation and overlays

Transitions are stored as directed edges with a trigger, optional action, guard rules, transition type and evidence status. Overlay flows model dialogs that contain multiple steps, such as a confirmation followed by a server result.

Back, close, backdrop-click and automatic-dismiss behavior must be recorded separately; do not assume every dialog closes the same way. Invalid or unavailable destinations should be handled by explicit guards rather than silently navigating to a different screen.

## 8. Localization

Strings are keyed independently from component layout. This supports locale variants and wording changes across builds without copying entire screen definitions. Text recovered from screenshots or community guides remains provisional until corroborated by a client resource or another strong source.

## 9. Evidence and version comparison

For every screen or transition, capture:
- source URL or archive identifier;
- game/build version;
- screenshot/video timestamp or code path;
- viewport dimensions and platform;
- observed label, component, action and resulting state;
- confidence and contradictory observations.

A screenshot proves visible appearance at one moment; it does not by itself prove hidden behavior, server validation or the complete navigation path.

## 10. Acceptance and validation

1. Apply the Phase 2 migrations in dependency order on a clean PostgreSQL database.
2. Verify all referenced tables and columns exist before applying this block.
3. Reject cross-version screen/action/transition references.
4. Reject component parent cycles and parent references to another screen.
5. Verify asset variant ownership matches the attached asset.
6. Validate overlay entry screen version and transition endpoints.
7. Test keyboard, pointer and other supported input modes separately by platform.
8. Test localization fallback and missing-string reporting.
9. Verify every state-changing action uses the existing server command path.
10. Compare at least one captured screen flow against the preserved client before marking it confirmed.

## 11. Historical limits

The inspected client code supports a version-specific Flash stage and existing UI/game code, but the current repository does not yet contain a complete, evidence-backed screen catalog for all versions. This block therefore publishes the schema and investigation checklist, not a finished reconstruction of every screen.

**Completion criterion for this block:** SQL and architecture documentation are committed and retrievable. PostgreSQL validation, screen-by-screen evidence collection and implementation remain pending. Phase 2 is not complete.
