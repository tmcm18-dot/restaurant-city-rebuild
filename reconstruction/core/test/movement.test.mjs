import test from "node:test";
import assert from "node:assert/strict";
import {createRestaurant,openRestaurant,admitCustomer,placeFurniture,setCustomerDestination,advanceSimulation,seatCustomer} from "../src/engine.mjs";

function setup({width=6,height=6,capacity=4,furniture=[]}={}) {
  let state=createRestaurant({width,height,capacity});
  for (const [index,item] of furniture.entries()) state=placeFurniture(state,"furniture-"+index,item,{x:item.x,y:item.y}).state;
  state=openRestaurant(state,"open").state;
  return {get state(){return state;},apply(result){assert.equal(result.accepted,true,result.reason);state=result.state;}};
}
test("customer receives a deterministic free spawn position",()=>{
  const s=setup({width:3,height:2});
  s.apply(admitCustomer(s.state,"guest-a"));
  s.apply(admitCustomer(s.state,"guest-b"));
  assert.deepEqual(s.state.customers.map(c=>c.position),[{x:0,y:0},{x:1,y:0}]);
});
test("customer moves one cell per simulation tick and arrives at destination",()=>{
  const s=setup();
  s.apply(admitCustomer(s.state,"guest"));
  const id=s.state.customers[0].id;
  s.apply(setCustomerDestination(s.state,"destination",id,{x:3,y:0}));
  assert.equal(s.state.customers[0].status,"walking");
  s.apply(advanceSimulation(s.state,"tick-1",1));
  assert.deepEqual(s.state.customers[0].position,{x:1,y:0});
  assert.equal(s.state.customers[0].status,"walking");
  s.apply(advanceSimulation(s.state,"tick-2",2));
  assert.deepEqual(s.state.customers[0].position,{x:3,y:0});
  assert.equal(s.state.customers[0].status,"waiting");
  assert.equal(s.state.customers[0].movementState,"arrived");
  assert.equal(s.state.customers[0].destination,null);
});
test("customer routes around furniture and never enters its footprint",()=>{
  const s=setup({width:5,height:4,furniture:[{key:"counter",width:1,height:2,x:1,y:0}]});
  s.apply(admitCustomer(s.state,"guest"));
  const id=s.state.customers[0].id;
  s.apply(setCustomerDestination(s.state,"destination",id,{x:3,y:0}));
  for(let i=0;i<8;i++) {
    s.apply(advanceSimulation(s.state,"tick-"+i,1));
    const position=s.state.customers[0].position;
    assert.equal(position.x===1 && position.y<2,false,"customer entered furniture footprint");
  }
  const customer=s.state.customers[0];
  assert.deepEqual(customer.position,{x:3,y:0});
  assert.equal(customer.movementState,"arrived");
  assert.equal(customer.position.x===1 && customer.position.y<2,false);
});
test("rejects inaccessible destinations without changing customer state",()=>{
  const s=setup({width:3,height:3,furniture:[
    {key:"block-a",width:1,height:1,x:1,y:0},
    {key:"block-b",width:1,height:1,x:0,y:1},
    {key:"block-c",width:1,height:1,x:1,y:1}
  ]});
  s.apply(admitCustomer(s.state,"guest"));
  const id=s.state.customers[0].id;
  const result=setCustomerDestination(s.state,"destination",id,{x:2,y:2});
  assert.equal(result.accepted,false);
  assert.equal(result.reason,"route_unavailable");
  assert.equal(s.state.customers[0].status,"waiting");
});
test("rejects movement for seated customers and out-of-bounds targets",()=>{
  const s=setup();
  s.apply(admitCustomer(s.state,"guest"));
  const id=s.state.customers[0].id;
  s.apply(seatCustomer(s.state,"seat",id,"table-1"));
  assert.equal(setCustomerDestination(s.state,"move-seated",id,{x:2,y:2}).reason,"customer_not_available_for_movement");
  assert.equal(setCustomerDestination({...s.state,customers:s.state.customers.map(c=>({...c,status:"waiting"}))},"move-oob",id,{x:99,y:99}).reason,"destination_outside_restaurant_bounds");
});
test("does not spawn two active customers in the same cell",()=>{
  const s=setup({width:1,height:1,capacity:3});
  s.apply(admitCustomer(s.state,"guest-a"));
  assert.equal(admitCustomer(s.state,"guest-b").reason,"no_spawn_cell");
});
