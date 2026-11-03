#!/usr/bin/env python3
"""Promote the vetted Gamezebo seed catalog into versioned rc2 content tables."""
from __future__ import annotations
import argparse
import csv
import hashlib
import io
import json
import os
from pathlib import Path
import re
import sys
import psycopg

ROOT_FILES = {
    "recipes": "database/seeds/recipes_master.csv",
    "ingredients": "database/seeds/ingredients_master.csv",
    "relations": "database/seeds/recipe_ingredients_master.csv",
}

def read_rows(path: Path):
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        if not reader.fieldnames:
            raise ValueError(f"Missing CSV header: {path}")
        rows = list(reader)
    return rows

def key(value: str) -> str:
    value = value.strip().lower()
    value = re.sub(r"[^a-z0-9]+", "_", value).strip("_")
    if not value:
        raise ValueError("Cannot derive an empty canonical key")
    return value

def status(_value: str) -> str:
    # All current Gamezebo seed rows explicitly state unverified transcription.
    return "provisional"

def evidence(cur, source_id, locator, claim, notes):
    cur.execute(
        "SELECT id FROM rc2.evidence_records WHERE source_id=%s AND locator=%s LIMIT 1",
        (source_id, locator),
    )
    found = cur.fetchone()
    if found:
        return found[0]
    cur.execute(
        """INSERT INTO rc2.evidence_records
           (source_id, locator, evidence_kind, claim, confidence, notes)
           VALUES (%s,%s,'text',%s,'provisional',%s) RETURNING id""",
        (source_id, locator, claim, notes),
    )
    return cur.fetchone()[0]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".")
    args = ap.parse_args()
    root = Path(args.root)
    data = {k: read_rows(root / p) for k,p in ROOT_FILES.items()}
    recipes, ingredients, relations = data["recipes"], data["ingredients"], data["relations"]
    if (len(recipes), len(ingredients), len(relations)) != (77, 61, 222):
        raise ValueError(f"Unexpected seed counts: recipes={len(recipes)} ingredients={len(ingredients)} relations={len(relations)}")
    recipe_ids = {r["recipe_id"] for r in recipes}
    ingredient_ids = {r["ingredient_id"] for r in ingredients}
    for row in relations:
        if row["recipe_id"] not in recipe_ids or row["ingredient_id"] not in ingredient_ids:
            raise ValueError(f"Unresolved seed relation: {row}")
        if float(row["quantity"]) <= 0:
            raise ValueError(f"Non-positive recipe ingredient quantity: {row}")

    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        with conn.cursor() as cur:
            cur.execute(
                """INSERT INTO rc2.game_versions
                   (version_code, display_label, platform, evidence_status, notes)
                   VALUES ('unknown-historical-build','Historical build not identified',
                           'facebook_web','provisional',
                           'Technical import scope only; source CSV does not identify a specific build.')
                   ON CONFLICT (version_code) DO UPDATE SET
                     display_label=EXCLUDED.display_label,
                     evidence_status='provisional'
                   RETURNING id"""
            )
            version_id = cur.fetchone()[0]
            source_cache = {}
            def get_source(source_id, url):
                cache_key = (source_id, url)
                if cache_key in source_cache:
                    return source_cache[cache_key]
                cur.execute(
                    """SELECT id FROM rc2.sources
                       WHERE title=%s AND url=%s ORDER BY id LIMIT 1""",
                    (source_id, url),
                )
                row = cur.fetchone()
                if row:
                    sid = row[0]
                else:
                    cur.execute(
                        """INSERT INTO rc2.sources
                           (title,url,publisher,source_type,reliability,notes)
                           VALUES (%s,%s,'Gamezebo','guide','secondary',
                                   'Transcribed secondary guide; build/version unspecified.')
                           RETURNING id""",
                        (source_id, url),
                    )
                    sid = cur.fetchone()[0]
                source_cache[cache_key] = sid
                return sid

            recipe_map = {}
            for i, row in enumerate(recipes, start=2):
                canonical = key(row["normalized_name"])
                cur.execute(
                    """INSERT INTO rc2.recipes(canonical_key) VALUES (%s)
                       ON CONFLICT(canonical_key) DO UPDATE SET canonical_key=EXCLUDED.canonical_key
                       RETURNING id""", (canonical,)
                )
                recipe_id = cur.fetchone()[0]
                category = row["category"].strip().lower()
                if category not in {"starter","main","dessert","drink","smoothie","special","unknown"}:
                    category = "unknown"
                availability = row["availability_type"].strip().lower()
                availability_map = {
                    "standard_list":"standard",
                    "standard_list_special_availability_unconfirmed":"unknown",
                    "limited_event":"event",
                    "event":"event",
                    "promotion":"promotion",
                    "fan_freebie":"fan_freebie",
                    "gourmet_king":"gourmet_king",
                    "smoothie_station":"smoothie_station",
                }
                availability = availability_map.get(availability, "unknown")
                cur.execute(
                    """INSERT INTO rc2.recipe_versions
                       (recipe_id,game_version_id,display_name,category,
                        availability_type,verification_status,notes)
                       VALUES (%s,%s,%s,%s,%s,%s,%s)
                       ON CONFLICT(recipe_id,game_version_id) DO UPDATE SET
                         display_name=EXCLUDED.display_name,
                         category=EXCLUDED.category,
                         availability_type=EXCLUDED.availability_type,
                         verification_status='provisional',
                         notes=EXCLUDED.notes
                       RETURNING id""",
                    (recipe_id,version_id,row["source_name"],category,availability,
                     status(row["verification_status"]),
                     f"External research key {row['recipe_id']}; {row['source_version']}. {row['notes']}".strip()),
                )
                recipe_version_id = cur.fetchone()[0]
                recipe_map[row["recipe_id"]] = recipe_version_id
                source_id = get_source(row["source_id"], row["source_url"])
                ev_id = evidence(cur,source_id,f"{ROOT_FILES['recipes']}#row={i}",
                    f"Recipe catalog transcription: {row['source_name']}",
                    row["notes"])
                cur.execute(
                    """INSERT INTO rc2.evidence_links
                       (evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'recipe_version',%s,'supports')
                       ON CONFLICT DO NOTHING""",(ev_id,recipe_version_id)
                )

            ingredient_map = {}
            for i,row in enumerate(ingredients,start=2):
                canonical = key(row["normalized_name"])
                cur.execute(
                    """INSERT INTO rc2.ingredients(canonical_key) VALUES (%s)
                       ON CONFLICT(canonical_key) DO UPDATE SET canonical_key=EXCLUDED.canonical_key
                       RETURNING id""",(canonical,)
                )
                ingredient_id = cur.fetchone()[0]
                cur.execute(
                    """INSERT INTO rc2.ingredient_versions
                       (ingredient_id,game_version_id,display_name,verification_status,attributes)
                       VALUES (%s,%s,%s,'provisional',%s::jsonb)
                       ON CONFLICT(ingredient_id,game_version_id) DO UPDATE SET
                         display_name=EXCLUDED.display_name,
                         verification_status='provisional',
                         attributes=EXCLUDED.attributes
                       RETURNING id""",
                    (ingredient_id,version_id,row["source_name"],
                     json.dumps({"research_id":row["ingredient_id"],
                                 "first_known_period":row["first_known_period"],
                                 "notes":row["notes"]}))
                )
                ingredient_version_id = cur.fetchone()[0]
                ingredient_map[row["ingredient_id"]] = ingredient_version_id
                source_id = get_source(row["source_id"],row["source_url"])
                ev_id = evidence(cur,source_id,f"{ROOT_FILES['ingredients']}#row={i}",
                    f"Ingredient catalog transcription: {row['source_name']}",row["notes"])
                cur.execute(
                    """INSERT INTO rc2.evidence_links
                       (evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'ingredient_version',%s,'supports')
                       ON CONFLICT DO NOTHING""",(ev_id,ingredient_version_id)
                )

            for i,row in enumerate(relations,start=2):
                recipe_version_id=recipe_map[row["recipe_id"]]
                ingredient_version_id=ingredient_map[row["ingredient_id"]]
                cur.execute(
                    """INSERT INTO rc2.recipe_ingredients
                       (recipe_version_id,ingredient_version_id,quantity,requirement_type)
                       VALUES (%s,%s,%s,'learn')
                       ON CONFLICT(recipe_version_id,ingredient_version_id,requirement_type)
                       DO UPDATE SET quantity=EXCLUDED.quantity""",
                    (recipe_version_id,ingredient_version_id,row["quantity"])
                )
                source_id=get_source(row["source_id"],row["source_url"])
                ev_id=evidence(cur,source_id,f"{ROOT_FILES['relations']}#row={i}",
                    f"Recipe ingredient relation: {row['recipe_id']} / {row['ingredient_name_source']} x{row['quantity']}",
                    f"Original research status: {row['verification_status']}")
                cur.execute(
                    """INSERT INTO rc2.evidence_links
                       (evidence_record_id,entity_type,entity_id,relation)
                       VALUES (%s,'recipe_version',%s,'supports')
                       ON CONFLICT DO NOTHING""",(ev_id,recipe_version_id)
                )
            cur.execute(
                """SELECT
                    (SELECT count(*) FROM rc2.recipes),
                    (SELECT count(*) FROM rc2.recipe_versions WHERE game_version_id=%s),
                    (SELECT count(*) FROM rc2.ingredients),
                    (SELECT count(*) FROM rc2.ingredient_versions WHERE game_version_id=%s),
                    (SELECT count(*) FROM rc2.recipe_ingredients ri
                       JOIN rc2.recipe_versions rv ON rv.id = ri.recipe_version_id
                       WHERE rv.game_version_id=%s)""",
                (version_id,version_id,version_id)
            )
            counts=cur.fetchone()
            if counts[1] != 77 or counts[3] != 61 or counts[4] != 222:
                raise RuntimeError(f"Canonical seed verification failed: {counts}")
        conn.commit()
    print(f"PHASE3_CANONICAL_PROMOTION_PASS recipes={counts[1]} ingredients={counts[3]} recipe_ingredients={counts[4]} version=unknown-historical-build")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"PHASE3_PROMOTION_FAIL: {exc}",file=sys.stderr)
        raise
