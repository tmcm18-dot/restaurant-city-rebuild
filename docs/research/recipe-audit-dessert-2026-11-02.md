# Dessert recipes audit — 2026-11-02

## Scope and source
Working reference: [Restaurant City Wiki — Recipes](https://restaurantcity.fandom.com/wiki/Recipes), section **Dessert Recipes**, consulted 2026-11-02. This is a community-maintained retrospective table, not an official Playfish export or a table tied to a specific game build.

The CSV includes dessert rows visible in the current extracted table. `limited` is assigned when the wiki row has an asterisk; `permanent` when it does not. This is the current wiki classification, not a dated historical availability claim.

## Audit actions
- Replaced the prior partial Dessert CSV with a normalized 10-column transcription.
- Added the missing permanent desserts and limited-time entries visible in the source, including Candy Shop recipes, Sakura Mochi, Snowflake Cake, Chocolate Chip-era holiday group entries where present in this extraction, and the later event desserts through Black Forest Cake.
- Preserved repeated ingredient slots exactly (e.g. Apple and Peach Bonbons, Cheese Board, Pineapple Cubes, Billionaire Mousse).
- The wiki table contains a repeated Chocolate Fondant row. It is represented once under a single recipe key and flagged as a source duplicate; the duplicate display is not treated as a second distinct recipe.
- Cookbook cells missing from the extract are left blank and noted where the cookbook is visible but alignment is lost.
- Recipe names and ingredient strings are kept as rendered by the source; no culinary normalization or inferred ingredients.

## Data quality status
- `transcribed`: recipe row and visible ingredient sequence/cookbook align.
- `source_table_incomplete`: one or more cells are absent or misaligned in the extracted HTML. The notes record visible cookbook evidence where possible.
- `source_table_duplicate`: repeated display row in the wiki table; unique recipe key retained pending corroboration.
- Ingredient slots are unlock requirements only; this file does not contain level-up quantities.

## Follow-up required
1. Verify incomplete cookbook/ingredient cells with individual recipe pages or archived screenshots.
2. Check whether repeated rows reflect a wiki duplication or a distinct historical variant.
3. Compare the dessert table against dated client builds, announcements and original SWF/BIN data if recovered.
4. Keep the catalog provisional until source coverage and version attribution are established.
