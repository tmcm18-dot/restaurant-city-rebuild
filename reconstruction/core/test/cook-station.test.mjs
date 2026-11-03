import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant,placeFurniture,addIngredientStock,hireEmployee,openRestaurant,
  admitCustomer,seatCustomer,createOrder,startPreparation,queuePreparation,advanceSimulation,
} from "../src/engine.mjs";

test("cook walks to station access, starts preparation on arrival and is released when the order is ready",()=>{
  let state=createRestaurant({width:8,height:8,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(hireEmployee(state,"hire-cook",{role:"cook"}));
  apply(placeFurniture(state,"station",{key:"grill",category:"station",stationType:"grill",
    stationCapacity:1,width:1,height:1,workAccess:{x:0,y:-1}},{x:5,y:5}));
  apply(addIngredientStock(state,"stock","tomato",1));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival"));
  const customerId=state.customers[0].id;
  apply(seatCustomer(state,"seat",customerId,"table-seat"));
  apply(createOrder(state,"order",customerId,{key:"grilled-dish",stationType:"grill",
    price:10,prepTicks:2,ingredients:[{key:"tomato",quantity:1}]}));
  const orderId=state.orders[0].id;
  apply(startPreparation(state,"prepare",orderId));
  const cook=state.employees[0];
  assert.equal(state.orders[0].status,"awaiting_cook");
  assert.equal(state.orders[0].assignedCookId,cook.id);
  assert.equal(cook.status,"walking");
  assert.equal(state.orders[0].readyAtTick,null);
  for(let i=0;i<20&&state.orders[0].status!=="ready";i++){
    apply(advanceSimulation(state,"cook-tick-"+i,1));
  }
  assert.equal(state.orders[0].status,"ready");
  assert.equal(state.orders[0].cookStatus,"completed");
  assert.equal(state.employees[0].status,"idle");
  assert.equal(state.employees[0].assignedOrderId,null);
  assert.deepEqual(state.furniture[0].activeOrderIds,[]);
  assert.deepEqual(state.employees[0].position,{x:5,y:4});
  assert.equal(state.inventory.tomato,0);
});

test("queued station orders automatically dispatch an idle cook after a slot is reserved",()=>{
  let state=createRestaurant({width:8,height:8,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(hireEmployee(state,"hire-cook",{role:"cook"}));
  apply(placeFurniture(state,"station",{key:"oven",category:"station",stationType:"oven",
    stationCapacity:1,width:1,height:1,workAccess:{x:-1,y:0}},{x:6,y:6}));
  apply(addIngredientStock(state,"stock","grain",1));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival"));
  const customerId=state.customers[0].id;
  apply(seatCustomer(state,"seat",customerId,"seat"));
  apply(createOrder(state,"order",customerId,{key:"bread",stationType:"oven",
    price:8,prepTicks:1,ingredients:[{key:"grain",quantity:1}]}));
  const orderId=state.orders[0].id;
  apply(queuePreparation(state,"queue",orderId));
  apply(advanceSimulation(state,"dispatch",1));
  assert.equal(state.orders[0].status,"awaiting_cook");
  assert.equal(state.orders[0].assignedCookId,state.employees[0].id);
  for(let i=0;i<20&&state.orders[0].status!=="ready";i++)apply(advanceSimulation(state,"tick-"+i,1));
  assert.equal(state.orders[0].status,"ready");
});

test("station work access must be free and inside restaurant bounds",()=>{
  let state=createRestaurant({width:4,height:4});
  const out=placeFurniture(state,"outside",{key:"station",category:"station",stationType:"grill",
    width:1,height:1,workAccess:{x:0,y:-1}},{x:1,y:0});
  assert.equal(out.reason,"station_work_access_outside_bounds");
  const blocker=placeFurniture(state,"block",{key:"block",width:1,height:1},{x:2,y:2});
  assert.equal(blocker.accepted,true);
  const blocked=placeFurniture(blocker.state,"blocked-station",{key:"station",category:"station",stationType:"grill",
    width:1,height:1,workAccess:{x:1,y:0}},{x:1,y:2});
  assert.equal(blocked.reason,"station_work_access_blocked");
});
