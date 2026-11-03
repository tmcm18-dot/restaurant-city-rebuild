#!/usr/bin/env python3
"""Promote economy and customer-service scalar research as frozen draft config sets."""
from __future__ import annotations
import csv
import hashlib
import json
import os
import re
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
DATASETS=[
 {"path":"database/mechanics/economy_gp_offline_historical.csv","expected":52,
  "namespace":"economy_gp_offline","namespace_name":"Economy and offline historical parameters",
  "set_key":"historical_economy_gp_offline","set_name":"Historical economy and offline parameters"},
 {"path":"database/mechanics/customers_service_popularity_historical.csv","expected":30,
  "namespace":"customers_service_popularity","namespace_name":"Customer service and popularity historical parameters",
  "set_key":"historical_customers_service","set_name":"Historical customer service and popularity parameters"}
]

def parse_value(raw):
    value=(raw or "").strip()
    if value.lower() in {"true","false"}:return "boolean",value.lower()=="true"
    if re.fullmatch(r"-?\d+",value):return "integer",int(value)
    if re.fullmatch(r"-?\d+\.\d+",value):return "decimal",float(value)
    return "string",value

def promote(cur,version_id,dataset):
    path=ROOT/dataset["path"]
    raw=path.read_bytes()
    checksum=hashlib.sha256(raw).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=dataset["expected"]:raise RuntimeError(f"unexpected_row_count_{dataset['path']}:{len(rows)}")
    cur.execute(
        """INSERT INTO rc2.config_namespaces(namespace_key,display_name,description,namespace_status)
           VALUES (%s,%s,%s,'read_only')
           ON CONFLICT(namespace_key) DO UPDATE SET description=EXCLUDED.description,namespace_status='read_only'
           RETURNING id""",
        (dataset["namespace"],dataset["namespace_name"],
         "Evidence-preserving scalar values; frozen historical data, not live gameplay defaults."))
    namespace_id=cur.fetchone()[0]
    cur.execute(
        """INSERT INTO rc2.config_sets(namespace_id,config_set_key,display_name,description,config_set_status)
           VALUES (%s,%s,%s,%s,'frozen')
           ON CONFLICT(namespace_id,config_set_key) DO UPDATE SET
             description=EXCLUDED.description,config_set_status='frozen' RETURNING id""",
        (namespace_id,dataset["set_key"],dataset["set_name"],
         "Historical parameter catalogue; no values are published to live runtime."))
    set_id=cur.fetchone()[0]
    cur.execute("SELECT id FROM rc2.config_set_versions WHERE config_set_id=%s AND version_number=1",(set_id,))
    found=cur.fetchone()
    if found:
        set_version_id=found[0]
        cur.execute(
            """UPDATE rc2.config_set_versions SET game_version_id=%s,version_status='draft',
               change_summary=%s,content_hash=%s,validated_at=NULL,approved_by_player_id=NULL,
               approved_at=NULL,published_at=NULL WHERE id=%s""",
            (version_id,"Historical values preserved as draft; not runtime balance.",checksum,set_version_id))
    else:
        cur.execute(
            """INSERT INTO rc2.config_set_versions
               (config_set_id,version_number,game_version_id,environment_key,platform_key,region_key,
                version_status,change_summary,content_hash)
               VALUES (%s,1,%s,'historical','all','all','draft',
                       'Historical values preserved as draft; not runtime balance.',%s) RETURNING id""",
            (set_id,version_id,checksum))
        set_version_id=cur.fetchone()[0]
    batch_key=f"phase5-scalar-config:{dataset['namespace']}:{checksum}"
    cur.execute("SELECT id FROM rc2.data_import_batches WHERE batch_key=%s",(batch_key,))
    found=cur.fetchone()
    if found:
        batch_id=found[0]
        cur.execute("UPDATE rc2.data_import_batches SET import_status='importing',completed_at=NULL WHERE id=%s",(batch_id,))
    else:
        cur.execute(
            """INSERT INTO rc2.data_import_batches
               (batch_key,source_description,source_format,source_checksum,target_version,
                import_status,rights_status)
               VALUES (%s,%s,'csv',%s,'unknown-historical-build','importing','not_applicable')
               RETURNING id""",
            (batch_key,dataset["set_name"],checksum))
        batch_id=cur.fetchone()[0]
    links=0
    for row_number,row in enumerate(rows,start=2):
        record_id=(row.get("record_id") or "").strip()
        system=(row.get("system") or "").strip()
        field=(row.get("field") or "").strip()
        if not record_id or not field:raise RuntimeError(f"missing_parameter_identity_{dataset['path']}_row_{row_number}")
        base_key=re.sub(r"[^a-z0-9]+","_",f"{system}_{field}".lower()).strip("_")
        parameter_key=base_key+"__"+record_id.lower()
        value_type,parsed=parse_value(row.get("value"))
        locator=f"{dataset['path']}#row={row_number}"
        cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
        evidence=cur.fetchone()
        if not evidence:raise RuntimeError(f"evidence_missing_for_{locator}")
        evidence_id,confidence=evidence
        metadata=dict(row)
        metadata["classification"]="historical_scalar_not_live_default"
        metadata["confidence"]=confidence
        cur.execute(
            """INSERT INTO rc2.config_parameter_definitions
               (namespace_id,parameter_key,display_name,description,value_type,default_value,
                validation_rules,allowed_scopes,is_sensitive,requires_restart,parameter_status)
               VALUES (%s,%s,%s,%s,%s,NULL,%s::jsonb,ARRAY['historical']::text[],false,false,'active')
               ON CONFLICT(namespace_id,parameter_key) DO UPDATE SET
                 display_name=EXCLUDED.display_name,description=EXCLUDED.description,
                 value_type=EXCLUDED.value_type,validation_rules=EXCLUDED.validation_rules
               RETURNING id""",
            (namespace_id,parameter_key,field.replace("_"," ").title(),
             f"Historical {system} parameter; source record {record_id}.",
             value_type,json.dumps(metadata,ensure_ascii=False)))
        parameter_id=cur.fetchone()[0]
        cur.execute(
            """INSERT INTO rc2.config_values(config_set_version_id,parameter_definition_id,value_json,value_source,notes)
               VALUES (%s,%s,%s::jsonb,'explicit',%s)
               ON CONFLICT(config_set_version_id,parameter_definition_id) DO UPDATE SET
                 value_json=EXCLUDED.value_json,value_source='explicit',notes=EXCLUDED.notes
               RETURNING id""",
            (set_version_id,parameter_id,json.dumps(parsed,ensure_ascii=False),
             f"Raw value {row.get('value')} {row.get('unit')}; scope {row.get('version_scope')}."))
        value_id=cur.fetchone()[0]
        cur.execute(
            """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
               VALUES (%s,'config_parameter_definition',%s,'supports') ON CONFLICT DO NOTHING""",
            (evidence_id,parameter_id))
        cur.execute(
            """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
               VALUES (%s,'config_value',%s,'supports') ON CONFLICT DO NOTHING""",
            (evidence_id,value_id))
        row_hash=hashlib.sha256(json.dumps(row,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
        cur.execute(
            """INSERT INTO rc2.data_import_records
               (batch_id,source_record_key,source_locator,source_record_hash,target_entity,
                target_record_key,record_status,transformed_preview,imported_at)
               VALUES (%s,%s,%s,%s,'config_value',%s,'imported',%s::jsonb,now())
               ON CONFLICT(batch_id,source_record_key) DO UPDATE SET
                 source_locator=EXCLUDED.source_locator,source_record_hash=EXCLUDED.source_record_hash,
                 target_record_key=EXCLUDED.target_record_key,record_status='imported',
                 transformed_preview=EXCLUDED.transformed_preview,imported_at=now()""",
            (batch_id,record_id,locator,row_hash,str(value_id),json.dumps(metadata,ensure_ascii=False)))
        links+=2
    cur.execute("SELECT count(*) FROM rc2.config_parameter_definitions WHERE namespace_id=%s",(namespace_id,))
    definitions=cur.fetchone()[0]
    cur.execute("SELECT count(*) FROM rc2.config_values WHERE config_set_version_id=%s",(set_version_id,))
    values=cur.fetchone()[0]
    if (definitions,values,links)!=(dataset["expected"],dataset["expected"],dataset["expected"]*2):
        raise RuntimeError(f"scalar_config_reconciliation_failed:{dataset['namespace']}:{definitions}:{values}:{links}")
    summary={"source_file":dataset["path"],"source_rows":dataset["expected"],
             "parameter_definitions":definitions,"config_values":values,"evidence_links":links,
             "config_set_status":"frozen","config_version_status":"draft","runtime_publication":False}
    cur.execute(
        """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
           validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
    reconciliation_key=f"phase5-scalar-config:{dataset['namespace']}:{checksum}"
    cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
    if not cur.fetchone():
        cur.execute(
            """INSERT INTO rc2.data_reconciliation_runs
               (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
               VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
            (batch_id,reconciliation_key,json.dumps({"csv_rows":dataset["expected"]}),
             json.dumps({"parameter_definitions":definitions,"config_values":values,"evidence_links":links}),
             json.dumps({"missing":0,"duplicates":0})))
    return dataset["namespace"],definitions,values,links

def main():
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            version=cur.fetchone()
            if not version:raise RuntimeError("unknown_historical_build_version_missing")
            results=[promote(cur,version[0],dataset) for dataset in DATASETS]
        conn.commit()
    print("PHASE5_ECONOMY_CUSTOMER_PASS "+json.dumps(results))
if __name__=="__main__":main()
