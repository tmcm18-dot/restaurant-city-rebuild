#!/usr/bin/env python3
"""Promote the historical item catalogue into versioned canonical rc2 entities."""
from __future__ import annotations
import csv
import hashlib
import json
import os
from pathlib import Path
import psycopg

ROOT = Path(__file__).resolve().parents[1]
RELATIVE = "database/items/item_catalog_historical.csv"
SOURCE_PATH = RELATIVE

def item_family(row):
    cls = (row.get("item_class") or "").lower()
    slot = (row.get("placement_or_slot") or "").lower()
    if "decoration" in cls or slot in {"outdoor_tree", "outdoor_banner", "outdoor_sign"}:
        return "decoration"
    if "station" in cls or "arcade" in cls or "income" in cls or slot in {
        "indoor_kitchen", "indoor_drinks", "indoor_sink", "indoor_toilet",
        "indoor_arcade", "lounge_bar"
    }:
        return "appliance"
    if any(token in slot for token in ("chair", "counter", "shelf", "table", "seating",
                                        "pillar", "walkway", "floor", "toilet", "sink")):
        return "furniture"
    if any(token in slot for token in ("door", "roof", "wall", "window", "fence", "entrance")):
        return "building"
    return "other"

def verification_status(confidence):
    value = (confidence or "").lower()
    if value == "confirmed":
        return "confirmed"
    if value == "corroborated":
        return "corroborated"
    if value == "disputed":
        return "disputed"
    if value == "rejected":
        return "disputed"
    return "provisional"

