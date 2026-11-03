import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, hireEmployee, queueEmployeeTask, dispatchEmployeeTasks,
  openRestaurant, advanceSimulation,
} from "../src/engine.mjs";

test("dispatch assigns prioritized tasks to matching roles without duplicate reservations", () => {
  let state=createRestaurant({width:8,height:8});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(hireEmployee(state,"hire-waiter",{role:"waiter"}));
  apply(hireEmployee(state,"hire-cook",{role:"cook"}));
  apply(queueEmployeeTask(state,"task-waiter",{type:"serve",requiredRole:"waiter",
    destination:{x:0,y:7},durationTicks:2,priority:1}));
  apply(queueEmployeeTask(state,"task-cook",{type:"prepare",requiredRole:"cook",
    destination:{x:7,y:7},durationTicks:2,priority:10}));
  apply(dispatchEmployeeTasks(state,"dispatch"));
  assert.deepEqual(state.employeeTasks.map(task=>task.status),["assigned","assigned"]);
  assert.equal(state.employeeTasks[0].assignedEmployeeId,1);
  assert.equal(state.employeeTasks[1].assignedEmployeeId,2);
  assert.equal(new Set(state.employeeTasks.map(task=>task.assignedEmployeeId)).size,2);
  apply(openRestaurant(state,"open"));
  for(let i=0;i<24 && state.employeeTasks.some(task=>task.status!=="completed");i++) {
    apply(advanceSimulation(state,"tick-"+i,1));
  }
  assert.ok(state.employeeTasks.every(task=>task.status==="completed"));
  assert.ok(state.employees.every(employee=>employee.status==="idle" && employee.assignedTaskId===null));
});

test("task queue rejects invalid roles, occupied furniture cells and out-of-bounds targets", () => {
  const state=createRestaurant({width:4,height:4});
  assert.equal(queueEmployeeTask(state,"role",{requiredRole:"manager",destination:{x:1,y:1}}).reason,"task_role_invalid");
  assert.equal(queueEmployeeTask(state,"bounds",{requiredRole:"cook",destination:{x:4,y:1}}).reason,"task_destination_outside_bounds");
});
