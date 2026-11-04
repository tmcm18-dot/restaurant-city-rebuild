import http from "node:http";
import {createHash,timingSafeEqual,randomUUID,randomBytes,scryptSync} from "node:crypto";
import pg from "pg";
import {
  createRestaurant,openRestaurant,closeRestaurant,placeFurniture,addIngredientStock,
  admitCustomer,admitCustomerGroup,seatCustomer,assignCustomerToAvailableTable,assignCustomerGroupToAvailableTable,configureRestaurantExit,
  hireEmployee,queueEmployeeTask,dispatchEmployeeTasks,setEmployeeDestination,
  createOrder,startPreparation,queuePreparation,advanceSimulation,serveOrder,settleCustomer
} from "../../core/src/engine.mjs";
const {Pool}=pg;
const MAX_BODY=64*1024;
const EVENT_TYPES={OPEN_RESTAURANT:"restaurant.opened",CLOSE_RESTAURANT:"restaurant.closed",
PLACE_FURNITURE:"furniture.placed",ADD_INGREDIENT_STOCK:"inventory.stock_adjusted",
ADMIT_CUSTOMER:"customer.arrived",SEAT_CUSTOMER:"customer.seated",CREATE_ORDER:"order.created",
START_PREPARATION:"order.preparation_started",ADVANCE_SIMULATION:"simulation.advanced",
SERVE_ORDER:"order.served",SETTLE_CUSTOMER:"customer.settled",
CONFIGURE_RESTAURANT_EXIT:"restaurant.exit_configured",ASSIGN_CUSTOMER_TO_TABLE:"customer.table_assigned",
ADMIT_CUSTOMER_GROUP:"customer.group_arrived",ASSIGN_CUSTOMER_GROUP_TO_TABLE:"customer.group_table_assigned",
HIRE_EMPLOYEE:"employee.hired",SET_EMPLOYEE_DESTINATION:"employee.destination_set",
QUEUE_EMPLOYEE_TASK:"employee.task_queued",DISPATCH_EMPLOYEE_TASKS:"employee.tasks_dispatched",QUEUE_PREPARATION:"order.queued_for_station"};
function send(res,status,payload){
 const body=JSON.stringify(payload);
 res.writeHead(status,{"content-type":"application/json; charset=utf-8","content-length":Buffer.byteLength(body),"cache-control":"no-store"});
 res.end(body);
}
function canonical(value){
 if(Array.isArray(value))return value.map(canonical);
 if(value&&typeof value==="object")return Object.fromEntries(Object.keys(value).sort().map(k=>[k,canonical(value[k])]));
 return value;
}
function digest(value){return createHash("sha256").update(JSON.stringify(canonical(value))).digest("hex");}
function authorized(req,token){
 const supplied=req.headers.authorization?.replace(/^Bearer\s+/i,"")??"";
 const a=Buffer.from(supplied),b=Buffer.from(token);
 return a.length===b.length&&timingSafeEqual(a,b);
}
async function readBody(req){
 let raw="";
 for await(const chunk of req){raw+=chunk;if(Buffer.byteLength(raw)>MAX_BODY)throw Object.assign(new Error("body_too_large"),{status:413});}
 if(!raw)return {};
 try{return JSON.parse(raw);}catch{throw Object.assign(new Error("invalid_json"),{status:400});}
}
function applyCommand(state,type,payload,commandId){
 switch(type){
 case "OPEN_RESTAURANT":return openRestaurant(state,commandId);
 case "CLOSE_RESTAURANT":return closeRestaurant(state,commandId);
 case "PLACE_FURNITURE":return placeFurniture(state,commandId,payload.item,payload.position);
 case "ADD_INGREDIENT_STOCK":return addIngredientStock(state,commandId,payload.ingredientKey,payload.quantity);
 case "ADMIT_CUSTOMER":return admitCustomer(state,commandId,payload.customer??{});
 case "ADMIT_CUSTOMER_GROUP":return admitCustomerGroup(state,commandId,payload.group??{});
 case "SEAT_CUSTOMER":return seatCustomer(state,commandId,payload.customerId,payload.seatKey);
 case "CONFIGURE_RESTAURANT_EXIT":return configureRestaurantExit(state,commandId,payload.point);
 case "ASSIGN_CUSTOMER_TO_TABLE":return assignCustomerToAvailableTable(state,commandId,payload.customerId);
 case "ASSIGN_CUSTOMER_GROUP_TO_TABLE":return assignCustomerGroupToAvailableTable(state,commandId,payload.groupId);
 case "HIRE_EMPLOYEE":return hireEmployee(state,commandId,payload.employee??{});
 case "SET_EMPLOYEE_DESTINATION":return setEmployeeDestination(state,commandId,payload.employeeId,payload.destination);
 case "QUEUE_EMPLOYEE_TASK":return queueEmployeeTask(state,commandId,payload.task??{});
 case "DISPATCH_EMPLOYEE_TASKS":return dispatchEmployeeTasks(state,commandId);
 case "CREATE_ORDER":return createOrder(state,commandId,payload.customerId,payload.recipe);
 case "START_PREPARATION":return startPreparation(state,commandId,payload.orderId);
 case "QUEUE_PREPARATION":return queuePreparation(state,commandId,payload.orderId);
 case "ADVANCE_SIMULATION":return advanceSimulation(state,commandId,payload.ticks??1);
 case "SERVE_ORDER":return serveOrder(state,commandId,payload.orderId);
 case "SETTLE_CUSTOMER":return settleCustomer(state,commandId,payload.customerId,payload.satisfaction??null);
 default:return {state,accepted:false,reason:"unsupported_command"};
 }
}

