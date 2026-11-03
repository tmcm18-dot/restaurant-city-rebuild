-- Extend explicit provenance links to canonical achievement and mission records.
ALTER TABLE rc2.evidence_links
  DROP CONSTRAINT IF EXISTS evidence_links_entity_type_check;
ALTER TABLE rc2.evidence_links
  ADD CONSTRAINT evidence_links_entity_type_check
  CHECK (entity_type IN (
    'game_version','ingredient','ingredient_version','recipe','recipe_version',
    'item','item_version','event','event_version','asset',
    'achievement','mission_version','mission_objective',
    'config_parameter_definition','config_value'
  ));
