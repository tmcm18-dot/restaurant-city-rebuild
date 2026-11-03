import test from "node:test";
import assert from "node:assert/strict";
import {Pool} from "pg";
import {createRuntimeServer,hashPassword,resolveClientIp} from "../src/server.mjs";
import {randomUUID} from "node:crypto";
import {readFile} from "node:fs/promises";
import {fileURLToPath} from "node:url";
import {dirname,resolve} from "node:path";

const here=dirname(fileURLToPath(import.meta.url));
const profile=JSON.parse(await readFile(resolve(here,"../../content/profiles/development-v1.json"),"utf8"));
test("authenticated API persists a complete idempotent restaurant cycle",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const token="phase4-integration-secret";
  let server=createRuntimeServer({pool,token,profile});
  const listen=async(s)=>{await new Promise((resolve,reject)=>{s.once("error",reject);s.listen(0,"127.0.0.1",resolve);});return "http://127.0.0.1:"+s.address().port;};
  const close=async(s)=>await new Promise(resolve=>s.close(resolve));
  let base=await listen(server);
  const headers={"authorization":"Bearer "+token,"content-type":"application/json","x-player-key":"phase4-api-player"};
  const call=async(path,method="GET",body=null,extra={})=>{
    const response=await fetch(base+path,{method,headers:{...headers,...extra},body:body===null?undefined:JSON.stringify(body)});
    return {status:response.status,body:await response.json()};
  };
  try{
    assert.equal((await call("/health","GET",null,{"authorization":""})).status,200);
    assert.equal((await call("/ready","GET",null,{"authorization":""})).status,200);
    assert.equal((await call("/v1/sessions","POST",{playerKey:"phase4-api-player"} ,{"authorization":""})).status,401);
    const created=await call("/v1/sessions","POST",{playerKey:"phase4-api-player",displayName:"API Test Player",restaurantName:"API Test Restaurant"});
    assert.equal(created.status,201);
    const id=created.body.sessionId;
    assert.equal(created.body.state.status,"closed");
    assert.equal((await call("/v1/sessions/"+id,"GET",null,{"x-player-key":"someone-else"})).status,403);

    const command=async(commandId,type,payload)=>call("/v1/sessions/"+id+"/commands","POST",{commandId,type,payload});
    assert.equal((await command("stock-1","ADD_INGREDIENT_STOCK",{ingredientKey:"tomato",quantity:2})).status,200);
    assert.equal((await command("layout-1","PLACE_FURNITURE",{item:{key:"table",category:"table",width:1,height:1,seats:[{key:"north",access:{x:0,y:-1}}]},position:{x:1,y:1}})).status,200);
    assert.equal((await command("station-1","PLACE_FURNITURE",{item:{key:"kitchen-station",category:"station",stationType:"kitchen",stationCapacity:1,width:1,height:1},position:{x:3,y:3}})).status,200);
    assert.equal((await command("exit-1","CONFIGURE_RESTAURANT_EXIT",{point:{x:11,y:11}})).status,200);
    assert.equal((await command("hire-1","HIRE_EMPLOYEE",{employee:{role:"waiter"}})).status,200);
    assert.equal((await command("task-1","QUEUE_EMPLOYEE_TASK",{task:{type:"serve",requiredRole:"waiter",destination:{x:10,y:10},durationTicks:2,priority:3}})).status,200);
    assert.equal((await command("dispatch-1","DISPATCH_EMPLOYEE_TASKS",{})).status,200);
    const opened=await command("open-1","OPEN_RESTAURANT",{});
    assert.equal(opened.status,200);
    const concurrentTicks=await Promise.all([
      command("concurrent-tick-a","ADVANCE_SIMULATION",{ticks:1}),
      command("concurrent-tick-b","ADVANCE_SIMULATION",{ticks:1}),
    ]);
    assert.deepEqual(concurrentTicks.map(x=>x.status).sort(),[200,200]);
    assert.equal((await call("/v1/sessions/"+id)).body.state.tick,2);
    const duplicate=await command("open-1","OPEN_RESTAURANT",{});
    assert.equal(duplicate.body.duplicate,true);
    assert.equal((await command("open-1","CLOSE_RESTAURANT",{})).status,409);
    assert.equal((await command("arrival-1","ADMIT_CUSTOMER",{})).status,200);
    const snapshot=(await call("/v1/sessions/"+id)).body.state;
    const customerId=snapshot.customers[0].id;
    assert.equal((await command("assign-table-1","ASSIGN_CUSTOMER_TO_TABLE",{customerId})).status,200);
    assert.equal((await command("seat-arrival-tick","ADVANCE_SIMULATION",{ticks:1})).status,200);
    assert.equal((await call("/v1/sessions/"+id)).body.state.customers[0].status,"seated");
    assert.equal((await command("order-1","CREATE_ORDER",{customerId,recipe:profile.recipes[0]})).status,200);
    const orderId=(await call("/v1/sessions/"+id)).body.state.orders[0].id;
    assert.equal((await command("prep-queue-1","QUEUE_PREPARATION",{orderId})).status,200);
    assert.equal((await command("station-dispatch-tick","ADVANCE_SIMULATION",{ticks:1})).status,200);
    let preparingState=(await call("/v1/sessions/"+id)).body.state;
    assert.deepEqual(preparingState.furniture.find(item=>item.category==="station").activeOrderIds,[orderId]);
    assert.equal((await command("tick-1","ADVANCE_SIMULATION",{ticks:2})).status,200);
    let readyState=(await call("/v1/sessions/"+id)).body.state;
    assert.deepEqual(readyState.furniture.find(item=>item.category==="station").activeOrderIds,[]);
    assert.equal((await command("serve-1","SERVE_ORDER",{orderId})).status,200);
    assert.equal((await command("settle-1","SETTLE_CUSTOMER",{customerId,satisfaction:80})).status,200);
    const settled=await call("/v1/sessions/"+id);
    assert.equal(settled.body.state.wallet,profile.recipes[0].price);
    assert.equal(settled.body.state.customers[0].status,"leaving");
    assert.equal(settled.body.state.customers[0].seatKey,null);
    assert.equal((await command("settle-1","SETTLE_CUSTOMER",{customerId,satisfaction:80})).body.duplicate,true);
    assert.equal((await command("settle-1","SETTLE_CUSTOMER",{customerId,satisfaction:50})).status,409);
    assert.equal((await command("close-early","CLOSE_RESTAURANT",{})).status,422);
    assert.equal((await command("exit-ticks","ADVANCE_SIMULATION",{ticks:30})).status,200);
    const completedVisit=await call("/v1/sessions/"+id);
    assert.equal(completedVisit.body.state.customers[0].status,"departed");
    assert.equal(completedVisit.body.state.employeeTasks[0].status,"completed");
    assert.equal((await command("close-1","CLOSE_RESTAURANT",{})).status,200);

    await close(server);
    server=createRuntimeServer({pool,token,profile});
    base=await listen(server);
    const afterRestart=await call("/v1/sessions/"+id);
    assert.equal(afterRestart.status,200);
    assert.equal(afterRestart.body.state.wallet,profile.recipes[0].price);
    assert.equal(afterRestart.body.version,21);
    assert.equal(afterRestart.body.status,"closed");
    const counts=await pool.query("SELECT (SELECT count(*) FROM rc2.runtime_command_receipts WHERE session_id=$1) AS receipts,(SELECT count(*) FROM rc2.runtime_domain_events WHERE session_id=$1) AS events",[id]);
    assert.equal(Number(counts.rows[0].receipts),22);
    assert.equal(Number(counts.rows[0].events),21);

    const groupSession=await call("/v1/sessions","POST",{playerKey:"phase4-api-player",restaurantName:"Group API Test"});
    assert.equal(groupSession.status,201);
    const groupSessionId=groupSession.body.sessionId;
    const groupCommand=async(commandId,type,payload)=>call("/v1/sessions/"+groupSessionId+"/commands","POST",{commandId,type,payload});
    assert.equal((await groupCommand("group-table","PLACE_FURNITURE",{item:{key:"party-table",category:"table",width:1,height:1,
      seats:[{key:"north",access:{x:0,y:-1}},{key:"east",access:{x:1,y:0}}]},position:{x:4,y:4}})).status,200);
    assert.equal((await groupCommand("group-open","OPEN_RESTAURANT",{})).status,200);
    assert.equal((await groupCommand("group-arrival","ADMIT_CUSTOMER_GROUP",{group:{size:2,preferences:{preferredCuisine:"Italian"}}})).status,200);
    const groupSnapshot=(await call("/v1/sessions/"+groupSessionId)).body.state;
    const groupId=groupSnapshot.customers[0].groupId;
    assert.equal(groupSnapshot.customers.length,2);
    assert.equal((await groupCommand("group-assign","ASSIGN_CUSTOMER_GROUP_TO_TABLE",{groupId})).status,200);
    assert.equal((await groupCommand("group-walk","ADVANCE_SIMULATION",{ticks:16})).status,200);
    const seatedGroup=(await call("/v1/sessions/"+groupSessionId)).body.state.customers;
    assert.ok(seatedGroup.every(customer=>customer.status==="seated"));
    assert.equal(new Set(seatedGroup.map(customer=>customer.seatKey)).size,2);
    assert.ok(seatedGroup.every(customer=>customer.preferences.preferredCuisine==="Italian"));
  }finally{
    await close(server);
    await pool.end();
  }
});


