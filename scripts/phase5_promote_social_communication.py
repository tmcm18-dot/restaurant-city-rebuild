#!/usr/bin/env python3
"""Promote social and communication feature rows as frozen, evidence-linked config catalogues."""
from __future__ import annotations
import csv
import hashlib
import json
import os
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
DATASETS=[
 {"path":"database/social/social_multiplayer_historical.csv","expected":27,"key_field":"feature_key","display_field":"feature_key",
  "namespace":"social_multiplayer","namespace_name":"Social and multiplayer feature catalogue",
  "set_key":"historical_social_multiplayer","set_name":"Historical social and multiplayer features",
  "description":"Evidence-backed social identity, neighbor, gift, visit, and multiplayer feature descriptions."},
 {"path":"database/communication/communication_mail_notifications_historical.csv","expected":23,"key_field":"feature_key","display_field":"feature_key",
  "namespace":"communication_mail","namespace_name":"Communication and mailbox feature catalogue",
  "set_key":"historical_communication_mail","set_name":"Historical communication and mailbox features",
  "description":"Evidence-backed mailbox, notification, and communication feature descriptions."},
 {"path":"database/audio/audio_music_interface_historical.csv","expected":21,"key_field":"feature","display_field":"feature",
  "namespace":"audio_music_interface","namespace_name":"Audio and music interface feature catalogue",
  "set_key":"historical_audio_music","set_name":"Historical audio and music features",
  "description":"Evidence-backed audio, music, and interface feature descriptions."},
 {"path":"database/mechanics/maintenance_repairs_historical.csv","expected":15,"key_field":"object_or_action","display_field":"object_or_action",
  "namespace":"maintenance_repairs","namespace_name":"Maintenance and repair feature catalogue",
  "set_key":"historical_maintenance_repairs","set_name":"Historical maintenance and repair features",
  "description":"Evidence-backed maintenance triggers, repairs, and staff behavior descriptions."},
 {"path":"database/media/photo_capture_historical.csv","expected":14,"key_field":"feature_key","display_field":"feature_key",
  "namespace":"photo_capture","namespace_name":"Photo capture feature catalogue",
  "set_key":"historical_photo_capture","set_name":"Historical photo capture features",
  "description":"Evidence-backed photo capture, snapshot, and sharing feature descriptions."}
]

