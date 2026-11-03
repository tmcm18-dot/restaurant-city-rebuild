import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, placeFurniture, addIngredientStock, openRestaurant,
  admitCustomer, assignCustomerToAvailableTable, advanceSimulation,
  createOrder, startPreparation, serveOrder, settleCustomer,
} from "../src/engine.mjs";

test("customers reserve a configured table seat, walk to its access cell and release it after payment", () => {
  let state = createRestaurant({width:6,height:6,capacity:2});
  const apply = (result) => { assert.equal(result.accepted,true,result.reason); state=result.state; };
  apply(placeFurniture(state,"table-layout",{key:"table-basic",category:"table",width:1,height:1,
    seats:[{key:"north",access:{x:0,y:-1}}]},{x:2,y:2}));
  apply(addIngredientStock(state,"stock","tomato",2));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival-1"));
  apply(admitCustomer(state,"arrival-2"));
  const first=state.customers[0].id, second=state.customers[1].id;

  apply(assignCustomerToAvailableTable(state,"assign-1",first));
  assert.equal(state.customers[0].status,"walking");
  assert.equal(state.customers[0].seatKey,"1:north");
  assert.equal(assignCustomerToAvailableTable(state,"assign-2",second).reason,"no_available_table_seat");

  for (let i=0;i<12 && state.customers[0].status==="walking";i++) {
    apply(advanceSimulation(state,"walk-"+i,1));
  }
  assert.equal(state.customers[0].status,"seated");
  assert.deepEqual(state.customers[0].position,{x:2,y:1});

  apply(createOrder(state,"order",first,{key:"tomato-dish",price:8,prepTicks:1,
    ingredients:[{key:"tomato",quantity:1}]}));
  const orderId=state.orders[0].id;
  apply(startPreparation(state,"prepare",orderId));
  apply(advanceSimulation(state,"cook",1));
  apply(serveOrder(state,"serve",orderId));
  apply(settleCustomer(state,"pay",first,95));
  assert.equal(state.customers[0].status,"departed");
  assert.equal(state.customers[0].seatKey,null);

  apply(assignCustomerToAvailableTable(state,"assign-2-after-release",second));
  assert.equal(state.customers[1].status,"walking");
  assert.equal(state.customers[1].seatKey,"1:north");
});

test("table seats require explicit in-bounds access offsets outside the table footprint", () => {
  const state=createRestaurant({width:4,height:4});
  assert.throws(()=>placeFurniture(state,"bad-table",{key:"bad",category:"table",width:1,height:1,
    seats:[{key:"inside",access:{x:0,y:0}}]},{x:1,y:1}),/seat access must be a free in-bounds cell/);
});

test("a reserved seat cannot be taken by the legacy direct seating command", async () => {
  const {seatCustomer}=await import("../src/engine.mjs");
  let state=createRestaurant({width:5,height:5,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"table",{key:"table",category:"table",width:1,height:1,
    seats:[{key:"a",access:{x:1,y:0}}]},{x:2,y:2}));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival"));
  const id=state.customers[0].id;
  apply(assignCustomerToAvailableTable(state,"assign",id));
  assert.equal(seatCustomer(state,"manual-seat",id,"1:a").reason,"customer_not_waiting");
});
