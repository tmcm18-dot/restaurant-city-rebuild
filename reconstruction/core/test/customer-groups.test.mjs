import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, placeFurniture, openRestaurant, admitCustomerGroup,
  assignCustomerGroupToAvailableTable, advanceSimulation,
} from "../src/engine.mjs";

test("party members reserve distinct seats at one table and navigate without overlap", () => {
  let state=createRestaurant({width:8,height:8,capacity:4,queueCapacity:4,customerPatienceTicks:20});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"table",{key:"family-table",category:"table",width:1,height:1,
    seats:[{key:"north",access:{x:0,y:-1}},{key:"east",access:{x:1,y:0}}]},{x:3,y:3}));
  apply(openRestaurant(state,"open"));
  apply(admitCustomerGroup(state,"party-arrival",{size:2,preferences:{cuisine:"grill"}}));
  const groupId=state.customers[0].groupId;
  assert.equal(state.customers.length,2);
  assert.ok(state.customers.every(customer=>customer.groupId===groupId && customer.partySize===2));
  apply(assignCustomerGroupToAvailableTable(state,"party-seat",groupId));
  assert.equal(new Set(state.customers.map(customer=>customer.seatKey)).size,2);
  assert.ok(state.customers.every(customer=>customer.status==="walking" || customer.status==="seated"));
  for(let i=0;i<16 && state.customers.some(customer=>customer.status==="walking");i++) {
    apply(advanceSimulation(state,"party-tick-"+i,1));
    const positions=state.customers.filter(customer=>!["departed","rejected"].includes(customer.status))
      .map(customer=>customer.position.x+","+customer.position.y);
    assert.equal(new Set(positions).size,positions.length);
  }
  assert.ok(state.customers.every(customer=>customer.status==="seated"));
  assert.ok(state.customers.every(customer=>customer.assignedTableId===1));
  assert.equal(assignCustomerGroupToAvailableTable(state,"already-seated",groupId).reason,"customer_group_not_waiting");
});

test("party admission respects restaurant capacity and group seating requires enough table seats", () => {
  let state=createRestaurant({width:6,height:6,capacity:3,queueCapacity:3});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(placeFurniture(state,"small-table",{key:"two-seat-table",category:"table",width:1,height:1,
    seats:[{key:"a",access:{x:0,y:-1}}]},{x:4,y:4}));
  apply(openRestaurant(state,"open"));
  assert.equal(admitCustomerGroup(state,"too-large",{size:4}).reason,"restaurant_at_capacity");
  apply(admitCustomerGroup(state,"party",{size:2}));
  const groupId=state.customers[0].groupId;
  assert.equal(assignCustomerGroupToAvailableTable(state,"not-enough-seats",groupId).reason,"no_available_group_table");
});
