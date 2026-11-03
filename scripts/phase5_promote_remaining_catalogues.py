#!/usr/bin/env python3
"""Promote remaining historical construction, garden, quiz and station catalogues as frozen evidence-linked metadata."""
from __future__ import annotations
import csv, hashlib, json, os, re
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
DATASETS=[
 {"path":"database/construction/construction_placement_rules_historical.csv","expected":29,"key":"record_id","namespace":"construction_placement","label":"Construction placement and layout rules"},
 {"path":"database/construction/interior_dimensions_historical.csv","expected":26,"key":"record_id","namespace":"interior_dimensions","label":"Interior dimensions by reported level"},
 {"path":"database/construction/outdoor_expansions_historical.csv","expected":14,"key":"record_id","namespace":"outdoor_expansions","label":"Outdoor expansion progression"},
 {"path":"database/mechanics/gardens_ingredients_historical.csv","expected":41,"key":"record_id","namespace":"garden_ingredients","label":"Garden and ingredient acquisition parameters"},
 {"path":"database/mechanics/food_quiz_gourmet_king_historical.csv","expected":20,"key":"record_id","namespace":"food_quiz_gourmet_king","label":"Daily food quiz and Gourmet King features"},
 {"path":"database/stations/special_stations_unlocks_historical.csv","expected":9,"key":"station_id","namespace":"special_station_unlocks","label":"Special station unlock and progression catalogue"},
 {"path":"database/items/special_stations_historical.csv","expected":18,"key":"station_id","namespace":"special_station_features","label":"Special station functional feature catalogue"},
 {"path":"database/items/item_functional_effects_historical.csv","expected":42,"key":"effect_id","namespace":"item_functional_effects","label":"Functional effects of historical objects"},
 {"path":"database/recipes/recipe_mastery_progression_historical.csv","expected":27,"key":"record_id","namespace":"recipe_mastery_progression","label":"Recipe level and mastery progression"},
]

