#!/usr/bin/env python3
"""Promote every non-seed staged CSV row into the rc2 evidence register."""
from __future__ import annotations
import json
import os
import sys
import psycopg

SEED_FILES = {
    "database/seeds/recipes_master.csv",
    "database/seeds/ingredients_master.csv",
    "database/seeds/recipe_ingredients_master.csv",
}

def first_value(row, keys):
    for key in keys:
        value = row.get(key)
        if value is not None and str(value).strip():
            return str(value).strip()
    return ""

def main():
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute(
                """SELECT source_path, source_row_number, raw_data
                   FROM rc2.import_rows
                   WHERE batch_id = (SELECT max(id) FROM rc2.import_batches)
                   ORDER BY source_path, source_row_number"""
            )
            rows = cur.fetchall()
            source_cache = {}
            inserted = 0
            skipped = 0
            for path, row_number, raw in rows:
                if path in SEED_FILES:
                    skipped += 1
                    continue
                if isinstance(raw, str):
                    raw = json.loads(raw)
                url_value = first_value(raw, ["source_url", "source_urls", "url", "source_ref"])
                urls = [u.strip() for u in url_value.split(";") if u.strip().startswith("http")]
                url = urls[0] if urls else None
                source_label = first_value(raw, [
                    "source_name", "source_class", "source_type", "source_id",
                    "source_ref", "publisher"
                ]) or path.rsplit("/", 1)[-1]
                source_key = (source_label, url)
                if source_key not in source_cache:
                    raw_type = first_value(raw, ["source_class", "source_type"]).lower()
                    if "official" in raw_type:
                        source_type, reliability = "official_announcement", "primary"
                    elif "binary" in raw_type:
                        source_type, reliability = "binary_asset", "unknown"
                    elif "code" in raw_type:
                        source_type, reliability = "client_code", "unknown"
                    elif "screenshot" in raw_type:
                        source_type, reliability = "screenshot", "unknown"
                    elif "forum" in raw_type or "comment" in raw_type:
                        source_type, reliability = "forum", "community_unverified"
                    elif "wiki" in raw_type or "community" in raw_type:
                        source_type, reliability = "wiki", "community_unverified"
                    elif "guide" in raw_type or "secondary" in raw_type:
                        source_type, reliability = "guide", "secondary"
                    else:
                        source_type, reliability = "other", "unknown"
                    cur.execute(
                        """SELECT id FROM rc2.sources
                           WHERE title=%s AND url IS NOT DISTINCT FROM %s
                           ORDER BY id LIMIT 1""",
                        (source_label, url)
                    )
                    found = cur.fetchone()
                    if found:
                        source_id = found[0]
                    else:
                        cur.execute(
                            """INSERT INTO rc2.sources
                               (title,url,publisher,source_type,reliability,notes)
                               VALUES (%s,%s,%s,%s,%s,%s) RETURNING id""",
                            (source_label,url,source_label,source_type,reliability,
                             f"Imported from {path}; original row retained in rc2.import_rows.")
                        )
                        source_id = cur.fetchone()[0]
                    source_cache[source_key] = source_id
                source_id = source_cache[source_key]
                locator = f"{path}#row={row_number}"
                cur.execute(
                    "SELECT id FROM rc2.evidence_records WHERE source_id=%s AND locator=%s LIMIT 1",
                    (source_id, locator)
                )
                if cur.fetchone():
                    continue
                status = first_value(raw, ["verification_status", "evidence_status"]).lower()
                if status == "disputed":
                    confidence = "disputed"
                elif status in {"confirmed", "official_primary"} and source_label.lower().startswith("official"):
                    confidence = "confirmed"
                elif status in {"corroborated", "corroborated_individual", "confirmed_core_details"}:
                    confidence = "corroborated"
                else:
                    confidence = "provisional"
                label = first_value(raw, [
                    "event_name", "item_name", "station", "display_name", "name",
                    "system", "field", "rule_key", "record_id", "event_id", "item_id"
                ]) or f"row {row_number}"
                claim = f"Historical research row from {path}: {label}. Raw source row retained in staging."
                notes = json.dumps({
                    "source_path": path,
                    "source_row_number": row_number,
                    "source_status": status or None,
                    "source_urls": urls,
                    "raw_data": raw
                }, ensure_ascii=False, sort_keys=True)
                cur.execute(
                    """INSERT INTO rc2.evidence_records
                       (source_id,locator,evidence_kind,claim,confidence,notes)
                       VALUES (%s,%s,'text',%s,%s,%s)""",
                    (source_id,locator,claim,confidence,notes)
                )
                inserted += 1
        conn.commit()
    print(f"PHASE3_EVIDENCE_REGISTER_PASS inserted={inserted} skipped_seed_rows={skipped} total_staged_rows={len(rows)}")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"PHASE3_EVIDENCE_REGISTER_FAIL: {exc}", file=sys.stderr)
        raise
