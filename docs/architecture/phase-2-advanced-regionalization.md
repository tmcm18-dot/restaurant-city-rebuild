# Phase 2 — Block 24: advanced regionalization and locale runtime

**Status:** schema and documentation published; PostgreSQL execution and runtime tests pending.  
**Dependencies:** Block 15 localization, Block 4 economy, Block 13 UI, Block 16 compatibility/accessibility, Block 22 configuration and Block 23 migrations.

## 1. Purpose and boundary

Block 15 already provides the language/translation foundation: locale registry, fallback graph, localization keys and entries, plural forms, bindings for recipes/ingredients/items/UI, and review history.

This block extends that foundation. It does **not** recreate those tables or seed unverified translations. It adds regional defaults, formatting profiles, player preferences, immutable locale release sets, typed placeholders and runtime test cases.

## 2. New tables

| Table | Responsibility |
|---|---|
| `regional_profiles` | Region identity and default locale. |
| `locale_runtime_profiles` | Versioned calendar, date/time/number, week and measurement conventions. |
| `regional_runtime_settings` | Regional timezone, default locale, game currency reference and reviewed settings. |
| `locale_currency_display_profiles` | Presentation rules for displaying a game currency in a locale. |
| `player_locale_preferences` | Player-selected language, region, timezone and display overrides. |
| `localized_content_release_sets` | Immutable, versioned release of approved text for a locale and game version. |
| `localized_content_release_entries` | Exact text entries included in a release snapshot. |
| `localization_parameter_contracts` | Typed placeholders required by localized strings. |
| `localization_runtime_test_cases` | Locale-specific tests for formatting, fallback, RTL and content. |
| `localization_runtime_test_runs` | Results tied to build, locale profile and content release. |

## 3. Locale, region and player preference

These are separate concepts:

- **Locale:** language, script, plural rules and formatting conventions.
- **Region:** jurisdictional defaults such as timezone, default locale and approved regional settings.
- **Player preference:** explicit language/region/timezone choice, subject to product policy.

A player may choose a language different from the region's default. The runtime should resolve preferences deterministically and fall back through the existing Block 15 locale fallback graph.

## 4. Dates, timezones and calendars

- Persist event instants as timezone-aware timestamps.
- Use IANA timezone identifiers for display conversion.
- Keep the canonical event timestamp independent of the user's locale.
- Apply calendar and date/time patterns only when formatting for presentation.
- Do not rewrite historical event timestamps when a player changes timezone.

The schema records timezone identifiers and formatting profile versions; it does not embed a timezone database or replace a locale-aware runtime library.

## 5. Number and currency presentation

Locale-specific display can vary in decimal separator, grouping, symbol position, spacing and decimal digits.

**Critical accounting boundary:** these settings change display only. They do not convert or mutate:
- Wallet balances.
- Wallet transaction amounts.
- Historical shop purchase snapshots.
- Game currency definitions or offer prices.
- Financial event records.

The currency display profile references the existing version-scoped `currency_definitions`. It is not an exchange-rate table. If currency conversion is ever required, it needs a separate, timestamped and sourced FX model.

## 6. Translation release management

Approved text can be grouped into a release set for a particular locale and game version. The set stores a checksum and references the exact entries included.

Once published, a release set is treated as immutable. A correction produces a new version, allowing builds and test runs to identify precisely which translation set they used.

The existing Block 15 review workflow remains responsible for translation approval and evidence.

## 7. Placeholder contracts

Every formatted string must declare its parameters and types. Examples of types include string, integer, decimal, date, time, currency, duration and percent.

Runtime validation must detect:
- Missing required placeholders.
- Unexpected placeholders.
- Type mismatches.
- Incompatible placeholder names across source and translation.
- Unsafe rich-text interpolation.

Do not concatenate translated sentence fragments to construct complete sentences; use full localized messages with typed parameters.

## 8. Regional and accessibility testing

Test cases cover:
- Plural selection and zero/one/few/many/other behavior.
- Number, date, time and currency formatting.
- Fallback resolution.
- RTL layout and text direction.
- Text expansion, clipping and truncation.
- Font glyph coverage.
- Regional content configuration.

A successful translation review does not prove that the UI renders correctly. Runtime tests must be tied to a specific application build and locale profile.

## 9. Historical evidence boundary

The current research does not establish a complete official list of Restaurant City languages, regional settings, timezone behavior or historical currency-display rules across all builds. No language coverage, translation, jurisdictional rule or historical locale default is asserted by this block.

## 10. Validation required

1. Apply the DDL after Blocks 4, 13 and 15 dependencies exist.
2. Verify locale/region foreign keys and uniqueness rules.
3. Test preference resolution and fallback cycles.
4. Test locale formatting using a standards-based runtime library.
5. Verify that timezone changes affect display only, not stored instants.
6. Prove that currency formatting never mutates game wallet or ledger values.
7. Publish a test locale release and verify checksum/immutability behavior.
8. Test typed placeholders, plural forms, RTL layout, font coverage and text expansion.
9. Run the test suite against at least two application builds before marking compatibility verified.

**Completion criterion:** SQL and documentation are published and fetched from GitHub. No translations, regional defaults, runtime formatter or PostgreSQL tests are deployed. Phase 2 remains in progress.
