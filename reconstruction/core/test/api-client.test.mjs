import test from "node:test";
import assert from "node:assert/strict";
import {createApiClient} from "../../client/api-client.mjs";

function response(status,payload) {
  return {ok:status>=200&&status<300,status,json:async()=>payload};
}
test("BFF client authenticates, creates a session, reads and sends idempotent commands",async()=>{
  const calls=[];
  const fetchImpl=async(url,options)=>{
    calls.push({url,options});
    if(url==="/auth/login") return response(200,{authenticated:true,csrfToken:"csrf-1",player:{id:7}});
    if(url==="/auth/me") return response(200,{authenticated:true,csrfToken:"csrf-2",player:{id:7}});
    if(url==="/v1/sessions") return response(201,{sessionId:91,state:{status:"closed"}});
    if(url==="/v1/sessions/91") return response(200,{sessionId:91,state:{status:"open"}});
    if(url==="/v1/sessions/91/commands") return response(200,{accepted:true,version:2});
    if(url==="/auth/logout") return response(200,{authenticated:false});
    throw new Error("unexpected_url "+url);
  };
  const api=createApiClient({fetchImpl});
  assert.equal(api.isAuthenticated(),false);
  await assert.rejects(()=>api.createSession({restaurantName:"Demo"}),/authentication_required/);
  await api.login("owner","long-password");
  assert.equal(api.isAuthenticated(),true);
  const session=await api.createSession({restaurantName:"Demo"});
  assert.equal(session.sessionId,91);
  assert.equal((await api.getSession(91)).state.status,"open");
  const command=await api.command(91,{commandId:"open-1",type:"OPEN_RESTAURANT"});
  assert.equal(command.accepted,true);
  assert.equal(calls[1].options.headers["x-csrf-token"],"csrf-1");
  assert.equal(calls[3].options.headers["x-csrf-token"],"csrf-1");
  assert.equal(calls[2].options.credentials,"same-origin");
  await api.me();
  await api.logout();
  assert.equal(api.isAuthenticated(),false);
  assert.equal(calls.at(-1).options.headers["x-csrf-token"],"csrf-2");
});
test("BFF client surfaces HTTP errors and validates command envelopes",async()=>{
  const api=createApiClient({fetchImpl:async()=>response(401,{error:"unauthorized"})});
  await assert.rejects(()=>api.login("bad","bad"),error=>error.status===401&&error.message==="unauthorized");
  await assert.rejects(async()=>api.command(1,{type:"OPEN_RESTAURANT"}),/command_id_required/);
});
