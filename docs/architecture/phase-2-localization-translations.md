# Phase 2 — Block 15: languages, translations and localization

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 1, 13 and 14; integrates with recipes, ingredients, items, UI, notifications and events.  
**Scope:** locale registry, versioned text, translation workflow, fallback rules, plural forms and domain bindings.

## 1. Objective

Keep the identity of a game object separate from the text shown to the player. A recipe or item remains the same canonical entity while its display name, description or other visible text may differ by game build and locale.

Original strings, translations and community suggestions must remain distinguishable. A translated string is not evidence that the original game used that wording.

## 2. Existing UI localization

Block 13 already introduced `rc2.ui_localized_strings`, with version, locale, key, value and evidence. This table is retained as the UI-specific source inventory; it is not silently dropped or renamed.

The new `localization_ui_bindings` table links existing UI string records to the shared localization key catalog. A migration/import process can populate shared entries while preserving the original UI record and its evidence.

## 3. New tables

| Table | Responsibility |
|---|---|
| `locale_definitions` | Language/locale registry, script, region and text direction. |
| `locale_fallbacks` | Ordered fallback locales when a translation is unavailable. |
| `localization_keys` | Stable namespace/key identity and expected content/parameters. |
| `localization_text_entries` | Source text, translations, suggestions and version validity. |
| `localization_plural_forms` | Locale-specific plural categories for pluralizable strings. |
| `localization_recipe_bindings` | Recipe names, descriptions and hints. |
| `localization_ingredient_bindings` | Ingredient names and labels. |
| `localization_item_bindings` | Furniture, appliance, decoration and other item text. |
| `localization_ui_bindings` | Link to UI string records already defined in block 13. |
| `localization_review_events` | Auditable review/approval/rejection history. |

## 4. Version and locale behavior

A text entry can be scoped to a specific game version or be version-independent when the evidence supports that decision. The runtime should resolve text in this order:

1. Exact game version and requested locale.
2. Configured fallback locale(s), in priority order.
3. The verified source-language entry for that same version.
4. A stable key or explicit missing-text marker if no verified entry exists.

Fallback chains must be acyclic. The runtime must not silently choose a string from a different historical build.

Locale identifiers should follow BCP 47 where practical (for example, language plus optional script/region). The database does not assume that every build shipped every locale.

## 5. Translation quality and placeholders

- Keep source text and translated text in separate entries.
- Preserve placeholders and their types (for example, player name, quantity or currency amount).
- Use plural categories only where the language and string require them.
- Keep markup/rich text constrained to an allowlist and sanitize it before rendering.
- Track machine drafts, human drafts, reviewed and approved states separately.
- Record review decisions and evidence; do not promote an unverified community translation to approved.
- Keep missing/unknown values explicit rather than filling them with invented copy.

## 6. Binding domain content

Recipe, ingredient and item binding tables use real foreign keys to their version records. This avoids a generic polymorphic entity reference that could not enforce referential integrity.

The UI binding table references the existing UI string row. Other text namespaces can be added for tutorials, events, notifications, achievements, social messages and shop copy without changing the translation-entry model.

## 7. Historical research limits

The current catalog and UI documentation contain display names and string keys in some areas, but they do not establish a complete multilingual resource dump for all Restaurant City builds from 2009–2012.

The project must recover language files, screenshots or source references by build and locale before marking entries as historically confirmed. The existing English recipe names in the research catalog are not proof that English was the only original language, nor that a particular Spanish translation appeared in the game.

No bulk translations are seeded in this block. The schema is infrastructure for storing verified text and reviewed translations.

## 8. Acceptance and validation

1. Apply migrations after blocks 1 and 13 on a clean PostgreSQL database.
2. Verify all binding foreign keys and version consistency.
3. Test exact-locale lookup and deterministic fallback.
4. Reject cyclic fallback configurations.
5. Test placeholder parity and plural forms for each supported locale.
6. Ensure only approved entries are served as production translations.
7. Confirm disputed source strings remain visibly flagged in editorial tooling.
8. Import a small evidence-backed sample before bulk localization.
9. Compare at least one UI string, one recipe and one item across builds before marking the workflow historically verified.

**Completion criterion for this block:** schema and documentation are published and retrievable. Historical string recovery, translation population, runtime integration and PostgreSQL validation remain pending. Phase 2 remains in progress.