def main():
    path = ROOT / RELATIVE
    raw_bytes = path.read_bytes()
    checksum = hashlib.sha256(raw_bytes).hexdigest()
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        rows = list(csv.DictReader(handle))
    if len(rows) != 219:
        raise RuntimeError(f"expected_219_item_rows_got_{len(rows)}")
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id FROM rc2.game_versions WHERE version_code='unknown-historical-build'")
            version = cur.fetchone()
            if not version:
                raise RuntimeError("unknown_historical_build_version_missing")
            version_id = version[0]
            batch_key = f"phase5-item-catalog:{checksum}"
            cur.execute("SELECT id FROM rc2.data_import_batches WHERE batch_key=%s", (batch_key,))
            found = cur.fetchone()
            if found:
                batch_id = found[0]
                cur.execute("UPDATE rc2.data_import_batches SET import_status='importing',completed_at=NULL WHERE id=%s",
                            (batch_id,))
            else:
                cur.execute(
                    """INSERT INTO rc2.data_import_batches
                       (batch_key,source_description,source_format,source_checksum,target_version,
                        import_status,rights_status)
                       VALUES (%s,%s,'csv',%s,'unknown-historical-build','importing','not_applicable')
                       RETURNING id""",
                    (batch_key, "Historical item catalogue canonical promotion", checksum))
                batch_id = cur.fetchone()[0]

            promoted = 0
            for row_number, row in enumerate(rows, start=2):
                source_id = (row.get("item_id") or "").strip()
                display_name = (row.get("item_name") or "").strip()
                if not source_id or not display_name:
                    raise RuntimeError(f"missing_item_identity_row_{row_number}")
                canonical_key = "RC-ITEM:" + source_id
                locator = f"{SOURCE_PATH}#row={row_number}"
                cur.execute(
                    "SELECT id,confidence FROM rc2.evidence_records WHERE locator=%s ORDER BY id LIMIT 1",
                    (locator,))
                evidence = cur.fetchone()
                if not evidence:
                    raise RuntimeError(f"evidence_missing_for_{locator}")
                evidence_id, confidence = evidence
                family = item_family(row)
                attributes = {
                    "source_item_id": source_id,
                    "source_item_class": row.get("item_class"),
                    "placement_or_slot": row.get("placement_or_slot"),
                    "documented_effect_or_description": row.get("documented_effect_or_description"),
                    "date_or_availability_window": row.get("date_or_availability_window"),
                    "acquisition_method": row.get("acquisition_method"),
                    "source_url": row.get("source_url"),
                    "source_type": row.get("source_type"),
                    "evidence_status": row.get("evidence_status"),
                    "notes": row.get("notes"),
                    "classification_method": "provisional_rule_mapping_v1"
                }
                cur.execute(
                    """INSERT INTO rc2.items(canonical_key,item_family)
                       VALUES (%s,%s)
                       ON CONFLICT(canonical_key) DO UPDATE SET item_family=EXCLUDED.item_family
                       RETURNING id""",
                    (canonical_key, family))
                item_id = cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.item_versions
                       (item_id,game_version_id,display_name,category,attributes,verification_status)
                       VALUES (%s,%s,%s,%s,%s::jsonb,%s)
                       ON CONFLICT(item_id,game_version_id) DO UPDATE SET
                         display_name=EXCLUDED.display_name,
                         category=EXCLUDED.category,
                         attributes=EXCLUDED.attributes,
                         verification_status=EXCLUDED.verification_status
                       RETURNING id""",
                    (item_id, version_id, display_name, row.get("placement_or_slot"),
                     json.dumps(attributes, ensure_ascii=False), verification_status(confidence)))
                item_version_id = cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'item',%s,'supports') ON CONFLICT DO NOTHING""",
                    (evidence_id, item_id))
                cur.execute(
                    """INSERT INTO rc2.evidence_links(evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'item_version',%s,'supports') ON CONFLICT DO NOTHING""",
                    (evidence_id, item_version_id))
                row_hash = hashlib.sha256(json.dumps(row, sort_keys=True, ensure_ascii=False).encode()).hexdigest()
                cur.execute(
                    """INSERT INTO rc2.data_import_records
                       (batch_id,source_record_key,source_locator,source_record_hash,target_entity,
                        target_record_key,record_status,transformed_preview,imported_at)
                       VALUES (%s,%s,%s,%s,'item_version',%s,'imported',%s::jsonb,now())
                       ON CONFLICT(batch_id,source_record_key) DO UPDATE SET
                         source_locator=EXCLUDED.source_locator,
                         source_record_hash=EXCLUDED.source_record_hash,
                         target_record_key=EXCLUDED.target_record_key,
                         record_status='imported',
                         transformed_preview=EXCLUDED.transformed_preview,
                         imported_at=now()""",
                    (batch_id, source_id, locator, row_hash, str(item_version_id),
                     json.dumps(attributes, ensure_ascii=False)))
                promoted += 1

            cur.execute(
                """SELECT count(*) FROM rc2.item_versions
                   WHERE game_version_id=%s""", (version_id,))
            target_versions = cur.fetchone()[0]
            cur.execute(
                """SELECT count(*) FROM rc2.evidence_links el
                   JOIN rc2.item_versions iv ON el.entity_type='item_version' AND el.entity_id=iv.id
                   WHERE iv.game_version_id=%s""", (version_id,))
            linked_versions = cur.fetchone()[0]
            if target_versions != 219 or linked_versions != 219 or promoted != 219:
                raise RuntimeError(f"item_catalog_reconciliation_failed:{promoted}:{target_versions}:{linked_versions}")
            summary = {
                "source_file": RELATIVE, "source_rows": 219, "canonical_items": 219,
                "item_versions": 219, "evidence_item_links": 219,
                "version_scope": "unknown-historical-build",
                "classification": "provisional_rule_mapping_v1",
                "unrecovered_fields": ["price_coins", "price_premium", "unlock_level",
                                       "footprint_x", "footprint_y", "rotation_supported"]
            }
            cur.execute(
                """UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),
                   validated_at=now(),import_summary=%s::jsonb WHERE id=%s""",
                (json.dumps(summary), batch_id))
            reconciliation_key = "phase5-item-catalog:" + checksum
            cur.execute("SELECT id FROM rc2.data_reconciliation_runs WHERE reconciliation_key=%s",
                        (reconciliation_key,))
            if not cur.fetchone():
                cur.execute(
                    """INSERT INTO rc2.data_reconciliation_runs
                       (import_batch_id,reconciliation_key,reconciliation_status,
                        source_totals,target_totals,discrepancy_summary)
                       VALUES (%s,%s,'passed',%s::jsonb,%s::jsonb,%s::jsonb)""",
                    (batch_id, reconciliation_key,
                     json.dumps({"csv_rows": 219}),
                     json.dumps({"items": 219, "item_versions": 219, "evidence_item_links": 219}),
                     json.dumps({"missing": 0, "duplicates": 0})))
        conn.commit()
    print("PHASE5_ITEM_CATALOG_PASS items=219 versions=219 evidence_links=219 reconciliation=passed")

if __name__ == "__main__":
    main()
