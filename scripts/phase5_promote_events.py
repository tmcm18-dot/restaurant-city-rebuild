#!/usr/bin/env python3
"""Promote event/promotion research rows into versioned rc2 event entities."""
from __future__ import annotations
import csv
import hashlib
import json
import os
from pathlib import Path
import psycopg

ROOT=Path(__file__).resolve().parents[1]
RELATIVE="database/events/events_promotions_historical.csv"

def verification_status(confidence):
    value=(confidence or "").lower()
    if value=="confirmed": return "confirmed"
    if value=="corroborated": return "corroborated"
    if value=="disputed" or value=="rejected": return "disputed"
    return "provisional"

def main():
    path=ROOT/RELATIVE
    raw_bytes=path.read_bytes()
    checksum=hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r",encoding="utf-8-sig",newline="") as handle:
        rows=list(csv.DictReader(handle))
    if len(rows)!=141:
        raise RuntimeError(f"expected_141_event_rows_got_{len(rows)}")
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            batch_key=f"phase5-event-catalog:{checksum}"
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
                    (batch_key,"Historical events and promotions canonical promotion",checksum))
                batch_id=cur.fetchone()[0]
            promoted=0
            for row_number,row in enumerate(rows,start=2):
                source_id=(row.get("event_id") or "").strip()
                display_name=(row.get("event_name") or "").strip()
                if not source_id or not display_name:
                    raise RuntimeError(f"missing_event_identity_row_{row_number}")
                canonical_key="RC-EVENT:"+source_id
                locator=f"{RELATIVE}#row={row_number}"
                cur.execute("SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",(locator,))
                evidence=cur.fetchone()
                if not evidence: raise RuntimeError(f"evidence_missing_for_{locator}")
                evidence_id,confidence=evidence
                attributes={
                    "source_event_id":source_id,
                    "event_type":row.get("event_type"),
                    "event_date_or_window":row.get("event_date_or_window"),
                    "content_or_reward":row.get("content_or_reward"),
                    "access_condition":row.get("access_condition"),
                    "availability_scope":row.get("availability_scope"),
                    "version_scope":row.get("version_scope"),
                    "source_url":row.get("source_url"),
                    "evidence_status":row.get("evidence_status"),
                    "notes":row.get("notes"),
                    "date_parse_policy":"raw_window_preserved; timestamps_left_null_without_explicit_timezone"
                }
                cur.execute(
                    """INSERT INTO rc2.events(canonical_key,display_name)
                       VALUES (%s,%s)
                       ON CONFLICT(canonical_key) DO UPDATE SET display_name=EXCLUDED.display_name
                       RETURNING id""",(canonical_key,display_name))
                event_id=cur.fetchone()[0]
                description=json.dumps(attributes,ensure_ascii=False,sort_keys=True)
                cur.execute(
                    """SELECT id FROM rc2.event_versions
                       WHERE event_id=%s AND game_version_id IS NULL ORDER BY id LIMIT 1""",(event_id,))
                found_version=cur.fetchone()
                status=verification_status(confidence)
                if found_version:
                    event_version_id=found_version[0]
                    cur.execute(
                        """UPDATE rc2.event_versions SET description=%s,verification_status=%s
                           WHERE id=%s RETURNING id""",(description,status,event_version_id))
                else:
                    cur.execute(
                        """INSERT INTO rc2.event_versions(event_id,game_version_id,starts_at,ends_at,description,verification_status)
                           VALUES (%s,NULL,NULL,NULL,%s,%s) RETURNING id""",(event_id,description,status))
                    event_version_id=cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'event',%s,'supports') ON CONFLICT DO NOTHING""",(evidence_id,event_id))
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'event_version',%s,'supports') ON CONFLICT DO NOTHING""",(evidence_id,event_version_id))
                row_hash=hashlib.sha256(json.dumps(row,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
                cur.execute(
                    """INSERT INTO rc2.data_import_records
                       (batch_id,source_record_key,source_locator,source_record_hash,target_entity,
                        target_record_key,record_status,transformed_preview,imported_at)
                       VALUES (%s,%s,%s,%s,'event_version',%s,'imported',%s::jsonb,now())
                       ON CONFLICT(batch_id,source_record_key) DO UPDATE SET
                         source_locator=EXCLUDED.source_locator,source_record_hash=EXCLUDED.source_record_hash,
                         target_record_key=EXCLUDED.target_record_key,record_status='imported',
                         transformed_preview=EXCLUDED.transformed_preview,imported_at=now()""",
                    (batch_id,source_id,locator,row_hash,str(event_version_id),json.dumps(attributes,ensure_ascii=False)))
                promoted+=1
            cur.execute("SELECT count(*) FROM rc2.events WHERE canonical_key LIKE 'RC-EVENT:%'")
            target_events=cur.fetchone()[0]
            cur.execute(
                """SELECT count(*) FROM rc2.event_versions ev
                   JOIN rc2.events e ON e.id=ev.event_id
                   WHERE e.canonical_key LIKE 'RC-EVENT:%' AND ev.game_version_id IS NULL""")
            target_versions=cur.fetchone()[0]
            cur.execute(
                """SELECT count(*) FROM rc2.evidence_links el
                   JOIN rc2.event_versions ev ON el.entity_type='event_version' AND el.entity_id=ev.id
                   JOIN rc2.events e ON e.id=ev.event_id
                   WHERE e.canonical_key LIKE 'RC-EVENT:%' AND el.relation='supports'""")
            linked=cur.fetchone()[0]
            if promoted!=141 or target_events!=141 or target_versions!=141 or linked!=141:
                raise RuntimeError(f"event_catalog_reconciliation_failed:{promoted}:{target_events}:{target_versions}:{linked}")
            summary={"source_file":RELATIVE,"source_rows":141,"canonical_events":141,
                     "event_versions":141,"evidence_event_links":141,
                     "date_policy":"raw date/window text retained; starts_at and ends_at remain NULL",
                     "game_version_id":None}
            cur.execute(
                """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
                   validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",(json.dumps(summary),batch_id))
            reconciliation_key="phase5-event-catalog:"+checksum
            cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",(reconciliation_key,))
            if not cur.fetchone():
                cur.execute(
                    """INSERT INTO rc2.data_reconciliation_runs
                       (import_batch_id,reconciliation_key,reconciliation_status,source_totals,target_totals,discrepancy_summary)
                       VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
                    (batch_id,reconciliation_key,json.dumps({"csv_rows":141}),
                     json.dumps({"events":141,"event_versions":141,"evidence_event_links":141}),
                     json.dumps({"missing":0,"duplicates":0,"date_inference":0})))
        conn.commit()
    print("PHASE5_EVENT_CATALOG_PASS events=141 versions=141 evidence_links=141 reconciliation=passed")
if __name__=="__main__":
    main()
