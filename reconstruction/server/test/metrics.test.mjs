import test from "node:test";
import assert from "node:assert/strict";
import {createRuntimeServer} from "../src/server.mjs";

test("protected Prometheus metrics expose bounded route labels and HTTP latency",async()=>{
 const server=createRuntimeServer({pool:{query:async()=>({rows:[{ready:1}]})},token:"metrics-test-token",profile:{}});
 await new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
 const base="http://127.0.0.1:"+server.address().port;
 try{
  const health=await fetch(base+"/health");
  assert.equal(health.status,200);
  const denied=await fetch(base+"/metrics");
  assert.equal(denied.status,401);
  const dynamic=await fetch(base+"/v1/sessions/987654321");
  assert.equal(dynamic.status,401);
  const metrics=await fetch(base+"/metrics",{headers:{authorization:"Bearer metrics-test-token"}});
  assert.equal(metrics.status,200);
  assert.match(metrics.headers.get("content-type")??"",/text\/plain; version=0\.0\.4/);
  const body=await metrics.text();
  assert.match(body,/rc_http_requests_total\{method="GET",route="\/health",status="200"\} 1/);
  assert.match(body,/rc_http_requests_total\{method="GET",route="\/metrics",status="401"\} 1/);
  assert.match(body,/rc_http_requests_total\{method="GET",route="\/v1\/sessions\/:id",status="401"\} 1/);
  assert.match(body,/rc_http_request_duration_seconds_count\{method="GET",route="\/health"\} 1/);
  assert.match(body,/rc_http_requests_in_flight 1/);
  assert.match(body,/rc_process_uptime_seconds/);
  assert.doesNotMatch(body,/987654321/);
 }finally{
  await new Promise(resolve=>server.close(resolve));
 }
});
