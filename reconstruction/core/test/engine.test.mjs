import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, openRestaurant, closeRestaurant, placeFurniture,
  addIngredientStock, admitCustomer, seatCustomer, createOrder,
  startPreparation, advanceSimulation, serveOrder, settleCustomer,
} from "../src/engine.mjs";

function setup(open=true) {
  let current=createRestaurant({width:6,height:6,capacity:1});
  const apply=(result)=>{ assert.equal(result.accepted,true,result.reason); current=result.state; };
  if (open) apply(openRestaurant(current,"open-1"));
  return {get state(){return current;},apply};
}
test("creates restaurant with explicit provisional configuration",()=>{
  const s=createRestaurant();
  assert.equal(s.status,"closed");
  assert.equal(s.config.evidenceStatus,"provisional");
  assert.equal(s.tick,0);
});
test("places furniture and rejects collisions and out-of-bounds footprints",()=>{
  let s=createRestaurant({width:4,height:4});
  let r=placeFurniture(s,"p1",{key:"table",width:2,height:1},{x:0,y:0});
  assert.equal(r.accepted,true); s=r.state;
  assert.equal(placeFurniture(s,"p2",{key:"chair",width:1,height:1},{x:1,y:0}).reason,"footprint_collision");
  assert.equal(placeFurniture(s,"p3",{key:"large",width:3,height:2},{x:3,y:3}).reason,"outside_restaurant_bounds");
});
test("layout cannot be modified while restaurant is open",()=>{
  const s=setup();
  assert.equal(placeFurniture(s.state,"layout",{key:"table",width:1,height:1},{x:0,y:0}).reason,"layout_locked_while_open");
});
test("command idempotency prevents duplicate furniture placement",()=>{
  const first=placeFurniture(createRestaurant(),"same-id",{key:"table",width:1,height:1},{x:0,y:0});
  const retry=placeFurniture(first.state,"same-id",{key:"table",width:1,height:1},{x:1,y:0});
  assert.equal(retry.accepted,true); assert.equal(retry.duplicate,true);
  assert.equal(retry.state.furniture.length,1);
});
test("rejects arrivals above configured capacity",()=>{
  const s=setup(); s.apply(admitCustomer(s.state,"customer-1"));
  assert.equal(admitCustomer(s.state,"customer-2").reason,"restaurant_at_capacity");
});
test("executes a complete customer, order, preparation, service and payment cycle",()=>{
  const s=setup(false);
  s.apply(addIngredientStock(s.state,"stock-1","tomato",3));
  s.apply(openRestaurant(s.state,"open-after-stock"));
  s.apply(admitCustomer(s.state,"arrival-1"));
  const customerId=s.state.nextIds.customer-1;
  s.apply(seatCustomer(s.state,"seat-1",customerId,"table-1"));
  s.apply(createOrder(s.state,"order-1",customerId,{key:"test-dish",price:12,prepTicks:2,ingredients:[{key:"tomato",quantity:2}]}));
  const orderId=s.state.nextIds.order-1;
  s.apply(startPreparation(s.state,"prep-1",orderId));
  assert.equal(s.state.inventory.tomato,1);
  assert.equal(serveOrder(s.state,"early-serve",orderId).reason,"order_not_ready");
  s.apply(advanceSimulation(s.state,"tick-1",2));
  s.apply(serveOrder(s.state,"serve-1",orderId));
  s.apply(settleCustomer(s.state,"settle-1",customerId,90));
  assert.equal(s.state.wallet,12);
  assert.equal(s.state.inventory.tomato,1);
  assert.equal(s.state.ledger.length,1);
  assert.equal(s.state.customers[0].status,"departed");
  assert.equal(settleCustomer(s.state,"settle-1",customerId).duplicate,true);
  assert.equal(s.state.ledger.length,1);
});
test("does not consume ingredients when stock is insufficient",()=>{
  const s=setup(); s.apply(admitCustomer(s.state,"arrival"));
  const customerId=s.state.nextIds.customer-1;
  s.apply(seatCustomer(s.state,"seat",customerId,"seat-a"));
  s.apply(createOrder(s.state,"order",customerId,{key:"dish",price:5,prepTicks:1,ingredients:[{key:"missing",quantity:1}]}));
  const orderId=s.state.nextIds.order-1;
  assert.equal(startPreparation(s.state,"prepare",orderId).reason,"insufficient_ingredient_stock");
  assert.equal(s.state.inventory.missing,undefined);
  assert.equal(s.state.orders[0].status,"queued");
});
test("cannot close restaurant with active customers",()=>{
  const s=setup(); s.apply(admitCustomer(s.state,"arrival"));
  assert.equal(closeRestaurant(s.state,"close").reason,"active_customers_remain");
});
test("invalid satisfaction does not commit payment or ledger",()=>{
  const s=setup(false); s.apply(addIngredientStock(s.state,"stock","x",1)); s.apply(openRestaurant(s.state,"open-after-stock")); s.apply(admitCustomer(s.state,"arrival"));
  const customerId=s.state.nextIds.customer-1;
  s.apply(seatCustomer(s.state,"seat",customerId,"seat-a"));
  s.apply(createOrder(s.state,"order",customerId,{key:"dish",price:7,prepTicks:0,ingredients:[{key:"x",quantity:1}]}));
  const orderId=s.state.nextIds.order-1;
  s.apply(startPreparation(s.state,"prep",orderId));
  s.apply(advanceSimulation(s.state,"tick",1));
  s.apply(serveOrder(s.state,"serve",orderId));
  assert.equal(settleCustomer(s.state,"bad-settle",customerId,101).reason,"satisfaction_out_of_range");
  assert.equal(s.state.wallet,0); assert.equal(s.state.ledger.length,0);
});
