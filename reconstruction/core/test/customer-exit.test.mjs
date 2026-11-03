import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, placeFurniture, configureRestaurantExit, addIngredientStock,
  openRestaurant, admitCustomer, assignCustomerToAvailableTable, advanceSimulation,
  createOrder, startPreparation, serveOrder, settleCustomer, closeRestaurant,
} from "../src/engine.mjs";

test("paid customer releases seat, walks to configured exit and departs before restaurant can close", () => {
  let state=createRestaurant({width:6,height:6,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"table",{key:"table",category:"table",width:1,height:1,
    seats:[{key:"north",access:{x:0,y:-1}}]},{x:2,y:2}));
  apply(configureRestaurantExit(state,"exit",{x:5,y:5}));
  apply(addIngredientStock(state,"stock","tomato",1));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival"));
  const customerId=state.customers[0].id;
  apply(assignCustomerToAvailableTable(state,"assign",customerId));
  for(let i=0;i<12 && state.customers[0].status==="walking";i++) apply(advanceSimulation(state,"seat-tick-"+i,1));
  assert.equal(state.customers[0].status,"seated");
  apply(createOrder(state,"order",customerId,{key:"dish",price:9,prepTicks:1,
    ingredients:[{key:"tomato",quantity:1}]}));
  const orderId=state.orders[0].id;
  apply(startPreparation(state,"prepare",orderId));
  apply(advanceSimulation(state,"cook",1));
  apply(serveOrder(state,"serve",orderId));
  apply(settleCustomer(state,"pay",customerId,100));
  assert.equal(state.customers[0].status,"leaving");
  assert.equal(state.customers[0].seatKey,null);
  assert.equal(closeRestaurant(state,"close-early").reason,"active_customers_remain");
  for(let i=0;i<12 && state.customers[0].status==="leaving";i++) apply(advanceSimulation(state,"exit-tick-"+i,1));
  assert.equal(state.customers[0].status,"departed");
  assert.deepEqual(state.customers[0].position,{x:5,y:5});
  apply(closeRestaurant(state,"close-after-exit"));
});

test("exit configuration rejects invalid and furniture-blocked cells", () => {
  let state=createRestaurant({width:4,height:4});
  assert.equal(configureRestaurantExit(state,"outside",{x:4,y:0}).reason,"exit_outside_restaurant_bounds");
  const placed=placeFurniture(state,"block",{key:"block",width:1,height:1},{x:1,y:1});
  assert.equal(placed.accepted,true);
  assert.equal(configureRestaurantExit(placed.state,"blocked",{x:1,y:1}).reason,"exit_blocked_by_furniture");
});