def promote(cur, version_id, dataset):
    path=ROOT/dataset["path"]
    raw=path.read_bytes()
    checksum=hashlib.sha256(raw).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=dataset["expected"]:
        raise RuntimeError(f"expected_{dataset['expected']}_rows_for_{dataset['path']}_got_{len(rows)}")
    namespace=dataset["namespace"]
    cur.execute("""INSERT INTO rc2.config_namespaces(namespace_key,display_name,description,namespace_status)
      VALUES (%s,%s,%s,'read_only')
      ON CONFLICT(namespace_key) DO UPDATE SET display_name=EXCLUDED.display_name,
      description=EXCLUDED.description,namespace_status='read_only' RETURNING id""",
      (namespace,dataset["label"],"Evidence-preserving historical catalogue; metadata only, not runtime balance or feature flags."))
    namespace_id=cur.fetchone()[0]
    set_key="historical_"+namespace
    cur.execute("""INSERT INTO rc2.config_sets(namespace_id,config_set_key,display_name,description,config_set_status)
      VALUES (%s,%s,%s,%s,'frozen')
      ON CONFLICT(namespace_id,config_set_key) DO UPDATE SET description=EXCLUDED.description,
      config_set_status='frozen' RETURNING id""",
      (namespace_id,set_key,dataset["label"],"Source rows retained as JSON metadata; not published to simulation."))
    set_id=cur.fetchone()[0]
    cur.execute("SELECT id FROM rc2.config_set_versions WHERE config_set_id=%s AND version_number=1",(set_id,))
    found=cur.fetchone()
    if found:
        set_version_id=found[0]
        cur.execute("""UPDATE rc2.config_set_versions SET game_version_id=%s,version_status='draft',
          change_summary=%s,content_hash=%s,validated_at=NULL,approved_by_player_id=NULL,
          approved_at=NULL,published_at=NULL WHERE id=%s""",
          (version_id,"Evidence-preserving historical catalogue; not runtime parameters.",checksum,set_version_id))
    else:
        cur.execute("""INSERT INTO rc2.config_set_versions
          (config_set_id,version_number,game_version_id,environment_key,platform_key,region_key,
           version_status,change_summary,content_hash)
          VALUES (%s,1,%s,'historical','all','all','draft',
          'Evidence-preserving historical catalogue; not runtime parameters.',%s) RETURNING id""",
          (set_id,version_id,checksum))
        set_version_id=cur.fetchone()[0]
    batch_key=f"phase5-catalog:{namespace}:{checksum}"
    cur.execute("SELECT id FROM rc2.data_import_batches WHERE batch_key=%s",(batch_key,))
    found=cur.fetchone()
    if found:
        batch_id=found[0]
        cur.execute("UPDATE rc2.data_import_batches SET import_status='importing',completed_at=NULL WHERE id=%s",(batch_id,))
    else:
        cur.execute("""INSERT INTO rc2.data_import_batches
          (batch_key,source_description,source_format,source_checksum,target_version,import_status,rights_status)
          VALUES (%s,%s,'csv',%s,'unknown-historical-build','importing','not_applicable') RETURNING id""",
          (batch_key,dataset["label"],checksum))
        batch_id=cur.fetchone()[0]
    links=0
    for row_number,row in enumerate(rows,start=2):
        record_id=(row.get(dataset["key"]) or "").strip()
        if not record_id: raise RuntimeError(f"missing_record_key:{dataset['path']}:{row_number}")
        locator=f"{dataset['path']}#row={row_number}"
        cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
        evidence=cur.fetchone()
        if not evidence: raise RuntimeError(f"evidence_missing_for_{locator}")
        evidence_id,confidence=evidence
        metadata=dict(row)
        metadata.update({"classification":"historical_catalogue_metadata_not_runtime_config",
                         "source_record_id":record_id,"confidence":confidence,
                         "source_file":dataset["path"],"source_row":row_number})
        safe_key=re.sub(r"[^a-z0-9_]+","_",record_id.lower()).strip("_")
        cur.execute("""INSERT INTO rc2.config_parameter_definitions
          (namespace_id,parameter_key,display_name,description,value_type,default_value,
           validation_rules,allowed_scopes,is_sensitive,requires_restart,parameter_status)
          VALUES (%s,%s,%s,%s,'json',NULL,%s::jsonb,ARRAY['historical']::text[],false,false,'active')
          ON CONFLICT(namespace_id,parameter_key) DO UPDATE SET display_name=EXCLUDED.display_name,
          description=EXCLUDED.description,value_type='json',validation_rules=EXCLUDED.validation_rules
          RETURNING id""",
          (namespace_id,safe_key,record_id,dataset["label"],json.dumps(metadata,ensure_ascii=False)))
        parameter_id=cur.fetchone()[0]
        cur.execute("""INSERT INTO rc2.config_values
          (config_set_version_id,parameter_definition_id,value_json,value_source,notes)
          VALUES (%s,%s,%s::jsonb,'explicit',%s)
          ON CONFLICT(config_set_version_id,parameter_definition_id) DO UPDATE SET
          value_json=EXCLUDED.value_json,value_source='explicit',notes=EXCLUDED.notes RETURNING id""",
          (set_version_id,parameter_id,json.dumps(metadata,ensure_ascii=False),
           f"Historical record {record_id}; confidence {confidence}; not a live game setting."))
        value_id=cur.fetchone()[0]
        for entity_type,entity_id in (("config_parameter_definition",parameter_id),("config_value",value_id)):
            cur.execute("""INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
              VALUES (%s,%s,%s,'supports') ON CONFLICT DO NOTHING""",(evidence_id,entity_type,entity_id))
        row_hash=hashlib.sha256(json.dumps(row,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
        cur.execute("""INSERT INTO rc2.data_import_records
          (batch_id,source_record_key,source_locator,source_record_hash,target_entity,target_record_key,
           record_status,transformed_preview,imported_at)
          VALUES (%s,%s,%s,%s,'config_value',%s,'imported',%s::jsonb,now())
          ON CONFLICT(batch_id,source_record_key) DO UPDATE SET source_locator=EXCLUDED.source_locator,
          source_record_hash=EXCLUDED.source_record_hash,target_record_key=EXCLUDED.target_record_key,
          record_status='imported',transformed_preview=EXCLUDED.transformed_preview,imported_at=now()""",
          (batch_id,record_id,locator,row_hash,str(value_id),json.dumps(metadata,ensure_ascii=False)))
        links+=2
    cur.execute("SELECT count(*) FROM rc2.config_parameter_definitions WHERE namespace_id=%s",(namespace_id,))
    definitions=cur.fetchone()[0]
    cur.execute("SELECT count(*) FROM rc2.config_values WHERE config_set_version_id=%s",(set_version_id,))
    values=cur.fetchone()[0]
    if (definitions,values,links)!=(dataset["expected"],dataset["expected"],dataset["expected"]*2):
        raise RuntimeError(f"catalogue_reconciliation_failed:{namespace}:{definitions}:{values}:{links}")
    summary={"source_file":dataset["path"],"source_rows":dataset["expected"],
             "parameter_definitions":definitions,"config_values":values,"evidence_links":links,
             "config_set_status":"frozen","config_version_status":"draft","runtime_publication":False}
    cur.execute("""UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
      validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
    reconciliation_key=f"phase5-catalog:{namespace}:{checksum}"
    cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
    if not cur.fetchone():
        cur.execute("""INSERT INTO rc2.data_reconciliation_runs
          (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
          VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
          (batch_id,reconciliation_key,json.dumps({"csv_rows":dataset["expected"]}),
           json.dumps({"parameter_definitions":definitions,"config_values":values,"evidence_links":links}),
           json.dumps({"missing":0,"duplicates":0})))
    return namespace,definitions,values,links

def main():
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            found=cur.fetchone()
            if not found: raise RuntimeError("unknown_historical_build_version_missing")
            results=[promote(cur,found[0],dataset) for dataset in DATASETS]
        conn.commit()
    print("PHASE5_REMAINING_CATALOGUES_PASS "+json.dumps(results))

if __name__=="__main__":
    main()
