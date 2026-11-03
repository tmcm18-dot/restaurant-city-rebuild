import http from "node:http";
import {createHash,timingSafeEqual,randomUUID} from "node:crypto";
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
export function createRuntimeServer({pool,token,profile}){
 if(!pool)throw new TypeError("pool_required");
 if(!token)throw new TypeError("api_token_required");
 return http.createServer(async(req,res)=>{
  try{
   const url=new URL(req.url,"http://localhost");
   if(req.method==="GET"&&url.pathname==="/health")return send(res,200,{ok:true,service:"restaurant-city-rebuild"});
   if(!authorized(req,token))return send(res,401,{error:"unauthorized"});
   if(req.method==="POST"&&url.pathname==="/v1/sessions"){
    const body=await readBody(req);
    if(typeof body.playerKey!=="string"||!body.playerKey.trim())return send(res,400,{error:"player_key_required"});
    const client=await pool.connect();
    try{
     await client.query("BEGIN");
     const player=await client.query("INSERT INTO rc2.players(public_key,display_name) VALUES($1,$2) ON CONFLICT(public_key) DO UPDATE SET display_name=EXCLUDED.display_name RETURNING id",
       [body.playerKey.trim(),String(body.displayName??body.playerKey).slice(0,120)]);
     const restaurant=await client.query("INSERT INTO rc2.restaurants(public_key,owner_player_id,display_name) VALUES($1,$2,$3) RETURNING id",
       ["rc-"+randomUUID(),player.rows[0].id,String(body.restaurantName??"My Restaurant").slice(0,120)]);
     const state=createRestaurant(profile.restaurant);
     const session=await client.query("INSERT INTO rc2.reconstruction_sessions(player_id,restaurant_id,state_payload) VALUES($1,$2,$3::jsonb) RETURNING id,state_version",
       [player.rows[0].id,restaurant.rows[0].id,JSON.stringify(state)]);
     await client.query("COMMIT");
     return send(res,201,{sessionId:session.rows[0].id,version:Number(session.rows[0].state_version),state});
    }catch(error){await client.query("ROLLBACK");throw error;}finally{client.release();}
   }
   const match=url.pathname.match(/^\/v1\/sessions\/(\d+)(?:\/commands)?$/);
   if(!match)return send(res,404,{error:"not_found"});
   const sessionId=Number(match[1]);
   if(!Number.isSafeInteger(sessionId))return send(res,400,{error:"invalid_session_id"});
   const playerKey=String(req.headers["x-player-key"]??"").trim();
   if(!playerKey)return send(res,400,{error:"player_key_header_required"});
   if(req.method==="GET"&&!url.pathname.endsWith("/commands")){
    const result=await pool.query("SELECT s.id,s.state_version,s.state_payload,s.session_status,p.public_key FROM rc2.reconstruction_sessions s JOIN rc2.players p ON p.id=s.player_id WHERE s.id=$1",[sessionId]);
    if(!result.rowCount)return send(res,404,{error:"session_not_found"});
    if(result.rows[0].public_key!==playerKey)return send(res,403,{error:"forbidden"});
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
     if(row.public_key!==playerKey){await client.query("ROLLBACK");return send(res,403,{error:"forbidden"});}
     const prior=await client.query("SELECT payload_sha256,command_status,result_payload FROM rc2.runtime_command_receipts WHERE session_id=$1 AND command_id=$2",[sessionId,commandId]);
     if(prior.rowCount){
      await client.query("COMMIT");
      if(prior.rows[0].payload_sha256.trim()!==payloadHash)return send(res,409,{error:"idempotency_key_reused_with_different_payload"});
      return send(res,prior.rows[0].command_status==="accepted"?200:422,{...prior.rows[0].result_payload,duplicate:true});
     }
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
