#!/usr/bin/env python3
"""Promote avatar personalization feature research as a frozen draft config catalogue."""
from __future__ import annotations
import csv
import hashlib
import json
import os
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
RELATIVE="database/identity/avatar_personalization_historical.csv"

def main():
    path=ROOT/RELATIVE
    raw_bytes=path.read_bytes()
    checksum=hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=22:raise RuntimeError(f"expected_22_avatar_feature_rows_got_{len(rows)}")
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            version=cur.fetchone()
            if not version:raise RuntimeError("unknown_historical_build_version_missing")
            version_id=version[0]
            cur.execute(
                """INSERT INTO rc2.config_namespaces(namespace_key,display_name,description,namespace_status)
                   VALUES ('avatar_personalization','Avatar personalization feature catalogue',
                           'Evidence-backed avatar, staff identity, clothing, editor and photo feature descriptions. Read-only historical metadata.',
                           'read_only')
                   ON CONFLICT(namespace_key) DO UPDATE SET description=EXCLUDED.description,namespace_status='read_only'
                   RETURNING id""")
            namespace_id=cur.fetchone()[0]
            cur.execute(
                """INSERT INTO rc2.config_sets(namespace_id,config_set_key,display_name,description,config_set_status)
                   VALUES (%s,'historical_avatar_personalization','Historical avatar personalization',
                           'Feature catalogue only; not runtime feature flags or a complete clothing inventory.','frozen')
                   ON CONFLICT(namespace_id,config_set_key) DO UPDATE SET
                     description=EXCLUDED.description,config_set_status='frozen' RETURNING id""",(namespace_id,))
            set_id=cur.fetchone()[0]
            cur.execute("SELECT id FROM rc2.config_set_versions WHERE config_set_id=%s AND version_number=1",(set_id,))
            found=cur.fetchone()
            if found:
                set_version_id=found[0]
                cur.execute(
                    """UPDATE rc2.config_set_versions SET game_version_id=%s,version_status='draft',
                       change_summary=%s,content_hash=%s,validated_at=NULL,approved_by_player_id=NULL,
                       approved_at=NULL,published_at=NULL WHERE id=%s""",
                    (version_id,"Evidence-preserving avatar feature catalogue; not live feature flags.",checksum,set_version_id))
            else:
                cur.execute(
                    """INSERT INTO rc2.config_set_versions
                       (config_set_id,version_number,game_version_id,environment_key,platform_key,region_key,
                        version_status,change_summary,content_hash)
                       VALUES (%s,1,%s,'historical','all','all','draft',
                               'Evidence-preserving avatar feature catalogue; not live feature flags.',%s) RETURNING id""",
                    (set_id,version_id,checksum))
                set_version_id=cur.fetchone()[0]
            batch_key=f"phase5-avatar-features:{checksum}"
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
                    (batch_key,"Avatar personalization historical feature catalogue",checksum))
                batch_id=cur.fetchone()[0]
            links=0
            for row_number,row in enumerate(rows,start=2):
                record_id=(row.get("record_id") or "").strip()
                feature_key=(row.get("feature_key") or "").strip()
                name=(row.get("item_or_option") or "").strip()
                if not record_id or not feature_key or not name:raise RuntimeError(f"missing_avatar_feature_identity_row_{row_number}")
                locator=f"{RELATIVE}#row={row_number}"
                cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
                evidence=cur.fetchone()
                if not evidence:raise RuntimeError(f"evidence_missing_for_{locator}")
                evidence_id,confidence=evidence
                metadata={
                    "record_id":record_id,"feature_group":row.get("feature_group"),
                    "feature_key":feature_key,"item_or_option":name,
                    "description":row.get("description"),"affected_entity":row.get("affected_entity"),
                    "acquisition_or_access":row.get("acquisition_or_access"),
                    "visual_or_functional_effect":row.get("visual_or_functional_effect"),
                    "date_or_version":row.get("date_or_version"),"source_class":row.get("source_class"),
                    "source_url":row.get("source_url"),"verification_status":row.get("verification_status"),
                    "notes":row.get("notes"),"classification":"historical_feature_description_not_runtime_flag"
                }
                status=confidence if confidence in {"confirmed","corroborated","provisional","disputed"} else "provisional"
                cur.execute(
                    """INSERT INTO rc2.config_parameter_definitions
                       (namespace_id,parameter_key,display_name,description,value_type,default_value,
                        validation_rules,allowed_scopes,is_sensitive,requires_restart,parameter_status)
                       VALUES (%s,%s,%s,%s,'json',NULL,%s::jsonb,ARRAY['historical']::text[],false,false,'active')
                       ON CONFLICT(namespace_id,parameter_key) DO UPDATE SET
                         display_name=EXCLUDED.display_name,description=EXCLUDED.description,
                         value_type='json',validation_rules=EXCLUDED.validation_rules
                       RETURNING id""",
                    (namespace_id,feature_key,name,row.get("description"),json.dumps(metadata,ensure_ascii=False)))
                parameter_id=cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.config_values(config_set_version_id,parameter_definition_id,value_json,value_source,notes)
                       VALUES (%s,%s,%s::jsonb,'explicit',%s)
                       ON CONFLICT(config_set_version_id,parameter_definition_id) DO UPDATE SET
                         value_json=EXCLUDED.value_json,value_source='explicit',notes=EXCLUDED.notes
                       RETURNING id""",
                    (set_version_id,parameter_id,json.dumps(metadata,ensure_ascii=False),
                     f"Historical feature row {record_id}; confidence {status}; not a runtime toggle."))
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
            if (definitions,values,links)!=(22,22,44):
                raise RuntimeError(f"avatar_feature_reconciliation_failed:{definitions}:{values}:{links}")
            summary={"source_file":RELATIVE,"source_rows":22,"parameter_definitions":22,
                     "config_values":22,"evidence_links":44,"config_set_status":"frozen",
                     "config_version_status":"draft","runtime_flags_created":False,
                     "complete_clothing_inventory":False}
            cur.execute(
                """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
                   validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
            reconciliation_key="phase5-avatar-features:"+checksum
            cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
            if not cur.fetchone():
                cur.execute(
                    """INSERT INTO rc2.data_reconciliation_runs
                       (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
                       VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
                    (batch_id,reconciliation_key,json.dumps({"csv_rows":22}),
                     json.dumps({"parameter_definitions":22,"config_values":22,"evidence_links":44}),
                     json.dumps({"missing":0,"duplicates":0})))
        conn.commit()
    print("PHASE5_AVATAR_FEATURES_PASS definitions=22 values=22 evidence_links=44 reconciliation=passed")
if __name__=="__main__":main()