test("browser account uses HttpOnly session cookies, CSRF protection and owner-scoped API access",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const token="browser-auth-test-service-token";
  const publicKey="browser-auth-"+randomUUID();
  const player=await pool.query(
    "INSERT INTO rc2.players(public_key,display_name) VALUES($1,$2) RETURNING id",
    [publicKey,"Browser Auth Test"]);
  const playerId=player.rows[0].id;
  const username="browser-"+randomUUID();
  await pool.query(
    "INSERT INTO rc2.web_accounts(player_id,username,password_hash) VALUES($1,$2,$3)",
    [playerId,username,hashPassword("test-password-long-enough")]);
  const server=createRuntimeServer({pool,token,profile,allowedOrigins:["http://127.0.0.1"],cookieSecure:false});
  await new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
  const base="http://127.0.0.1:"+server.address().port;
  const request=async(path,method="GET",body,headers={})=>{
    const response=await fetch(base+path,{method,headers:{"content-type":"application/json",...headers},
      ...(body===undefined?{}:{body:JSON.stringify(body)})});
    return {status:response.status,body:await response.json(),headers:response.headers};
  };
  try{
    assert.equal((await request("/auth/login","POST",{username,password:"incorrect-password"},{"origin":"http://127.0.0.1"})).status,401);
    const login=await request("/auth/login","POST",{username,password:"test-password-long-enough"},{"origin":"http://127.0.0.1"});
    assert.equal(login.status,200);
    assert.equal(login.body.authenticated,true);
    const setCookie=login.headers.get("set-cookie")??"";
    const sessionCookie=setCookie.match(/rc_session=([^;,]+)/)?.[0];
    const csrfCookie=setCookie.match(/rc_csrf=([^;,]+)/)?.[0];
    assert.ok(sessionCookie);
    assert.ok(csrfCookie);
    assert.match(setCookie,/HttpOnly/);
    const cookie=sessionCookie+"; "+csrfCookie;
    const csrf=login.body.csrfToken;
    assert.equal((await request("/auth/me","GET",undefined,{cookie})).body.authenticated,true);
    assert.equal((await request("/v1/sessions","POST",{restaurantName:"Browser Test"},{cookie,origin:"http://127.0.0.1"})).status,403);
    const created=await request("/v1/sessions","POST",{restaurantName:"Browser Test"},{cookie,origin:"http://127.0.0.1","x-csrf-token":csrf});
    assert.equal(created.status,201);
    const sessionId=created.body.sessionId;
    assert.equal((await request("/v1/sessions/"+sessionId,"GET",undefined,{cookie})).status,200);
    const opened=await request("/v1/sessions/"+sessionId+"/commands","POST",
      {commandId:"browser-open-1",type:"OPEN_RESTAURANT",payload:{}},{cookie,origin:"http://127.0.0.1","x-csrf-token":csrf});
    assert.equal(opened.status,200);
    assert.equal(opened.body.state.status,"open");
    const logout=await request("/auth/logout","POST",{}, {cookie,origin:"http://127.0.0.1","x-csrf-token":csrf});
    assert.equal(logout.status,200);
    assert.equal((await request("/auth/me","GET",undefined,{cookie})).status,401);
  }finally{
    await new Promise(resolve=>server.close(resolve));
    await pool.query("DELETE FROM rc2.reconstruction_sessions WHERE player_id=$1",[playerId]);
    await pool.query("DELETE FROM rc2.restaurants WHERE owner_player_id=$1",[playerId]);
    await pool.query("DELETE FROM rc2.players WHERE id=$1",[playerId]);
    await pool.end();
  }
});


