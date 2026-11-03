#!/usr/bin/env python3
"""Load historical CSV files into rc2 raw staging without canonical promotion."""
from __future__ import annotations
import argparse
import csv
import hashlib
import io
import json
import os
from pathlib import Path
import sys

import psycopg

FILES = [
    "database/construction/construction_placement_rules_historical.csv",
    "database/construction/interior_dimensions_historical.csv",
    "database/construction/outdoor_expansions_historical.csv",
    "database/audio/audio_music_interface_historical.csv",
    "database/communication/communication_mail_notifications_historical.csv",
    "database/events/events_promotions_historical.csv",
    "database/identity/avatar_personalization_historical.csv",
    "database/items/item_catalog_historical.csv",
    "database/mechanics/customers_service_popularity_historical.csv",
    "database/mechanics/economy_gp_offline_historical.csv",
    "database/mechanics/employees_energy_historical.csv",
    "database/mechanics/maintenance_repairs_historical.csv",
    "database/mechanics/food_quiz_gourmet_king_historical.csv",
    "database/mechanics/gardens_ingredients_historical.csv",
    "database/media/photo_capture_historical.csv",
    "database/progression/player_awards_challenges_historical.csv",
    "database/recipes/catalog_coverage.csv",
    "database/recipes/dessert_recipes_historical.csv",
    "database/recipes/dish_levels.csv",
    "database/recipes/drink_recipes_historical.csv",
    "database/recipes/ingredients.csv",
    "database/recipes/main_recipes_historical.csv",
    "database/recipes/recipe_ingredients.csv",
    "database/recipes/recipes.csv",
    "database/recipes/smoothie_station.csv",
    "database/recipes/special_access_events.csv",
    "database/recipes/starter_recipes_historical.csv",
    "database/seeds/assets.csv",
    "database/seeds/ingredients_master.csv",
    "database/seeds/initial-research.csv",
    "database/seeds/mechanics.csv",
    "database/seeds/recipe_ingredients_master.csv",
    "database/seeds/recipes_master.csv",
    "database/social/social_multiplayer_historical.csv",
    "database/stations/special_stations_unlocks_historical.csv",
    "database/items/special_stations_historical.csv",
    "database/items/item_functional_effects_historical.csv",
    "database/recipes/recipe_mastery_progression_historical.csv",
]

def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def read_csv(path: Path):
    raw = path.read_bytes()
    text = raw.decode("utf-8-sig")
    reader = csv.DictReader(io.StringIO(text, newline=""), skipinitialspace=True)
    if not reader.fieldnames:
        raise ValueError(f"{path}: missing header")
    if len(set(reader.fieldnames)) != len(reader.fieldnames):
        raise ValueError(f"{path}: duplicate column names")
    rows = []
    for line_no, row in enumerate(reader, start=2):
        if None in row:
            raise ValueError(f"{path}:{line_no}: more values than header columns")
        if all(v is None or v == "" for v in row.values()):
            continue
        rows.append((line_no, row))
    return raw, reader.fieldnames, rows

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", default=".")
    parser.add_argument("--commit", default=os.getenv("GITHUB_SHA", "local"))
    parser.add_argument("--batch-key", default=None)
    args = parser.parse_args()
    root = Path(args.root)
    batch_key = args.batch_key or f"phase3-{args.commit[:12]}"
    parsed = []
    for rel in FILES:
        path = root / rel
        if not path.is_file():
            raise FileNotFoundError(f"required source missing: {rel}")
        raw, header, rows = read_csv(path)
        parsed.append((rel, raw, header, rows))
    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute(
                """INSERT INTO rc2.import_batches
                   (batch_key, importer_version, source_commit, expected_files, manifest)
                   VALUES (%s, %s, %s, %s, %s::jsonb)
                   ON CONFLICT (batch_key) DO UPDATE SET
                     importer_version=EXCLUDED.importer_version,
                     source_commit=EXCLUDED.source_commit,
                     expected_files=EXCLUDED.expected_files
                   RETURNING id""",
                (batch_key, "1.0.0", args.commit, len(parsed),
                 json.dumps({"source_files": [x[0] for x in parsed]})),
            )
            batch_id = cur.fetchone()[0]
            total_rows = 0
            for rel, raw, header, rows in parsed:
                cur.execute(
                    """INSERT INTO rc2.import_sources
                       (batch_id, source_path, source_sha256, source_bytes, row_count, header)
                       VALUES (%s,%s,%s,%s,%s,%s::jsonb)
                       ON CONFLICT (batch_id, source_path) DO UPDATE SET
                         source_sha256=EXCLUDED.source_sha256,
                         source_bytes=EXCLUDED.source_bytes,
                         row_count=EXCLUDED.row_count,
                         header=EXCLUDED.header
                       RETURNING id""",
                    (batch_id, rel, digest(raw), len(raw), len(rows), json.dumps(header)),
                )
                source_id = cur.fetchone()[0]
                for line_no, row in rows:
                    encoded = json.dumps(row, ensure_ascii=False, sort_keys=True)
                    cur.execute(
                        """INSERT INTO rc2.import_rows
                           (batch_id, import_source_id, source_path, source_row_number,
                            row_sha256, raw_data, validation_status)
                           VALUES (%s,%s,%s,%s,%s,%s::jsonb,'staged')
                           ON CONFLICT (batch_id, source_path, source_row_number)
                           DO UPDATE SET import_source_id=EXCLUDED.import_source_id,
                             row_sha256=EXCLUDED.row_sha256, raw_data=EXCLUDED.raw_data,
                             validation_status='staged', validation_messages='[]'::jsonb""",
                        (batch_id, source_id, rel, line_no, digest(encoded.encode("utf-8")), encoded),
                    )
                total_rows += len(rows)
            cur.execute(
                """UPDATE rc2.import_batches SET
                     imported_files=%s, imported_rows=%s, error_count=0,
                     batch_status='validated', completed_at=now()
                   WHERE id=%s""",
                (len(parsed), total_rows, batch_id),
            )
        conn.commit()
    print(f"PHASE3_STAGING_PASS files={len(parsed)} rows={sum(len(x[3]) for x in parsed)} batch={batch_key}")
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"PHASE3_STAGING_FAIL: {exc}", file=sys.stderr)
        raise