export function hashPassword(password, salt = randomBytes(16)) {
 if(typeof password!=="string"||password.length<12)throw new TypeError("password_must_be_at_least_12_characters");
 const saltBuffer=Buffer.isBuffer(salt)?salt:Buffer.from(salt,"hex");
 const derived=scryptSync(password,saltBuffer,64);
 return "scrypt$"+saltBuffer.toString("hex")+"$"+derived.toString("hex");
}
export function verifyPassword(password, encoded) {
 if(typeof password!=="string"||typeof encoded!=="string")return false;
 const [scheme,saltHex,hashHex]=encoded.split("$");
 if(scheme!=="scrypt"||!saltHex||!hashHex)return false;
 try {
  const expected=Buffer.from(hashHex,"hex"),actual=scryptSync(password,Buffer.from(saltHex,"hex"),expected.length);
  return expected.length===actual.length&&timingSafeEqual(expected,actual);
 } catch { return false; }
}
function parseCookies(header="") {
 return Object.fromEntries(header.split(";").map(part=>part.trim()).filter(Boolean).map(part=>{
  const index=part.indexOf("=");return index<0?[part,""]:[part.slice(0,index),decodeURIComponent(part.slice(index+1))];
 }));
}
function safeEqualText(a,b) {
 const left=Buffer.from(String(a??"")),right=Buffer.from(String(b??""));
 return left.length===right.length&&timingSafeEqual(left,right);
}
function hashText(value){return createHash("sha256").update(String(value)).digest("hex");}