def promote(cur,version_id,dataset):
    path=ROOT/dataset["path"]
    raw_bytes=path.read_bytes()
    checksum=hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=dataset["expected"]:
        raise RuntimeError(f"expected_{dataset['expected']}_rows_for_{dataset['path']}_got_{len(rows)}")
    cur.execute(
        """INSERT INTO rc2.config_namespaces(namespace_key,display_name,description,namespace_status)
           VALUES (%s,%s,%s,'read_only')
           ON CONFLICT(namespace_key) DO UPDATE SET description=EXCLUDED.description,namespace_status='read_only'
           RETURNING id""",
        (dataset["namespace"],dataset["namespace_name"],dataset["description"]))
    namespace_id=cur.fetchone()[0]
    cur.execute(
        """INSERT INTO rc2.config_sets(namespace_id,config_set_key,display_name,description,config_set_status)
           VALUES (%s,%s,%s,%s,'frozen')
           ON CONFLICT(namespace_id,config_set_key) DO UPDATE SET
             description=EXCLUDED.description,config_set_status='frozen' RETURNING id""",
        (namespace_id,dataset["set_key"],dataset["set_name"],"Historical feature metadata only; not live feature flags."))
    set_id=cur.fetchone()[0]
    cur.execute("SELECT id FROM rc2.config_set_versions WHERE config_set_id=%s AND version_number=1",(set_id,))
    found=cur.fetchone()
    if found:
        set_version_id=found[0]
        cur.execute(
            """UPDATE rc2.config_set_versions SET game_version_id=%s,version_status='draft',
               change_summary=%s,content_hash=%s,validated_at=NULL,approved_by_player_id=NULL,
               approved_at=NULL,published_at=NULL WHERE id=%s""",
            (version_id,"Evidence-preserving feature catalogue; not runtime toggles.",checksum,set_version_id))
    else:
        cur.execute(
            """INSERT INTO rc2.config_set_versions
               (config_set_id,version_number,game_version_id,environment_key,platform_key,region_key,
                version_status,change_summary,content_hash)
               VALUES (%s,1,%s,'historical','all','all','draft',
                       'Evidence-preserving feature catalogue; not runtime toggles.',%s) RETURNING id""",
            (set_id,version_id,checksum))
        set_version_id=cur.fetchone()[0]
    batch_key=f"phase5-feature-set:{dataset['namespace']}:{checksum}"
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
            (batch_key,dataset["description"],checksum))
        batch_id=cur.fetchone()[0]
    links=0
    for row_number,row in enumerate(rows,start=2):
        record_id=(row.get("record_id") or "").strip()
        key_field=dataset.get("key_field","feature_key")\n        display_field=dataset.get("display_field",key_field)\n        feature_key=(row.get(key_field) or "").strip()
        if not record_id or not feature_key:raise RuntimeError(f"missing_feature_identity_{dataset['path']}_row_{row_number}")
        parameter_key=f"{feature_key}__{record_id.lower()}"
        locator=f"{dataset['path']}#row={row_number}"
        cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
        evidence=cur.fetchone()
        if not evidence:raise RuntimeError(f"evidence_missing_for_{locator}")
        evidence_id,confidence=evidence
        metadata=dict(row)
        metadata["classification"]="historical_feature_description_not_runtime_flag"
        metadata["source_record_id"]=record_id
        metadata["version_scope_preserved"]=row.get("date_or_version") or row.get("version_scope")
        cur.execute(
            """INSERT INTO rc2.config_parameter_definitions
               (namespace_id,parameter_key,display_name,description,value_type,default_value,
                validation_rules,allowed_scopes,is_sensitive,requires_restart,parameter_status)
               VALUES (%s,%s,%s,%s,'json',NULL,%s::jsonb,ARRAY['historical']::text[],false,false,'active')
               ON CONFLICT(namespace_id,parameter_key) DO UPDATE SET
                 display_name=EXCLUDED.display_name,description=EXCLUDED.description,
                 value_type='json',validation_rules=EXCLUDED.validation_rules
               RETURNING id""",
            (namespace_id,parameter_key,feature_key.replace("_"," ").title(),
             row.get("description") or row.get("message_or_event"),
             json.dumps(metadata,ensure_ascii=False)))
        parameter_id=cur.fetchone()[0]
        cur.execute(
            """INSERT INTO rc2.config_values(config_set_version_id,parameter_definition_id,value_json,value_source,notes)
               VALUES (%s,%s,%s::jsonb,'explicit',%s)
               ON CONFLICT(config_set_version_id,parameter_definition_id) DO UPDATE SET
                 value_json=EXCLUDED.value_json,value_source='explicit',notes=EXCLUDED.notes
               RETURNING id""",
            (set_version_id,parameter_id,json.dumps(metadata,ensure_ascii=False),
             f"Source record {record_id}; confidence {confidence}; not a runtime feature flag."))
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
        raise RuntimeError(f"feature_set_reconciliation_failed:{dataset['namespace']}:{definitions}:{values}:{links}")
    summary={"source_file":dataset["path"],"source_rows":dataset["expected"],
             "parameter_definitions":definitions,"config_values":values,"evidence_links":links,
             "config_set_status":"frozen","config_version_status":"draft","runtime_flags_created":False}
    cur.execute(
        """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
           validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
    reconciliation_key=f"phase5-feature-set:{dataset['namespace']}:{checksum}"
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
    print("PHASE5_SOCIAL_COMMUNICATION_PASS "+json.dumps(results))

if __name__=="__main__":main()
