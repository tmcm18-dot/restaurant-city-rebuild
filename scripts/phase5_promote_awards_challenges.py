#!/usr/bin/env python3
"""Promote achievement and challenge research rows into canonical rc2 progression records."""
from __future__ import annotations
import csv
import hashlib
import json
import os
from decimal import Decimal, InvalidOperation
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
RELATIVE="database/progression/player_awards_challenges_historical.csv"

def status(confidence):
    value=(confidence or "").lower()
    if value=="confirmed": return "confirmed"
    if value=="corroborated": return "corroborated"
    if value=="disputed" or value=="rejected": return "disputed"
    return "provisional"

def numeric_target(value):
    raw=(value or "").strip()
    if not raw:return None
    try:
        parsed=Decimal(raw)
        return str(parsed) if parsed>0 else None
    except InvalidOperation:
        return None

def main():
    path=ROOT/RELATIVE
    raw_bytes=path.read_bytes()
    checksum=hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=45:raise RuntimeError(f"expected_45_award_challenge_rows_got_{len(rows)}")
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            version=cur.fetchone()
            if not version:raise RuntimeError("unknown_historical_build_version_missing")
            version_id=version[0]
            batch_key=f"phase5-awards-challenges:{checksum}"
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
                    (batch_key,"Historical player achievements and challenge progression",checksum))
                batch_id=cur.fetchone()[0]
            achievements=missions=objectives=links=0
            for row_number,row in enumerate(rows,start=2):
                source_id=(row.get("record_id") or "").strip()
                name=(row.get("name") or "").strip()
                record_type=(row.get("record_type") or "").strip()
                if not source_id or not name:raise RuntimeError(f"missing_award_identity_row_{row_number}")
                locator=f"{RELATIVE}#row={row_number}"
                cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
                evidence=cur.fetchone()
                if not evidence:raise RuntimeError(f"evidence_missing_for_{locator}")
                evidence_id,confidence=evidence
                verified=status(confidence)
                attributes={
                    "source_record_id":source_id,"record_type":record_type,
                    "system":row.get("system"),"tier_or_stage":row.get("tier_or_stage"),
                    "condition_or_trigger":row.get("condition_or_trigger"),
                    "target_value":row.get("target_value"),"reward":row.get("reward"),
                    "observed_date":row.get("observed_date"),"source_class":row.get("source_class"),
                    "source_url":row.get("source_url"),"version_scope":row.get("version_scope"),
                    "evidence_status":row.get("verification_status"),"notes":row.get("notes")
                }
                row_hash=hashlib.sha256(json.dumps(row,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
                if record_type=="achievement":
                    key="RC-ACH:"+source_id
                    cur.execute(
                        """INSERT INTO rc2.achievement_definitions
                           (game_version_id,achievement_key,display_name,description,criteria,
                            verification_status,evidence_record_id)
                           VALUES (%s,%s,%s,%s,%s::jsonb,%s,%s)
                           ON CONFLICT(game_version_id,achievement_key) DO UPDATE SET
                             display_name=EXCLUDED.display_name,description=EXCLUDED.description,
                             criteria=EXCLUDED.criteria,verification_status=EXCLUDED.verification_status,
                             evidence_record_id=EXCLUDED.evidence_record_id
                           RETURNING id""",
                        (version_id,key,name,row.get("condition_or_trigger"),
                         json.dumps(attributes,ensure_ascii=False),verified,evidence_id))
                    target_id=cur.fetchone()[0]
                    cur.execute(
                        """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                           VALUES (%s,'achievement',%s,'supports') ON CONFLICT DO NOTHING""",
                        (evidence_id,target_id))
                    links+=1;achievements+=1
                    target_entity="achievement_definition"
                elif record_type=="challenge_or_progression":
                    key="RC-MISSION:"+source_id
                    description=json.dumps(attributes,ensure_ascii=False,sort_keys=True)
                    cur.execute(
                        """INSERT INTO rc2.mission_definitions(mission_key,mission_family,description)
                           VALUES (%s,'challenge',%s)
                           ON CONFLICT(mission_key) DO UPDATE SET description=EXCLUDED.description
                           RETURNING id""",(key,description))
                    definition_id=cur.fetchone()[0]
                    cur.execute(
                        """SELECT id FROM rc2.mission_versions
                           WHERE mission_definition_id=%s AND game_version_id=%s AND version_number=1""",
                        (definition_id,version_id))
                    found_version=cur.fetchone()
                    availability={"version_scope":row.get("version_scope"),
                                  "observed_date":row.get("observed_date"),
                                  "repeat_policy_note":"schema default is not a historical claim"}
                    eligibility={"condition_or_trigger":row.get("condition_or_trigger"),
                                 "system":row.get("system"),"source_record_id":source_id}
                    if found_version:
                        mission_version_id=found_version[0]
                        cur.execute(
                            """UPDATE rc2.mission_versions SET display_name=%s,description=%s,
                               availability_rules=%s::jsonb,eligibility_rules=%s::jsonb,
                               verification_status=%s,evidence_record_id=%s
                               WHERE id=%s RETURNING id""",
                            (name,description,json.dumps(availability),json.dumps(eligibility),
                             verified,evidence_id,mission_version_id))
                    else:
                        cur.execute(
                            """INSERT INTO rc2.mission_versions
                               (mission_definition_id,game_version_id,version_number,display_name,description,
                                availability_rules,eligibility_rules,publication_status,verification_status,evidence_record_id)
                               VALUES (%s,%s,1,%s,%s,%s::jsonb,%s::jsonb,'draft',%s,%s) RETURNING id""",
                            (definition_id,version_id,name,description,json.dumps(availability),
                             json.dumps(eligibility),verified,evidence_id))
                        mission_version_id=cur.fetchone()[0]
                    cur.execute(
                        """INSERT INTO rc2.mission_objectives
                           (mission_version_id,objective_key,display_name,description,objective_type,
                            target_value,objective_rules,sequence_order,is_required,verification_status,evidence_record_id)
                           VALUES (%s,%s,%s,%s,'other',%s,%s::jsonb,0,true,%s,%s)
                           ON CONFLICT(mission_version_id,objective_key) DO UPDATE SET
                             display_name=EXCLUDED.display_name,description=EXCLUDED.description,
                             target_value=EXCLUDED.target_value,objective_rules=EXCLUDED.objective_rules,
                             verification_status=EXCLUDED.verification_status,evidence_record_id=EXCLUDED.evidence_record_id
                           RETURNING id""",
                        (mission_version_id,source_id,name,row.get("condition_or_trigger"),
                         numeric_target(row.get("target_value")),json.dumps(attributes,ensure_ascii=False),
                         verified,evidence_id))
                    objective_id=cur.fetchone()[0]
                    cur.execute(
                        """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                           VALUES (%s,'mission_version',%s,'supports') ON CONFLICT DO NOTHING""",
                        (evidence_id,mission_version_id))
                    cur.execute(
                        """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                           VALUES (%s,'mission_objective',%s,'supports') ON CONFLICT DO NOTHING""",
                        (evidence_id,objective_id))
                    links+=2;missions+=1;objectives+=1
                    target_id=mission_version_id
                    target_entity="mission_version"
                else:
                    raise RuntimeError(f"unsupported_record_type_{record_type}_row_{row_number}")
                cur.execute(
                    """INSERT INTO rc2.data_import_records
                       (batch_id,source_record_key,source_locator,source_record_hash,target_entity,
                        target_record_key,record_status,transformed_preview,imported_at)
                       VALUES (%s,%s,%s,%s,%s,%s,'imported',%s::jsonb,now())
                       ON CONFLICT(batch_id,source_record_key) DO UPDATE SET
                         source_locator=EXCLUDED.source_locator,source_record_hash=EXCLUDED.source_record_hash,
                         target_entity=EXCLUDED.target_entity,target_record_key=EXCLUDED.target_record_key,
                         record_status='imported',transformed_preview=EXCLUDED.transformed_preview,imported_at=now()""",
                    (batch_id,source_id,locator,row_hash,target_entity,str(target_id),json.dumps(attributes,ensure_ascii=False)))
            if (achievements,missions,objectives,links)!=(33,12,12,57):
                raise RuntimeError(f"award_challenge_reconciliation_failed:{achievements}:{missions}:{objectives}:{links}")
            summary={"source_file":RELATIVE,"source_rows":45,"achievement_definitions":33,
                     "mission_definitions":12,"mission_versions":12,"mission_objectives":12,
                     "evidence_links":57,"version_scope":"unknown-historical-build",
                     "mission_publication_status":"draft"}
            cur.execute(
                """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
                   validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
            reconciliation_key="phase5-awards-challenges:"+checksum
            cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
            if not cur.fetchone():
                cur.execute(
                    """INSERT INTO rc2.data_reconciliation_runs
                       (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
                       VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
                    (batch_id,reconciliation_key,json.dumps({"csv_rows":45}),
                     json.dumps({"achievements":33,"missions":12,"mission_versions":12,
                                 "mission_objectives":12,"evidence_links":57}),
                     json.dumps({"missing":0,"duplicates":0})))
        conn.commit()
    print("PHASE5_AWARDS_CHALLENGES_PASS achievements=33 missions=12 objectives=12 evidence_links=57 reconciliation=passed")
if __name__=="__main__":main()
