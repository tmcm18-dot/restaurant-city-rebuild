#!/usr/bin/env python3
"""Promote employee/energy key-value research as a read-only draft config set."""
from __future__ import annotations
import csv
import hashlib
import json
import os
import re
from collections import Counter
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
RELATIVE="database/mechanics/employees_energy_historical.csv"

def parse_value(raw):
    value=(raw or "").strip()
    if value.lower() in {"true","false"}:return "boolean",value.lower()=="true"
    if re.fullmatch(r"-?\d+",value):return "integer",int(value)
    if re.fullmatch(r"-?\d+\.\d+",value):return "decimal",float(value)
    return "string",value

def main():
    path=ROOT/RELATIVE
    raw_bytes=path.read_bytes()
    checksum=hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=34:raise RuntimeError(f"expected_34_employee_energy_rows_got_{len(rows)}")
    field_counts=Counter((row.get("system",""),row.get("field","")) for row in rows)
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            version=cur.fetchone()
            if not version:raise RuntimeError("unknown_historical_build_version_missing")
            version_id=version[0]
            cur.execute(
                """INSERT INTO rc2.config_namespaces(namespace_key,display_name,description,namespace_status)
                   VALUES ('employee_energy','Employee and energy historical parameters',
                           'Evidence-backed historical employee hiring, role and energy parameters. Read-only until reconciled.',
                           'read_only')
                   ON CONFLICT(namespace_key) DO UPDATE SET description=EXCLUDED.description,namespace_status='read_only'
                   RETURNING id""")
            namespace_id=cur.fetchone()[0]
            cur.execute(
                """INSERT INTO rc2.config_sets(namespace_id,config_set_key,display_name,description,config_set_status)
                   VALUES (%s,'historical_employee_energy','Historical employee and energy parameters',
                           'Unpublished historical parameter collection; not used as live gameplay defaults.','frozen')
                   ON CONFLICT(namespace_id,config_set_key) DO UPDATE SET
                     description=EXCLUDED.description,config_set_status='frozen' RETURNING id""",
                (namespace_id,))
            set_id=cur.fetchone()[0]
            cur.execute(
                """SELECT id FROM rc2.config_set_versions
                   WHERE config_set_id=%s AND version_number=1""",(set_id,))
            found_version=cur.fetchone()
            if found_version:
                set_version_id=found_version[0]
                cur.execute(
                    """UPDATE rc2.config_set_versions SET game_version_id=%s,version_status='draft',
                       change_summary=%s,content_hash=%s,validated_at=NULL,approved_by_player_id=NULL,
                       approved_at=NULL,published_at=NULL WHERE id=%s""",
                    (version_id,"Evidence-preserving import; not a live balance config.",checksum,set_version_id))
            else:
                cur.execute(
                    """INSERT INTO rc2.config_set_versions
                       (config_set_id,version_number,game_version_id,environment_key,platform_key,region_key,
                        version_status,change_summary,content_hash)
                       VALUES (%s,1,%s,'historical','all','all','draft',
                               'Evidence-preserving import; not a live balance config.',%s) RETURNING id""",
                    (set_id,version_id,checksum))
                set_version_id=cur.fetchone()[0]
            batch_key=f"phase5-employee-energy:{checksum}"
            cur.execute("SELECT id FROM rc2.data_import_batches WHERE batch_key=%s",(batch_key,))
            found_batch=cur.fetchone()
            if found_batch:
                batch_id=found_batch[0]
                cur.execute("UPDATE rc2.data_import_batches SET import_status='importing',completed_at=NULL WHERE id=%s",(batch_id,))
            else:
                cur.execute(
                    """INSERT INTO rc2.data_import_batches
                       (batch_key,source_description,source_format,source_checksum,target_version,
                        import_status,rights_status)
                       VALUES (%s,%s,'csv',%s,'unknown-historical-build','importing','not_applicable')
                       RETURNING id""",
                    (batch_key,"Employee hiring, roles and energy historical parameters",checksum))
                batch_id=cur.fetchone()[0]
            definitions=values=links=0
            for row_number,row in enumerate(rows,start=2):
                record_id=(row.get("record_id") or "").strip()
                system=(row.get("system") or "").strip()
                field=(row.get("field") or "").strip()
                if not record_id or not field:raise RuntimeError(f"missing_parameter_identity_row_{row_number}")
                base_key=re.sub(r"[^a-z0-9]+","_",f"{system}_{field}".lower()).strip("_")
                parameter_key=base_key if field_counts[(system,field)]==1 else base_key+"_"+record_id.lower()
                value_type,parsed_value=parse_value(row.get("value"))
                locator=f"{RELATIVE}#row={row_number}"
                cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
                evidence=cur.fetchone()
                if not evidence:raise RuntimeError(f"evidence_missing_for_{locator}")
                evidence_id,confidence=evidence
                status=confidence if confidence in {"confirmed","corroborated","provisional","disputed"} else "provisional"
                metadata={
                    "record_id":record_id,"system":system,"field":field,"unit":row.get("unit"),
                    "version_scope":row.get("version_scope"),"source_type":row.get("source_type"),
                    "source_url":row.get("source_url"),"verification_status":row.get("verification_status"),
                    "notes":row.get("notes"),"classification":"historical_value_not_live_default"
                }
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
                    (set_version_id,parameter_id,json.dumps(parsed_value,ensure_ascii=False),
                     f"Raw value {row.get('value')} {row.get('unit')}; version scope {row.get('version_scope')}."))
                config_value_id=cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'config_parameter_definition',%s,'supports') ON CONFLICT DO NOTHING""",
                    (evidence_id,parameter_id))
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'config_value',%s,'supports') ON CONFLICT DO NOTHING""",
                    (evidence_id,config_value_id))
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
                    (batch_id,record_id,locator,row_hash,str(config_value_id),json.dumps(metadata,ensure_ascii=False)))
                definitions+=1;values+=1;links+=2
            cur.execute("SELECT count(*) FROM rc2.config_parameter_definitions WHERE namespace_id=%s",(namespace_id,))
            target_definitions=cur.fetchone()[0]
            cur.execute("SELECT count(*) FROM rc2.config_values WHERE config_set_version_id=%s",(set_version_id,))
            target_values=cur.fetchone()[0]
            if (definitions,values,links,target_definitions,target_values)!=(34,34,68,34,34):
                raise RuntimeError(f"employee_energy_reconciliation_failed:{definitions}:{values}:{links}:{target_definitions}:{target_values}")
            summary={"source_file":RELATIVE,"source_rows":34,"parameter_definitions":34,
                     "config_values":34,"evidence_links":68,"config_set_status":"frozen",
                     "config_version_status":"draft","live_publication":False,
                     "conflicting_duplicate_fields_preserved":1}
            cur.execute(
                """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
                   validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
            reconciliation_key="phase5-employee-energy:"+checksum
            cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
            if not cur.fetchone():
                cur.execute(
                    """INSERT INTO rc2.data_reconciliation_runs
                       (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
                       VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
                    (batch_id,reconciliation_key,json.dumps({"csv_rows":34}),
                     json.dumps({"parameter_definitions":34,"config_values":34,"evidence_links":68}),
                     json.dumps({"missing":0,"duplicates":0,"contradictory_values_preserved":1})))
        conn.commit()
    print("PHASE5_EMPLOYEE_ENERGY_PASS definitions=34 values=34 evidence_links=68 reconciliation=passed")
if __name__=="__main__":main()
