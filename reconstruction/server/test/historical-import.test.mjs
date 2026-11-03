import test from "node:test";
import assert from "node:assert/strict";
import {Pool} from "pg";
import {resolve,dirname} from "node:path";
import {fileURLToPath} from "node:url";
import {parseCsv,PHASE5_CSV_FILES,importHistoricalCsvFiles} from "../src/historical-import.mjs";
const here=dirname(fileURLToPath(import.meta.url));

test("CSV parser preserves quoted commas, newlines and escaped quotes",()=>{
  const parsed=parseCsv('id,name,notes\r\n1,"Tea, hot","line one\nline two"\r\n2,"A ""quoted"" name",ok\r\n');
  assert.deepEqual(parsed.headers,["id","name","notes"]);
  assert.equal(parsed.records[0].name,"Tea, hot");
  assert.equal(parsed.records[0].notes,"line one\nline two");
  assert.equal(parsed.records[1].name,'A "quoted" name');
});
test("Phase 5 historical inventory is imported idempotently as traceable evidence rows",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  try{
    const batches=await pool.query(
      "SELECT count(*)::int AS batches,coalesce(sum((import_summary->>'sourceRows')::int),0)::int AS source_rows,coalesce(sum((import_summary->>'evidenceRecords')::int),0)::int AS evidence_rows FROM rc2.data_import_batches WHERE batch_key LIKE 'phase5:%' AND import_status='completed'");
    assert.equal(batches.rows[0].batches,PHASE5_CSV_FILES.length);
    assert.equal(batches.rows[0].source_rows,732);
    assert.equal(batches.rows[0].evidence_rows,732);
    const records=await pool.query(
      "SELECT count(*)::int AS imported FROM rc2.data_import_records r JOIN rc2.data_import_batches b ON b.id=r.batch_id WHERE b.batch_key LIKE 'phase5:%' AND r.record_status='imported' AND r.target_entity='evidence_record'");
    assert.equal(records.rows[0].imported,732);
    const replay=await importHistoricalCsvFiles(pool,{rootDir:resolve(here,"../../..")});
    assert.equal(replay.length,PHASE5_CSV_FILES.length);
    assert.ok(replay.every(item=>item.skipped===true));
    const missing=await pool.query(
      "SELECT count(*)::int AS missing FROM rc2.evidence_records e WHERE e.notes LIKE 'CSV record key:%' AND (e.claim IS NULL OR e.source_id IS NULL)");
    assert.equal(missing.rows[0].missing,0);
  }finally{await pool.end();}
});
