import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, hireEmployee, openRestaurant, admitCustomer,
  setEmployeeDestination, advanceSimulation,
} from "../src/engine.mjs";

test("employees spawn deterministically in distinct free cells", () => {
  let state=createRestaurant({width:6,height:6});
  const first=hireEmployee(state,"hire-1",{role:"waiter"});
  assert.equal(first.accepted,true,first.reason); state=first.state;
  const second=hireEmployee(state,"hire-2",{role:"cook"});
  assert.equal(second.accepted,true,second.reason); state=second.state;
  assert.deepEqual(state.employees.map(item=>item.position),[{x:0,y:0},{x:1,y:0}]);
  assert.notDeepEqual(state.employees[0].position,state.employees[1].position);
});

test("employee movement advances by ticks and avoids customers and other employees", () => {
  let state=createRestaurant({width:7,height:7,capacity:2});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(hireEmployee(state,"hire-waiter",{role:"waiter"}));
  apply(hireEmployee(state,"hire-cook",{role:"cook"}));
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"customer"));
  const employeeId=state.employees[0].id;
  const customerCell=state.customers[0].position;
  apply(setEmployeeDestination(state,"walk-employee",employeeId,{x:6,y:6}));
  assert.equal(state.employees[0].status,"walking");
  for(let i=0;i<20 && state.employees[0].status==="walking";i++) {
    apply(advanceSimulation(state,"tick-"+i,1));
    const positions=[...state.employees.map(item=>item.position),...state.customers
      .filter(item=>!["departed","rejected"].includes(item.status)).map(item=>item.position)];
    assert.equal(new Set(positions.map(p=>p.x+","+p.y)).size,positions.length);
  }
  assert.equal(state.employees[0].status,"idle");
  assert.deepEqual(state.employees[0].position,{x:6,y:6});
  assert.ok(customerCell);
});

test("rejects unsupported employee roles and inaccessible destinations without mutation", () => {
  const state=createRestaurant({width:3,height:3});
  assert.equal(hireEmployee(state,"bad-role",{role:"manager"}).reason,"employee_role_invalid");
  const hired=hireEmployee(state,"hire",{role:"cleaner"});
  assert.equal(hired.accepted,true);
  const result=setEmployeeDestination(hired.state,"blocked",hired.state.employees[0].id,{x:3,y:0});
  assert.equal(result.reason,"destination_outside_restaurant_bounds");
  assert.equal(hired.state.employees[0].status,"idle");
});
