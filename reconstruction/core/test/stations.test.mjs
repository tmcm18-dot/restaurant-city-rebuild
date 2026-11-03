import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, placeFurniture, addIngredientStock, openRestaurant,
  admitCustomer, seatCustomer, createOrder, startPreparation, queuePreparation, advanceSimulation,
} from "../src/engine.mjs";

test("station capacity reserves a cooking slot, queues contention and releases on completion", () => {
  let state=createRestaurant({width:6,height:6,capacity:2});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"grill",{key:"grill-station",category:"station",stationType:"grill",
    stationCapacity:1,width:1,height:1},{x:4,y:4}));
  apply(addIngredientStock(state,"stock","tomato",2));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival-a"));
  apply(admitCustomer(state,"arrival-b"));
  const [a,b]=state.customers.map(item=>item.id);
  apply(seatCustomer(state,"seat-a",a,"table-a"));
  apply(seatCustomer(state,"seat-b",b,"table-b"));
  const recipe={key:"grilled-dish",stationType:"grill",price:10,prepTicks:1,
    ingredients:[{key:"tomato",quantity:1}]};
  apply(createOrder(state,"order-a",a,recipe));
  apply(createOrder(state,"order-b",b,recipe));
  const [orderA,orderB]=state.orders.map(item=>item.id);
  apply(startPreparation(state,"start-a",orderA));
  assert.equal(startPreparation(state,"start-b",orderB).reason,"station_busy");
  assert.equal(state.inventory.tomato,1);
  assert.deepEqual(state.furniture[0].activeOrderIds,[orderA]);
  apply(advanceSimulation(state,"tick-ready",1));
  assert.equal(state.orders[0].status,"ready");
  assert.deepEqual(state.furniture[0].activeOrderIds,[]);
  apply(startPreparation(state,"start-b-after-release",orderB));
  assert.deepEqual(state.furniture[0].activeOrderIds,[orderB]);
  assert.equal(state.inventory.tomato,0);
});

test("configured stations reject recipes requiring an unavailable station type", () => {
  let state=createRestaurant({width:4,height:4,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"oven",{key:"oven",category:"station",stationType:"oven",width:1,height:1},{x:3,y:3}));
  apply(addIngredientStock(state,"stock","x",1));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival"));
  const id=state.customers[0].id;
  apply(seatCustomer(state,"seat",id,"seat"));
  apply(createOrder(state,"order",id,{key:"salad",stationType:"cold-prep",price:5,prepTicks:1,ingredients:[{key:"x",quantity:1}]}));
  assert.equal(startPreparation(state,"prepare",state.orders[0].id).reason,"station_type_unavailable");
  assert.equal(state.inventory.x,1);
});

test("queued preparation dispatches FIFO as station capacity becomes available", () => {
  let state=createRestaurant({width:6,height:6,capacity:2});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"station",{key:"kitchen",category:"station",stationType:"kitchen",
    stationCapacity:1,width:1,height:1},{x:4,y:4}));
  apply(addIngredientStock(state,"stock","grain",2));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival-a"));
  apply(admitCustomer(state,"arrival-b"));
  const [a,b]=state.customers.map(item=>item.id);
  apply(seatCustomer(state,"seat-a",a,"seat-a"));
  apply(seatCustomer(state,"seat-b",b,"seat-b"));
  const recipe={key:"soup",stationType:"kitchen",price:5,prepTicks:2,ingredients:[{key:"grain",quantity:1}]};
  apply(createOrder(state,"order-a",a,recipe));
  apply(createOrder(state,"order-b",b,recipe));
  const [orderA,orderB]=state.orders.map(item=>item.id);
  apply(queuePreparation(state,"queue-a",orderA));
  apply(queuePreparation(state,"queue-b",orderB));
  apply(advanceSimulation(state,"dispatch-first",1));
  assert.equal(state.orders[0].status,"preparing");
  assert.equal(state.orders[1].status,"queued");
  assert.deepEqual(state.furniture[0].activeOrderIds,[orderA]);
  apply(advanceSimulation(state,"wait",1));
  assert.equal(state.orders[0].status,"preparing");
  apply(advanceSimulation(state,"release-and-dispatch",1));
  assert.equal(state.orders[0].status,"ready");
  assert.equal(state.orders[1].status,"preparing");
  assert.deepEqual(state.furniture[0].activeOrderIds,[orderB]);
  assert.equal(state.inventory.grain,0);
});