test("browser login throttles repeated failures and emits Retry-After",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const publicKey="rate-limit-"+randomUUID();
  const player=await pool.query(
    "INSERT INTO rc2.players(public_key,display_name) VALUES($1,$2) RETURNING id",
    [publicKey,"Rate Limit Test"]);
  const playerId=player.rows[0].id;
  const username="throttle-"+randomUUID();
  await pool.query(
    "INSERT INTO rc2.web_accounts(player_id,username,password_hash) VALUES($1,$2,$3)",
    [playerId,username,hashPassword("test-password-long-enough")]);
  const server=createRuntimeServer({pool,token:"rate-limit-test-token",profile,
    allowedOrigins:["http://127.0.0.1"],cookieSecure:false});
  await new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
  const base="http://127.0.0.1:"+server.address().port;
  try{
    for(let attempt=1;attempt<=8;attempt++){
      const response=await fetch(base+"/auth/login",{method:"POST",
        headers:{"content-type":"application/json","origin":"http://127.0.0.1"},
        body:JSON.stringify({username,password:"incorrect-password"})});
      assert.equal(response.status,attempt===8?429:401);
      if(attempt===8){
        assert.equal((await response.json()).error,"login_rate_limited");
        assert.ok(Number(response.headers.get("retry-after"))>0);
      }
    }
    const blocked=await fetch(base+"/auth/login",{method:"POST",
      headers:{"content-type":"application/json","origin":"http://127.0.0.1"},
      body:JSON.stringify({username,password:"test-password-long-enough"})});
    assert.equal(blocked.status,429);
  }finally{
    await new Promise(resolve=>server.close(resolve));
    await pool.query("DELETE FROM rc2.web_sessions WHERE account_id IN (SELECT id FROM rc2.web_accounts WHERE player_id=$1)",[playerId]);
    await pool.query("DELETE FROM rc2.restaurants WHERE owner_player_id=$1",[playerId]);
    await pool.query("DELETE FROM rc2.players WHERE id=$1",[playerId]);
    await pool.query("DELETE FROM rc2.web_login_rate_limits WHERE bucket_kind IN ('ip','username')");
    await pool.end();
  }
});