export function resolveClientIp(req,trustedProxyIps=[]) {
 const remote=String(req.socket?.remoteAddress??"unknown");
 if(!trustedProxyIps.includes(remote))return remote;
 const forwarded=String(req.headers?.["x-real-ip"]??"").trim();
 return forwarded||remote;
}
function loginRateLimitKeys(req,username,trustedProxyIps=[]) {
 const ip=resolveClientIp(req,trustedProxyIps);
 return [
  {kind:"ip",key:hashText("login-ip:"+ip),limit:30},
  {kind:"username",key:hashText("login-username:"+String(username).trim().toLowerCase()),limit:8}
 ];
}
async function loginRateLimitBlocked(pool,req,username,trustedProxyIps=[]) {
 const keys=loginRateLimitKeys(req,username,trustedProxyIps).map(item=>item.key);
 const result=await pool.query(
  "SELECT max(blocked_until) AS blocked_until FROM rc2.web_login_rate_limits WHERE bucket_key_sha256=ANY($1::char(64)[])",
  [keys]);
 const blockedUntil=result.rows[0]?.blocked_until;
 const seconds=blockedUntil?Math.ceil((new Date(blockedUntil).getTime()-Date.now())/1000):0;
 return Math.max(0,seconds);
}
async function recordLoginFailure(pool,req,username,trustedProxyIps=[]) {
 let retryAfter=0;
 for(const bucket of loginRateLimitKeys(req,username,trustedProxyIps)){
  const result=await pool.query(
   "INSERT INTO rc2.web_login_rate_limits(bucket_key_sha256,bucket_kind,window_started_at,attempts,updated_at) VALUES($1,$2,now(),1,now()) ON CONFLICT(bucket_key_sha256) DO UPDATE SET window_started_at=CASE WHEN rc2.web_login_rate_limits.window_started_at<now()-interval '15 minutes' THEN now() ELSE rc2.web_login_rate_limits.window_started_at END,attempts=CASE WHEN rc2.web_login_rate_limits.window_started_at<now()-interval '15 minutes' THEN 1 ELSE rc2.web_login_rate_limits.attempts+1 END,blocked_until=CASE WHEN rc2.web_login_rate_limits.window_started_at<now()-interval '15 minutes' THEN NULL WHEN rc2.web_login_rate_limits.attempts+1 >= $3 THEN now()+interval '15 minutes' ELSE rc2.web_login_rate_limits.blocked_until END,updated_at=now() RETURNING blocked_until",
   [bucket.key,bucket.kind,bucket.limit]);
  const blockedUntil=result.rows[0]?.blocked_until;
  if(blockedUntil)retryAfter=Math.max(retryAfter,Math.ceil((new Date(blockedUntil).getTime()-Date.now())/1000));
 }
 return Math.max(0,retryAfter);
}
async function consumeGameRateLimit(queryable,req,playerId,scope,trustedProxyIps=[]) {
 const ip=resolveClientIp(req,trustedProxyIps);
 const buckets=[
  {kind:"player",key:hashText("game-api-player:"+scope+":"+String(playerId)),limit:60},
  {kind:"ip",key:hashText("game-api-ip:"+scope+":"+ip),limit:600}
 ];
 let retryAfter=0;
 for(const bucket of buckets){
  const result=await queryable.query(
   "INSERT INTO rc2.web_api_rate_limits(bucket_key_sha256,bucket_kind,scope_key,window_started_at,requests,updated_at) VALUES($1,$2,$3,now(),1,now()) ON CONFLICT(bucket_key_sha256,scope_key) DO UPDATE SET bucket_kind=EXCLUDED.bucket_kind,window_started_at=CASE WHEN rc2.web_api_rate_limits.window_started_at<now()-interval '1 minute' THEN now() ELSE rc2.web_api_rate_limits.window_started_at END,requests=CASE WHEN rc2.web_api_rate_limits.window_started_at<now()-interval '1 minute' THEN 1 ELSE rc2.web_api_rate_limits.requests+1 END,blocked_until=CASE WHEN rc2.web_api_rate_limits.window_started_at<now()-interval '1 minute' THEN NULL WHEN rc2.web_api_rate_limits.requests+1>$4 THEN now()+interval '1 minute' ELSE rc2.web_api_rate_limits.blocked_until END,updated_at=now() RETURNING blocked_until",
   [bucket.key,bucket.kind,scope,bucket.limit]);
  const blockedUntil=result.rows[0]?.blocked_until;
  if(blockedUntil)retryAfter=Math.max(retryAfter,Math.ceil((new Date(blockedUntil).getTime()-Date.now())/1000));
 }
 return Math.max(0,retryAfter);
}
function originAllowed(req,allowedOrigins) {
 const origin=req.headers.origin;
 return typeof origin==="string"&&allowedOrigins.includes(origin);
}
async function resolveBrowserSession(req,pool) {
 const token=parseCookies(req.headers.cookie).rc_session;
 if(!token)return null;
 const result=await pool.query(
  "SELECT ws.id AS session_id,ws.account_id,ws.player_id,ws.csrf_token_sha256,p.public_key,p.display_name FROM rc2.web_sessions ws JOIN rc2.web_accounts wa ON wa.id=ws.account_id JOIN rc2.players p ON p.id=ws.player_id WHERE ws.token_sha256=$1 AND ws.revoked_at IS NULL AND ws.expires_at>now() AND wa.account_status='active' AND p.account_status='active'",
  [hashText(token)]);
 return result.rowCount?result.rows[0]:null;
}
function csrfIsValid(req,session) {
 const cookies=parseCookies(req.headers.cookie);
 const csrfCookie=cookies.rc_csrf??"";
 const csrfHeader=req.headers["x-csrf-token"]??"";
 return !!csrfCookie&&safeEqualText(csrfCookie,csrfHeader)&&safeEqualText(hashText(csrfCookie),session.csrf_token_sha256);
}
function cookieValue(name,value,{httpOnly=false,secure=true,maxAge=0}={}) {
 return name+"="+encodeURIComponent(value)+"; Path=/; SameSite=Strict; Max-Age="+maxAge+
  (httpOnly?"; HttpOnly":"")+(secure?"; Secure":"");
}
function metricRoute(pathname){
 if(pathname==="/health"||pathname==="/ready"||pathname==="/metrics")return pathname;
 if(pathname==="/auth/login"||pathname==="/auth/me"||pathname==="/auth/logout")return pathname;
 if(pathname==="/v1/sessions")return pathname;
 if(/^\\/v1\\/sessions\\/\\d+\\/commands$/.test(pathname))return "/v1/sessions/:id/commands";
 if(/^\\/v1\\/sessions\\/\\d+$/.test(pathname))return "/v1/sessions/:id";
 return "/other";
}
function prometheusMetrics(requests,durations,inFlight){
 const lines=[
  "# HELP rc_http_requests_total Completed HTTP requests.",
  "# TYPE rc_http_requests_total counter"
 ];
 for(const [key,value] of requests){
  const [method,route,status]=JSON.parse(key);
  lines.push(`rc_http_requests_total{method="${method}",route="${route}",status="${status}"} ${value}`);
 }
 lines.push("# HELP rc_http_request_duration_seconds HTTP request duration in seconds.");
 lines.push("# TYPE rc_http_request_duration_seconds histogram");
 const buckets=[0.005,0.01,0.025,0.05,0.1,0.25,0.5,1,2.5,5,10];
 for(const [key,value] of durations){
  const [method,route]=JSON.parse(key);
  let cumulative=0;
  for(let i=0;i<buckets.length;i++){
   cumulative+=value.buckets[i];
   lines.push(`rc_http_request_duration_seconds_bucket{method="${method}",route="${route}",le="${buckets[i]}"} ${cumulative}`);
  }
  lines.push(`rc_http_request_duration_seconds_bucket{method="${method}",route="${route}",le="+Inf"} ${value.count}`);
  lines.push(`rc_http_request_duration_seconds_sum{method="${method}",route="${route}"} ${value.sum.toFixed(6)}`);
  lines.push(`rc_http_request_duration_seconds_count{method="${method}",route="${route}"} ${value.count}`);
 }
 lines.push("# HELP rc_http_requests_in_flight Current requests being handled.");
 lines.push("# TYPE rc_http_requests_in_flight gauge");
 lines.push(`rc_http_requests_in_flight ${inFlight}`);
 lines.push("# HELP rc_process_uptime_seconds Process uptime in seconds.");
 lines.push("# TYPE rc_process_uptime_seconds gauge");
 lines.push(`rc_process_uptime_seconds ${process.uptime().toFixed(3)}`);
 return lines.join("\\n")+"\\n";
}
export function createRuntimeServer({pool,token,profile,allowedOrigins=(process.env.RC_ALLOWED_ORIGINS??"http://localhost:3000").split(",").map(value=>value.trim()).filter(Boolean),cookieSecure=process.env.RC_COOKIE_SECURE!=="false",sessionTtlSeconds=60*60*24*7,trustedProxyIps=(process.env.RC_TRUSTED_PROXY_IPS??"").split(",").map(value=>value.trim()).filter(Boolean)}){
 if(!pool)throw new TypeError("pool_required");
 if(!token)throw new TypeError("api_token_required");
 const requestCounts=new Map(),requestDurations=new Map();
 let requestsInFlight=0;
 const durationBuckets=[0.005,0.01,0.025,0.05,0.1,0.25,0.5,1,2.5,5,10];
 return http.createServer(async(req,res)=>{
  const started=process.hrtime.bigint();
  requestsInFlight++;
  res.once("finish",()=>{
   requestsInFlight=Math.max(0,requestsInFlight-1);
   const method=["GET","POST","PUT","PATCH","DELETE","OPTIONS","HEAD"].includes(req.method)?req.method:"OTHER";
   let route="/other";
   try{route=metricRoute(new URL(req.url,"http://localhost").pathname);}catch{}
   const status=String(res.statusCode);
   const requestKey=JSON.stringify([method,route,status]);
   requestCounts.set(requestKey,(requestCounts.get(requestKey)||0)+1);
   const durationKey=JSON.stringify([method,route]);
   let metric=requestDurations.get(durationKey);
   if(!metric){metric={buckets:Array(durationBuckets.length).fill(0),count:0,sum:0};requestDurations.set(durationKey,metric);}
   const seconds=Number(process.hrtime.bigint()-started)/1e9;
   metric.count++;metric.sum+=seconds;
   const bucket=durationBuckets.findIndex(limit=>seconds<=limit);
   if(bucket>=0)metric.buckets[bucket]++;
  });
  try{
   const url=new URL(req.url,"http://localhost");
   if(req.method==="GET"&&url.pathname==="/health")return send(res,200,{ok:true,service:"restaurant-city-rebuild"});
   if(req.method==="GET"&&url.pathname==="/metrics"){
    if(!authorized(req,token))return send(res,401,{error:"unauthorized"});
    const body=prometheusMetrics(requestCounts,requestDurations,requestsInFlight);
    res.writeHead(200,{"content-type":"text/plain; version=0.0.4; charset=utf-8","content-length":Buffer.byteLength(body),"cache-control":"no-store"});
    return res.end(body);
   }
   if(req.method==="GET"&&url.pathname==="/ready"){
    try{await pool.query("SELECT 1");return send(res,200,{ok:true,database:"ready"});}
    catch{return send(res,503,{ok:false,database:"unavailable"});}
   }
   if(req.method==="POST"&&url.pathname==="/auth/login"){
    if(!originAllowed(req,allowedOrigins))return send(res,403,{error:"origin_not_allowed"});
    const body=await readBody(req);
    if(typeof body.username!=="string"||typeof body.password!=="string")return send(res,400,{error:"username_and_password_required"});
    const username=body.username.trim();
    const blockedSeconds=await loginRateLimitBlocked(pool,req,username,trustedProxyIps);
    if(blockedSeconds>0){res.setHeader("retry-after",String(blockedSeconds));return send(res,429,{error:"login_rate_limited",retryAfterSeconds:blockedSeconds});}
    const account=await pool.query(
     "SELECT wa.id AS account_id,wa.player_id,wa.password_hash,p.public_key,p.display_name FROM rc2.web_accounts wa JOIN rc2.players p ON p.id=wa.player_id WHERE lower(wa.username)=lower($1) AND wa.account_status='active' AND p.account_status='active'",
     [username]);
    if(!account.rowCount||!verifyPassword(body.password,account.rows[0].password_hash)){
     const retryAfter=await recordLoginFailure(pool,req,username,trustedProxyIps);
     if(retryAfter>0){res.setHeader("retry-after",String(retryAfter));return send(res,429,{error:"login_rate_limited",retryAfterSeconds:retryAfter});}
     return send(res,401,{error:"invalid_credentials"});
    }
    await pool.query("DELETE FROM rc2.web_login_rate_limits WHERE bucket_key_sha256=$1",
      [hashText("login-username:"+username.toLowerCase())]);
    const row=account.rows[0],sessionToken=randomBytes(32).toString("base64url"),csrfToken=randomBytes(32).toString("base64url");
    const userAgent=String(req.headers["user-agent"]??"");
    await pool.query(
     "INSERT INTO rc2.web_sessions(account_id,player_id,token_sha256,csrf_token_sha256,expires_at,user_agent_sha256) VALUES($1,$2,$3,$4,now()+($5::text||' seconds')::interval,$6)",
     [row.account_id,row.player_id,hashText(sessionToken),hashText(csrfToken),sessionTtlSeconds,hashText(userAgent)]);
    await pool.query("UPDATE rc2.web_accounts SET last_login_at=now(),updated_at=now() WHERE id=$1",[row.account_id]);
    res.setHeader("set-cookie",[
     cookieValue("rc_session",sessionToken,{httpOnly:true,secure:cookieSecure,maxAge:sessionTtlSeconds}),
     cookieValue("rc_csrf",csrfToken,{secure:cookieSecure,maxAge:sessionTtlSeconds})
    ]);
    return send(res,200,{authenticated:true,csrfToken,player:{id:Number(row.player_id),displayName:row.display_name}});
   }
   const browserSession=await resolveBrowserSession(req,pool);
   if(req.method==="GET"&&url.pathname==="/auth/me"){
    if(!browserSession)return send(res,401,{authenticated:false});
    const csrfToken=parseCookies(req.headers.cookie).rc_csrf??"";
    if(!safeEqualText(hashText(csrfToken),browserSession.csrf_token_sha256))return send(res,401,{authenticated:false});
    return send(res,200,{authenticated:true,csrfToken,player:{id:Number(browserSession.player_id),displayName:browserSession.display_name}});
   }
   if(req.method==="POST"&&url.pathname==="/auth/logout"){
    if(!browserSession)return send(res,401,{error:"unauthorized"});
    if(!originAllowed(req,allowedOrigins)||!csrfIsValid(req,browserSession))return send(res,403,{error:"csrf_validation_failed"});
    await pool.query("UPDATE rc2.web_sessions SET revoked_at=now() WHERE id=$1",[browserSession.session_id]);
    res.setHeader("set-cookie",[
     cookieValue("rc_session","",{httpOnly:true,secure:cookieSecure,maxAge:0}),
     cookieValue("rc_csrf","",{secure:cookieSecure,maxAge:0})
    ]);
    return send(res,200,{authenticated:false});
   }
   const serviceAuthorized=authorized(req,token);
   if(!browserSession&&!serviceAuthorized)return send(res,401,{error:"unauthorized"});
   if(browserSession&&req.method==="POST"){
    if(!originAllowed(req,allowedOrigins)||!csrfIsValid(req,browserSession))return send(res,403,{error:"csrf_validation_failed"});
   }
   if(req.method==="POST"&&url.pathname==="/v1/sessions"){
    const body=await readBody(req);
    if(!browserSession&&(typeof body.playerKey!=="string"||!body.playerKey.trim()))return send(res,400,{error:"player_key_required"});
    const client=await pool.connect();
    try{
     await client.query("BEGIN");
     let playerId,playerKey,displayName;
     if(browserSession){
      const player=await client.query("SELECT id,public_key,display_name FROM rc2.players WHERE id=$1 AND account_status='active'",[browserSession.player_id]);
      if(!player.rowCount){await client.query("ROLLBACK");return send(res,401,{error:"account_inactive"});}
      playerId=player.rows[0].id;playerKey=player.rows[0].public_key;displayName=player.rows[0].display_name;
     }else{
      const player=await client.query("INSERT INTO rc2.players(public_key,display_name) VALUES($1,$2) ON CONFLICT(public_key) DO UPDATE SET display_name=EXCLUDED.display_name RETURNING id,public_key,display_name",
       [body.playerKey.trim(),String(body.displayName??body.playerKey).slice(0,120)]);
      playerId=player.rows[0].id;playerKey=player.rows[0].public_key;displayName=player.rows[0].display_name;
     }
     const createRetry=await consumeGameRateLimit(client,req,playerId,"session_create",trustedProxyIps);
     if(createRetry>0){await client.query("ROLLBACK");res.setHeader("retry-after",String(createRetry));return send(res,429,{error:"api_rate_limited",retryAfterSeconds:createRetry});}
     const restaurant=await client.query("INSERT INTO rc2.restaurants(public_key,owner_player_id,display_name) VALUES($1,$2,$3) RETURNING id",
       ["rc-"+randomUUID(),playerId,String(body.restaurantName??"My Restaurant").slice(0,120)]);
     const state=createRestaurant(profile.restaurant);
     const session=await client.query("INSERT INTO rc2.reconstruction_sessions(player_id,restaurant_id,state_payload) VALUES($1,$2,$3::jsonb) RETURNING id,state_version",
       [playerId,restaurant.rows[0].id,JSON.stringify(state)]);
     await client.query("INSERT INTO rc2.reconstruction_snapshots(session_id,state_version,state_payload,state_sha256,snapshot_reason) VALUES($1,$2,$3::jsonb,$4,'initial')",
       [session.rows[0].id,Number(session.rows[0].state_version),JSON.stringify(state),digest(state)]);
     await client.query("COMMIT");
     return send(res,201,{sessionId:session.rows[0].id,version:Number(session.rows[0].state_version),state,player:{playerKey,displayName}});
    }catch(error){await client.query("ROLLBACK");throw error;}finally{client.release();}
   }
   const match=url.pathname.match(/^\/v1\/sessions\/(\d+)(?:\/commands)?$/);
   if(!match)return send(res,404,{error:"not_found"});
   const sessionId=Number(match[1]);
   if(!Number.isSafeInteger(sessionId))return send(res,400,{error:"invalid_session_id"});
   const playerKey=String(req.headers["x-player-key"]??"").trim();
   if(!browserSession&&!playerKey)return send(res,400,{error:"player_key_header_required"});
   if(req.method==="GET"&&!url.pathname.endsWith("/commands")){
    const result=await pool.query("SELECT s.id,s.player_id,s.state_version,s.state_payload,s.session_status,p.public_key FROM rc2.reconstruction_sessions s JOIN rc2.players p ON p.id=s.player_id WHERE s.id=$1",[sessionId]);
    if(!result.rowCount)return send(res,404,{error:"session_not_found"});
    const ownerMatches=browserSession?String(result.rows[0].player_id)===String(browserSession.player_id):result.rows[0].public_key===playerKey;
    if(!ownerMatches)return send(res,403,{error:"forbidden"});
    return send(res,200,{sessionId,version:Number(result.rows[0].state_version),status:result.rows[0].session_status,state:result.rows[0].state_payload});
   }
   if(req.method==="POST"&&url.pathname.endsWith("/commands")){
    const body=await readBody(req);
    if(typeof body.commandId!=="string"||!body.commandId.trim()||typeof body.type!=="string"||!body.type.trim())return send(res,400,{error:"command_id_and_type_required"});
    const commandId=body.commandId.trim(),type=body.type.trim(),payload=body.payload??{};
    const payloadHash=digest({type,payload});
    const client=await pool.connect();
    try{
     await client.query("BEGIN");
     const session=await client.query("SELECT s.id,s.player_id,s.restaurant_id,s.state_version,s.state_payload,s.session_status,p.public_key FROM rc2.reconstruction_sessions s JOIN rc2.players p ON p.id=s.player_id WHERE s.id=$1 FOR UPDATE OF s",[sessionId]);
     if(!session.rowCount){await client.query("ROLLBACK");return send(res,404,{error:"session_not_found"});}
     const row=session.rows[0];
     const ownerMatches=browserSession?String(row.player_id)===String(browserSession.player_id):row.public_key===playerKey;
     if(!ownerMatches){await client.query("ROLLBACK");return send(res,403,{error:"forbidden"});}
     const prior=await client.query("SELECT payload_sha256,command_status,result_payload FROM rc2.runtime_command_receipts WHERE session_id=$1 AND command_id=$2",[sessionId,commandId]);
     if(prior.rowCount){
      await client.query("COMMIT");
      if(prior.rows[0].payload_sha256.trim()!==payloadHash)return send(res,409,{error:"idempotency_key_reused_with_different_payload"});
      return send(res,prior.rows[0].command_status==="accepted"?200:422,{...prior.rows[0].result_payload,duplicate:true});
     }
     const commandRetry=await consumeGameRateLimit(client,req,row.player_id,"command_write",trustedProxyIps);
     if(commandRetry>0){await client.query("ROLLBACK");res.setHeader("retry-after",String(commandRetry));return send(res,429,{error:"api_rate_limited",retryAfterSeconds:commandRetry});}
     if(row.session_status!=="active"){await client.query("ROLLBACK");return send(res,409,{error:"session_not_active"});}
     const outcome=applyCommand(row.state_payload,type,payload,commandId);
     if(!outcome.accepted){
      const resultPayload={accepted:false,reason:outcome.reason};
      await client.query("INSERT INTO rc2.runtime_command_receipts(session_id,command_id,command_type,actor_player_id,payload_sha256,command_status,result_payload,completed_at) VALUES($1,$2,$3,$4,$5,'rejected',$6::jsonb,now())",
       [sessionId,commandId,type,row.player_id,payloadHash,JSON.stringify(resultPayload)]);
      await client.query("COMMIT");
      return send(res,422,resultPayload);
     }
     const nextVersion=Number(row.state_version)+1,nextStatus=type==="CLOSE_RESTAURANT"?"closed":"active";
     await client.query("UPDATE rc2.reconstruction_sessions SET state_payload=$2::jsonb,state_version=$3,session_status=$4,updated_at=now() WHERE id=$1",
       [sessionId,JSON.stringify(outcome.state),nextVersion,nextStatus]);
     await client.query("UPDATE rc2.restaurants SET restaurant_status=$2,updated_at=now() WHERE id=$1",
       [row.restaurant_id,outcome.state.status]);
     if(nextVersion%50===0){
      await client.query("INSERT INTO rc2.reconstruction_snapshots(session_id,state_version,state_payload,state_sha256,snapshot_reason) VALUES($1,$2,$3::jsonb,$4,'periodic') ON CONFLICT(session_id,state_version) DO NOTHING",
       [sessionId,nextVersion,JSON.stringify(outcome.state),digest(outcome.state)]);
     }
     const resultPayload={accepted:true,version:nextVersion,state:outcome.state};
     await client.query("INSERT INTO rc2.runtime_command_receipts(session_id,command_id,command_type,actor_player_id,payload_sha256,command_status,result_payload,completed_at) VALUES($1,$2,$3,$4,$5,'accepted',$6::jsonb,now())",
       [sessionId,commandId,type,row.player_id,payloadHash,JSON.stringify(resultPayload)]);
     await client.query("INSERT INTO rc2.runtime_domain_events(session_id,event_sequence,command_id,event_type,event_payload) VALUES($1,$2,$3,$4,$5::jsonb)",
       [sessionId,nextVersion,commandId,EVENT_TYPES[type]??"runtime.command_applied",JSON.stringify({type,payload})]);
     await client.query("COMMIT");
     return send(res,200,resultPayload);
    }catch(error){await client.query("ROLLBACK");throw error;}finally{client.release();}
   }
   return send(res,404,{error:"not_found"});
  }catch(error){return send(res,error.status??500,{error:error.status?error.message:"internal_error"});}
 });
}
if(import.meta.url==="file://"+process.argv[1]){
 const token=process.env.RC_API_TOKEN,databaseUrl=process.env.DATABASE_URL;
 if(!token||!databaseUrl)throw new Error("RC_API_TOKEN and DATABASE_URL are required");
 const fs=await import("node:fs/promises");
 const profile=JSON.parse(await fs.readFile(new URL("../../content/profiles/development-v1.json",import.meta.url),"utf8"));
 const pool=new Pool({connectionString:databaseUrl,max:10});
 const server=createRuntimeServer({pool,token,profile}),port=Number(process.env.PORT??3000);
 server.listen(port,"0.0.0.0",()=>process.stdout.write("Restaurant City reconstruction API listening on "+port+"\n"));
 const shutdown=async()=>{server.close();await pool.end();};
 process.on("SIGTERM",shutdown);process.on("SIGINT",shutdown);
}
