import {createHash} from "node:crypto";
import {readFile} from "node:fs/promises";
import {resolve,relative} from "node:path";
import pg from "pg";

const {Pool}=pg;
export const PHASE5_CSV_FILES=[
  "database/items/item_catalog_historical.csv",
  "database/identity/avatar_personalization_historical.csv",
  "database/communication/communication_mail_notifications_historical.csv",
  "database/mechanics/customers_service_popularity_historical.csv",
  "database/mechanics/economy_gp_offline_historical.csv",
  "database/mechanics/employees_energy_historical.csv",
  "database/mechanics/food_quiz_gourmet_king_historical.csv",
  "database/mechanics/gardens_ingredients_historical.csv",
  "database/progression/player_awards_challenges_historical.csv",
  "database/social/social_multiplayer_historical.csv",
  "database/construction/construction_placement_rules_historical.csv",
  "database/construction/interior_dimensions_historical.csv",
  "database/construction/outdoor_expansions_historical.csv",
  "database/events/events_promotions_historical.csv",
  "database/stations/special_stations_unlocks_historical.csv"
];

export function parseCsv(input) {
  const rows=[];let row=[],field="",quoted=false;
  for(let i=0;i<input.length;i++){
    const char=input[i];
    if(quoted){
      if(char==='"'&&input[i+1]==='"'){field+='"';i++;}
      else if(char==='"') quoted=false;
      else field+=char;
    }else if(char==='"'&&field.length===0) quoted=true;
    else if(char===","){row.push(field);field="";}
    else if(char==="\n"){row.push(field);rows.push(row);row=[];field="";}
    else if(char!=="\r") field+=char;
  }
  if(quoted) throw new Error("csv_unclosed_quote");
  if(field.length||row.length){row.push(field);rows.push(row);}
  const nonempty=rows.filter((item)=>item.some((value)=>value!==""));
  if(!nonempty.length) return {headers:[],records:[]};
  const headers=nonempty[0].map((value)=>value.trim().replace(/^\uFEFF/,""));
  if(new Set(headers).size!==headers.length) throw new Error("csv_duplicate_headers");
  const records=nonempty.slice(1).map((values,index)=>{
    if(values.length!==headers.length) throw new Error("csv_column_count_mismatch_row_"+(index+2));
    return Object.fromEntries(headers.map((header,column)=>[header,values[column]]));
  });
  return {headers,records};
}
const hash=value=>createHash("sha256").update(value).digest("hex");
function firstValue(row,keys){for(const key of keys){const value=row[key];if(value!==undefined&&value!==null&&String(value).trim())return String(value).trim();}return "";}
function sourceType(value){
  const v=String(value).toLowerCase();
  if(v.includes("primary"))return "primary";
  if(v.includes("official"))return "official_announcement";
  if(v.includes("community")||v.includes("archive"))return "community_archive";
  if(v.includes("wiki"))return "wiki";
  if(v.includes("guide"))return "guide";
  if(v.includes("forum"))return "forum";
  if(v.includes("screenshot"))return "screenshot";
  return "other";
}
function reliability(type){
  if(type==="primary"||type==="official_announcement")return "primary";
  if(type==="community_archive")return "community_unverified";
  if(type==="wiki"||type==="guide"||type==="forum")return "secondary";
  return "unknown";
}
function confidence(row){
  const value=firstValue(row,["evidence_status","verification_status","confidence","status"]).toLowerCase();
  if(value.includes("confirm"))return "confirmed";
  if(value.includes("corrobor"))return "corroborated";
  if(value.includes("disput"))return "disputed";
  if(value.includes("reject"))return "rejected";
  return "provisional";
}
export async function importHistoricalCsvFiles(pool,{rootDir,files=PHASE5_CSV_FILES}={}) {
  if(!pool||!rootDir)throw new TypeError("pool_and_root_dir_required");
  const results=[];
  for(const file of files){
    const absolute=resolve(rootDir,file),content=await readFile(absolute,"utf8");
    const {records}=parseCsv(content),checksum=hash(content),batchKey="phase5:"+file+":"+checksum;
    const client=await pool.connect();
    try{
      await client.query("BEGIN");
      const existing=await client.query("SELECT id,import_status,import_summary FROM rc2.data_import_batches WHERE batch_key=$1",[batchKey]);
      if(existing.rowCount&&existing.rows[0].import_status==="completed"){
        await client.query("COMMIT");
        results.push({file,skipped:true,summary:existing.rows[0].import_summary});
        continue;
      }
      const batch=existing.rowCount?existing.rows[0]:(
        await client.query(
          "INSERT INTO rc2.data_import_batches(batch_key,source_description,source_format,source_checksum,target_version,import_status,rights_status) VALUES($1,$2,'csv',$3,'2009-2012','importing','not_applicable') RETURNING id",
          [batchKey,"Evidence-only historical dataset: "+file,checksum])).rows[0]);
      const batchId=batch.id;
      const sourceCache=new Map();
      let imported=0;
      for(let index=0;index<records.length;index++){
        const row=records[index],recordHash=hash(JSON.stringify(row)),recordKey=String(index+1)+":"+recordHash;
        const sourceUrl=firstValue(row,["source_url","source_urls"]).split(";")[0].trim()||null;
        const sourceClass=firstValue(row,["source_type","source_class","source_kind","source"]);
        const type=sourceType(sourceClass);
        const sourceCacheKey=sourceUrl??("no-url:"+sourceClass);
        let sourceId=sourceCache.get(sourceCacheKey);
        if(!sourceId){
          const title=firstValue(row,["source_title","source_name","source"])||relative(rootDir,absolute);
          const lookup=await client.query("SELECT id FROM rc2.sources WHERE url IS NOT DISTINCT FROM $1 AND title=$2 ORDER BY id LIMIT 1",[sourceUrl,title]);
          if(lookup.rowCount) sourceId=lookup.rows[0].id;
          else sourceId=(await client.query(
            "INSERT INTO rc2.sources(title,url,publisher,source_type,reliability,notes) VALUES($1,$2,$3,$4,$5,$6) RETURNING id",
            [title,sourceUrl,sourceClass||null,type,reliability(type),"Imported as evidence metadata from "+file])).rows[0].id;
          sourceCache.set(sourceCacheKey,sourceId);
        }
        const locator=firstValue(row,["record_id","item_id","event_id","recipe_id","feature_key","field"])||String(index+1);
        const claim=JSON.stringify(row);
        const evidence=(await client.query(
          "INSERT INTO rc2.evidence_records(source_id,locator,evidence_kind,claim,confidence,notes) VALUES($1,$2,'other',$3,$4,$5) RETURNING id",
          [sourceId,file+"#row="+(index+2),claim,confidence(row),"CSV record key: "+locator+"; source file: "+file])).rows[0];
        await client.query(
          "INSERT INTO rc2.data_import_records(batch_id,source_record_key,source_locator,source_record_hash,target_entity,target_record_key,record_status,transformed_preview,imported_at) VALUES($1,$2,$3,$4,'evidence_record',$5,'imported',$6::jsonb,now()) ON CONFLICT(batch_id,source_record_key) DO NOTHING",
          [batchId,recordKey,file+"#row="+(index+2),recordHash,String(evidence.id),claim]);
        imported++;
      }
      const summary={file,sourceRows:records.length,evidenceRecords:imported,sourceCount:sourceCache.size,
        mode:"evidence_ingestion_only",canonicalPromotion:"not_performed"};
      await client.query(
        "UPDATE rc2.data_import_batches SET import_status='completed',completed_at=now(),import_summary=$2::jsonb WHERE id=$1",
        [batchId,JSON.stringify(summary)]);
      await client.query("COMMIT");
      results.push({file,skipped:false,summary});
    }catch(error){await client.query("ROLLBACK");throw error;}
    finally{client.release();}
  }
  return results;
}
if(import.meta.url==="file://"+process.argv[1]){
  const databaseUrl=process.env.DATABASE_URL;
  if(!databaseUrl)throw new Error("DATABASE_URL_required");
  const rootDir=resolve(new URL("../../..",import.meta.url).pathname);
  const pool=new Pool({connectionString:databaseUrl,max:4});
  try{
    const results=await importHistoricalCsvFiles(pool,{rootDir});
    const totals=results.reduce((sum,item)=>({files:sum.files+1,rows:sum.rows+Number(item.summary?.sourceRows??0),
      imported:sum.imported+Number(item.summary?.evidenceRecords??0)}),{files:0,rows:0,imported:0});
    process.stdout.write(JSON.stringify({totals,results},null,2)+"\n");
  }finally{await pool.end();}
}