test("API persists automatic cook routing and station preparation across service restart",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const token="phase5-cook-api-token";
  const playerKey="phase5-cook-"+randomUUID();
  let server=createRuntimeServer({pool,token,profile});
  const listen=async(s)=>{await new Promise((resolve,reject)=>{s.once("error",reject);s.listen(0,"127.0.0.1",resolve);});return "http://127.0.0.1:"+s.address().port;};
  const close=async(s)=>await new Promise(resolve=>s.close(resolve));
  let base=await listen(server);
  const headers={"authorization":"Bearer "+token,"content-type":"application/json","x-player-key":playerKey};
  const call=async(path,method="GET",body=null)=>{
    const response=await fetch(base+path,{method,headers,body:body===null?undefined:JSON.stringify(body)});
    return {status:response.status,body:await response.json()};
  };
  let sessionId=null,playerId=null;
  try{
    const created=await call("/v1/sessions","POST",{playerKey,displayName:"Cook API Test",restaurantName:"Cook API Restaurant"});
    assert.equal(created.status,201);sessionId=created.body.sessionId;
    const command=async(commandId,type,payload)=>call("/v1/sessions/"+sessionId+"/commands","POST",{commandId,type,payload});
    assert.equal((await command("cook-hire","HIRE_EMPLOYEE",{employee:{role:"cook"}})).status,200);
    assert.equal((await command("cook-station","PLACE_FURNITURE",{item:{
      key:"test-kitchen",category:"station",stationType:"kitchen",stationCapacity:1,
      width:1,height:1,workAccess:{x:0,y:-1}},position:{x:5,y:5}})).status,200);
    assert.equal((await command("cook-stock","ADD_INGREDIENT_STOCK",{ingredientKey:"tomato",quantity:1})).status,200);
    assert.equal((await command("cook-open","OPEN_RESTAURANT",{})).status,200);
    assert.equal((await command("cook-arrival","ADMIT_CUSTOMER",{})).status,200);
    let state=(await call("/v1/sessions/"+sessionId)).body.state;
    const customerId=state.customers[0].id;
    assert.equal((await command("cook-seat","SEAT_CUSTOMER",{customerId,seatKey:"cook-test-seat"})).status,200);
    assert.equal((await command("cook-order","CREATE_ORDER",{customerId,recipe:{
      key:"cook-api-recipe",stationType:"kitchen",price:10,prepTicks:2,
      ingredients:[{key:"tomato",quantity:1}]}})).status,200);
    const orderId=(await call("/v1/sessions/"+sessionId)).body.state.orders[0].id;
    assert.equal((await command("cook-queue","QUEUE_PREPARATION",{orderId})).status,200);
    assert.equal((await command("cook-dispatch","ADVANCE_SIMULATION",{ticks:1})).status,200);
    state=(await call("/v1/sessions/"+sessionId)).body.state;
    assert.equal(state.orders[0].status,"awaiting_cook");
    assert.equal(state.orders[0].assignedCookId,state.employees[0].id);
    assert.equal((await command("cook-finish","ADVANCE_SIMULATION",{ticks:20})).status,200);
    state=(await call("/v1/sessions/"+sessionId)).body.state;
    assert.equal(state.orders[0].status,"ready");
    assert.equal(state.orders[0].cookStatus,"completed");
    assert.equal(state.employees[0].status,"idle");
    assert.deepEqual(state.furniture[0].activeOrderIds,[]);
    await close(server);
    server=createRuntimeServer({pool,token,profile});base=await listen(server);
    const restored=await call("/v1/sessions/"+sessionId);
    assert.equal(restored.status,200);
    assert.equal(restored.body.state.orders[0].status,"ready");
    assert.equal(restored.body.state.employees[0].assignedOrderId,null);
    const player=await pool.query("SELECT id FROM rc2.players WHERE public_key=$1",[playerKey]);
    playerId=player.rows[0]?.id;
  }finally{
    await close(server);
    if(playerId){
      await pool.query("DELETE FROM rc2.reconstruction_sessions WHERE player_id=$1",[playerId]);
      await pool.query("DELETE FROM rc2.restaurants WHERE owner_player_id=$1",[playerId]);
      await pool.query("DELETE FROM rc2.players WHERE id=$1",[playerId]);
    }
    await pool.end();
  }
});


