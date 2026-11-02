# Main recipes audit — 2026-11-02

## Scope and source
Primary working reference: [Restaurant City Wiki — Recipes](https://restaurantcity.fandom.com/wiki/Recipes), section **Main Recipes**, consulted 2026-11-02. This is a community-maintained retrospective list, not an official Playfish export and not tied to a specific client/server build.

The CSV transcribes Main rows visible in the current source extract. The asterisk classification is copied as `limited`; absence of an asterisk is classified `permanent`. This reflects the wiki's current table, not a dated availability window.

## Changes made
- Replaced the previous Main CSV with a consistent 10-column structure matching the audited Starter file.
- Added the visible missing Main rows, including Ham And Cheese Sandwich, Lovely Steak, Cosmic Bacon Orb, Hawai'ian Pizza, Pastrami Sandwich, Cute Chocolate Egg, Easter Lamb with Herbs, Seafood Platter, Tom Yung Kung, Nasi Lemak, Chicken Adobo, Duck Ragout, Steak Dianne, Irish Stew, Pizza Quattro Stagioni, Pizza Prosciutto e Funghi, Spaghetti Aglio e Olio and other visible entries.
- Preserved repeated ingredient slots (for example 72oz Steak, Duck Confit, T-bone Steak).
- Retained the source's unusual Seafood Pasta Bake sequence exactly as rendered: Ginger; Basil; Chicken. It is flagged ambiguous rather than silently replaced with plausible seafood ingredients.
- Marked rows with lost/misaligned cookbook or ingredient cells as incomplete.
- Marked Roast Salmon and Asparagus incomplete because the current extract shows its name but no ingredient cells.
- The Lobster row is not treated as having Soda as a confirmed ingredient: the extracted HTML has a lone Soda token and a Bowling Alley cookbook token in a malformed row. Ingredients remain blank pending better evidence.

## Records not carried forward
The prior CSV included Soy Roast Chicken, Spaghetti Bolognese, Spaghetti Carbonara, Sushi Selection, Texas Barbecued Brisket, The Chickenator, The Strike Meal Deal and Three-Cup Chicken. These names do not appear in the Main table portion visible in the current source extract. They are not asserted to be invalid historical dishes; they are excluded from this table pending an independent source or individual recipe evidence.

## Data quality
- `transcribed`: recipe name and ingredient sequence/cookbook align clearly in the extracted table.
- `source_table_incomplete`: one or more cells appear lost or shifted by the HTML extraction; notes preserve what is visible.
- `source_table_ambiguous`: visible ingredient sequence is suspicious and needs independent verification.
- No quantities for level-up progression are encoded here. These are recipe-unlock ingredient slots only.

## Required follow-up
1. Check individual recipe pages or original screenshots for all incomplete/ambiguous rows.
2. Cross-check excluded rows against the Ingredients index, individual recipe pages, archived client data and contemporaneous sources.
3. Confirm Main list coverage against a dated game build before calling it complete.
4. Keep recipe-level ingredient slots separate from level 2–10 upgrade requirements.
