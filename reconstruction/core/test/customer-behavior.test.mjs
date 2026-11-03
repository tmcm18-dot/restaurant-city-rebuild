import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, openRestaurant, admitCustomer, seatCustomer, advanceSimulation,
} from "../src/engine.mjs";

test("queue capacity rejects excess waiting arrivals and patience expiry removes them", () => {
  let state=createRestaurant({width:4,height:4,capacity:2,queueCapacity:1,customerPatienceTicks:2});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival-a"));
  assert.equal(admitCustomer(state,"arrival-b").reason,"queue_at_capacity");
  assert.equal(state.customers[0].queuePosition,1);
  apply(advanceSimulation(state,"wait-1",1));
  assert.equal(state.customers[0].patienceRemainingTicks,1);
  assert.equal(state.customers[0].waitTicks,1);
  apply(advanceSimulation(state,"wait-2",1));
  assert.equal(state.customers[0].status,"rejected");
  assert.equal(state.customers[0].movementFailure,"patience_expired");
  apply(admitCustomer(state,"arrival-b-after-expiry"));
  assert.equal(state.customers[1].status,"waiting");
});

test("seating removes a customer from the queue and stops patience countdown", () => {
  let state=createRestaurant({width:5,height:5,capacity:3,queueCapacity:3,customerPatienceTicks:5});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival-a"));
  apply(admitCustomer(state,"arrival-b"));
  assert.deepEqual(state.customers.map(item=>item.queuePosition),[1,2]);
  const first=state.customers[0].id;
  apply(seatCustomer(state,"seat-a",first,"seat-a"));
  apply(advanceSimulation(state,"tick",1));
  assert.equal(state.customers[0].status,"seated");
  assert.equal(state.customers[0].patienceRemainingTicks,5);
  assert.equal(state.customers[1].queuePosition,1);
  assert.equal(state.customers[1].patienceRemainingTicks,4);
});