test("gameplay write endpoints enforce persistent per-player rate limits",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const token="gameplay-rate-limit-test-token";
  const playerKey="gameplay-rate-"+randomUUID();
  const server=createRuntimeServer({pool,token,profile,cookieSecure:false});
  await new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
  const base="http://127.0.0.1:"+server.address().port;
  const headers={"authorization":"Bearer "+token,"content-type":"application/json","x-player-key":playerKey};
  const request=async(path,method="GET",body)=>{
    const response=await fetch(base+path,{method,headers,...(body===undefined?{}:{body:JSON.stringify(body)})});
    return {status:response.status,body:await response.json(),retryAfter:response.headers.get("retry-after")};
  };
  try{
    const created=await request("/v1/sessions","POST",{playerKey,displayName:"Rate Limit Test"});
    assert.equal(created.status,201);
    const sessionId=created.body.sessionId;
    for(let index=0;index<60;index++){
      const result=await request("/v1/sessions/"+sessionId+"/commands","POST",{
        commandId:"rate-command-"+index,type:"ADD_INGREDIENT_STOCK",
        payload:{ingredientKey:"tomato",quantity:1}
      });
      assert.equal(result.status,200,"request "+(index+1)+" should remain inside the per-player budget");
    }
    const blocked=await request("/v1/sessions/"+sessionId+"/commands","POST",{
      commandId:"rate-command-61",type:"ADD_INGREDIENT_STOCK",
      payload:{ingredientKey:"tomato",quantity:1}
    });
    assert.equal(blocked.status,429);
    assert.equal(blocked.body.error,"api_rate_limited");
    assert.ok(Number(blocked.retryAfter)>0);
  }finally{
    await new Promise(resolve=>server.close(resolve));
    await pool.end();
  }
});


test("forwarded client IP is accepted only from an explicitly trusted proxy peer",()=>{
  const request={socket:{remoteAddress:"10.0.0.8"},headers:{"x-real-ip":"203.0.113.42"}};
  assert.equal(resolveClientIp(request,[]),"10.0.0.8");
  assert.equal(resolveClientIp(request,["10.0.0.8"]),"203.0.113.42");
  assert.equal(resolveClientIp(request,["10.0.0.9"]),"10.0.0.8");
  assert.equal(resolveClientIp({socket:{remoteAddress:"10.0.0.8"},headers:{}},["10.0.0.8"]),"10.0.0.8");
});


test("concurrent API commands remain serialized and durable under a bounded burst",async()=>{
  const pool=new Pool({connectionString:process.env.DATABASE_URL});
  const token="api-concurrency-test-token";
  const playerKey="api-concurrency-"+randomUUID();
  const servers=[createRuntimeServer({pool,token,profile}),createRuntimeServer({pool,token,profile})];
  await Promise.all(servers.map(server=>new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);})));
  const bases=servers.map(server=>"http://127.0.0.1:"+server.address().port);
  const headers={"authorization":"Bearer "+token,"content-type":"application/json","x-player-key":playerKey};
  const request=async(path,method="GET",body,instance=0)=>{
    const response=await fetch(bases[instance]+path,{method,headers,...(body===undefined?{}:{body:JSON.stringify(body)})});
    return {status:response.status,body:await response.json()};
  };
  try{
    const created=await request("/v1/sessions","POST",{playerKey,displayName:"Concurrency Test"});
    assert.equal(created.status,201);
    const sessionId=created.body.sessionId;
    const outcomes=await Promise.all(Array.from({length:50},(_,index)=>
      request("/v1/sessions/"+sessionId+"/commands","POST",{
        commandId:"burst-"+index,type:"ADD_INGREDIENT_STOCK",
        payload:{ingredientKey:"tomato",quantity:1}
      },index%2)
    ));
    assert.ok(outcomes.every(result=>result.status===200));
    const snapshot=await request("/v1/sessions/"+sessionId,"GET",undefined,1);
    assert.equal(snapshot.status,200);
    assert.equal(snapshot.body.state.inventory.tomato,50);
    assert.equal(snapshot.body.version,50);
    const counts=await pool.query(
      "SELECT (SELECT count(*) FROM rc2.runtime_command_receipts WHERE session_id=$1) AS receipts,(SELECT count(*) FROM rc2.runtime_domain_events WHERE session_id=$1) AS events",
      [sessionId]);
    assert.equal(Number(counts.rows[0].receipts),50);
    assert.equal(Number(counts.rows[0].events),50);
    const snapshots=await pool.query(
      "SELECT state_version,snapshot_reason,state_payload,state_sha256 FROM rc2.reconstruction_snapshots WHERE session_id=$1 ORDER BY state_version",
      [sessionId]);
    assert.deepEqual(snapshots.rows.map(row=>[Number(row.state_version),row.snapshot_reason]),[[0,"initial"],[50,"periodic"]]);
    assert.equal(snapshots.rows[1].state_payload.inventory.tomato,50);
    assert.match(snapshots.rows[1].state_sha256,/^[0-9a-f]{64}$/);
  }finally{
    await Promise.all(servers.map(server=>new Promise(resolve=>server.close(resolve))));
    await pool.end();
  }
});
