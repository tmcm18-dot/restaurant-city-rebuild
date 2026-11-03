/**
 * Independent Restaurant City reconstruction core.
 * Proposed rules for the new implementation, not recovered Playfish source.
 */
import {findPath} from "./navigation.mjs";

export function createRestaurant(config = {}) {
  const width = integer(config.width ?? 12, "width", 1);
  const height = integer(config.height ?? 12, "height", 1);
  const capacity = integer(config.capacity ?? 8, "capacity", 1);
  return {
    schemaVersion: 1,
    config: { profileKey: config.profileKey ?? "reconstruction-default-v1",
      evidenceStatus: config.evidenceStatus ?? "provisional", width, height, capacity,
      currency: config.currency ?? "GP", exitPoint: config.exitPoint ? {x:integer(config.exitPoint.x,"exitPoint.x"),y:integer(config.exitPoint.y,"exitPoint.y")} : null,
      customerPatienceTicks:integer(config.customerPatienceTicks ?? 20,"customerPatienceTicks",1),
      queueCapacity:integer(config.queueCapacity ?? 10,"queueCapacity",1) },
    tick: 0, status: "closed", wallet: 0, inventory: {}, furniture: [],
    customers: [], employees: [], orders: [], ledger: [], processedCommands: [],
    nextIds: { furniture: 1, customer: 1, employee: 1, order: 1, ledger: 1 },
  };
}
function integer(value, name, min = 0) {
  if (!Number.isSafeInteger(value) || value < min) throw new TypeError(name + " must be a safe integer >= " + min);
  return value;
}
function amount(value, name, min = 0) {
  if (!Number.isFinite(value) || value < min) throw new TypeError(name + " must be a finite number >= " + min);
  return value;
}
function command(state, commandId, mutate) {
  if (!commandId || typeof commandId !== "string") return { state, accepted: false, reason: "command_id_required" };
  if (state.processedCommands.includes(commandId)) return { state, accepted: true, duplicate: true, reason: "already_processed" };
  const next = structuredClone(state);
  const result = mutate(next);
  if (result !== true) return { state, accepted: false, reason: result };
  next.processedCommands.push(commandId);
  return { state: next, accepted: true };
}
export function openRestaurant(state, id) {
  return command(state, id, (n) => { if (n.status !== "closed") return "restaurant_not_closed"; n.status = "open"; return true; });
}
export function configureRestaurantExit(state, id, point) {
  return command(state, id, (n) => {
    if (n.status !== "closed") return "exit_configuration_requires_closed_restaurant";
    const x=integer(point?.x,"exit.x"), y=integer(point?.y,"exit.y");
    if (x>=n.config.width || y>=n.config.height) return "exit_outside_restaurant_bounds";
    if (n.furniture.some((item)=>item.cells.includes(x+","+y))) return "exit_blocked_by_furniture";
    n.config.exitPoint={x,y}; return true;
  });
}

export function closeRestaurant(state, id) {
  return command(state, id, (n) => {
    if (n.status !== "open") return "restaurant_not_open";
    if (n.customers.some((c) => !["departed", "rejected"].includes(c.status))) return "active_customers_remain";
    n.status = "closed"; return true;
  });
}
export function placeFurniture(state, id, item, pos) {
  return command(state, id, (n) => {
    if (n.status !== "closed") return "layout_locked_while_open";
    if (!item?.key) return "item_key_required";
    const w = integer(item.width, "item.width", 1), h = integer(item.height, "item.height", 1);
    const rotation = pos.rotation ?? 0;
    if (![0,90,180,270].includes(rotation)) return "invalid_rotation";
    const fw = rotation % 180 === 0 ? w : h, fh = rotation % 180 === 0 ? h : w;
    const x = integer(pos.x, "position.x"), y = integer(pos.y, "position.y");
    if (x + fw > n.config.width || y + fh > n.config.height) return "outside_restaurant_bounds";
    const cells = [];
    for (let dx=0; dx<fw; dx++) for (let dy=0; dy<fh; dy++) cells.push((x+dx)+","+(y+dy));
    const occupied = new Set(n.furniture.flatMap((p) => p.cells));
    if (cells.some((cell) => occupied.has(cell))) return "footprint_collision";
    const seats = (item.seats ?? []).map((seat, index) => {
      if (!seat?.key || !seat.access || !Number.isSafeInteger(seat.access.x) || !Number.isSafeInteger(seat.access.y)) {
        throw new TypeError("table seats require key and integer access offsets");
      }
      const access = { x: x + seat.access.x, y: y + seat.access.y };
      if (access.x < 0 || access.y < 0 || access.x >= n.config.width || access.y >= n.config.height ||
          cells.includes(access.x + "," + access.y)) throw new TypeError("seat access must be a free in-bounds cell");
      return { key: String(seat.key), access, index };
    });
    if (new Set(seats.map((seat) => seat.key)).size !== seats.length) return "duplicate_seat_key";
    const category=item.category ?? "unknown";
    const stationType=category==="station" ? String(item.stationType ?? "kitchen") : null;
    const stationCapacity=category==="station" ? integer(item.stationCapacity ?? 1,"item.stationCapacity",1) : null;
    let workAccess=null;
    if(category==="station" && item.workAccess){
      if(!Number.isSafeInteger(item.workAccess.x)||!Number.isSafeInteger(item.workAccess.y)) return "station_work_access_offset_invalid";
      workAccess={x:x+item.workAccess.x,y:y+item.workAccess.y};
      const accessKey=workAccess.x+","+workAccess.y;
      if(workAccess.x<0||workAccess.y<0||workAccess.x>=n.config.width||workAccess.y>=n.config.height||cells.includes(accessKey)) return "station_work_access_outside_bounds";
      if(occupied.has(accessKey)) return "station_work_access_blocked";
    }
    n.furniture.push({ id:n.nextIds.furniture++, itemKey:item.key, x,y,rotation,width:fw,height:fh,cells,category, seats,
      stationType,stationCapacity,workAccess,activeOrderIds:category==="station" ? [] : undefined });
    return true;
  });
}
export function addIngredientStock(state, id, ingredientKey, quantity) {
  return command(state, id, (n) => {
    if (n.status !== "closed") return "stock_adjustment_requires_closed_restaurant";
    if (!ingredientKey) return "ingredient_key_required";
    amount(quantity, "quantity");
    if (quantity === 0) return "quantity_must_be_positive";
    n.inventory[ingredientKey] = (n.inventory[ingredientKey] ?? 0) + quantity;
    return true;
  });
}
function findSpawnPosition(state) {
  const occupied = new Set(state.furniture.flatMap((item) => item.cells));
  for (const customer of state.customers) {
    if (customer.position && !["departed","rejected"].includes(customer.status)) occupied.add(customer.position.x + "," + customer.position.y);
  }
  for (const employee of state.employees ?? []) {
    if (employee.position && employee.status !== "departed") occupied.add(employee.position.x + "," + employee.position.y);
  }
  for (let y=0; y<state.config.height; y++) {
    for (let x=0; x<state.config.width; x++) if (!occupied.has(x + "," + y)) return {x,y};
  }
  return null;
}
export function admitCustomer(state, id, customer = {}) {
  return command(state, id, (n) => {
    if (n.status !== "open") return "restaurant_not_open";
    const active = n.customers.filter((c) => !["departed","rejected"].includes(c.status)).length;
    if (active >= n.config.capacity) return "restaurant_at_capacity";
    const waiting = n.customers.filter((c) => c.status==="waiting").length;
    if (waiting >= n.config.queueCapacity) return "queue_at_capacity";
    const position = findSpawnPosition(n);
    if (!position) return "no_spawn_cell";
    n.customers.push({ id:n.nextIds.customer++, externalKey:customer.externalKey ?? null,
      status:"waiting", arrivedAtTick:n.tick, seatKey:null, satisfaction:null,
      patienceRemainingTicks:integer(customer.patienceTicks ?? n.config.customerPatienceTicks,"customer.patienceTicks",1),
      preferences:structuredClone(customer.preferences ?? {}), waitTicks:0, queuePosition:waiting+1,
      position, destination:null, route:[], movementState:"idle", movementFailure:null });
    return true;
  });
}

export function admitCustomerGroup(state, id, group = {}) {
  return command(state, id, (n) => {
    if (n.status !== "open") return "restaurant_not_open";
    const size=integer(group.size ?? 2,"group.size",2);
    const active=n.customers.filter((customer)=>!["departed","rejected"].includes(customer.status)).length;
    if (active+size>n.config.capacity) return "restaurant_at_capacity";
    const waiting=n.customers.filter((customer)=>customer.status==="waiting").length;
    if (waiting+size>n.config.queueCapacity) return "queue_at_capacity";
    n.nextIds.group ??= 1;
    const groupId=n.nextIds.group++;
    const patience=integer(group.patienceTicks ?? n.config.customerPatienceTicks,"group.patienceTicks",1);
    for (let index=0;index<size;index++) {
      const position=findSpawnPosition(n);
      if (!position) return "no_spawn_cell";
      n.customers.push({id:n.nextIds.customer++,externalKey:null,groupId,groupIndex:index,
        partySize:size,preferences:structuredClone(group.preferences ?? {}),
        status:"waiting",arrivedAtTick:n.tick,seatKey:null,satisfaction:null,
        patienceRemainingTicks:patience,waitTicks:0,queuePosition:waiting+index+1,
        position,destination:null,route:[],movementState:"idle",movementFailure:null});
    }
    return true;
  });
}

export function seatCustomer(state, id, customerId, seatKey) {
  return command(state, id, (n) => {
    const c=n.customers.find((x)=>x.id===customerId);
    if (!c) return "customer_not_found";
    if (c.status!=="waiting") return "customer_not_waiting";
    if (!seatKey) return "seat_key_required";
    if (n.customers.some((x)=>x.seatKey===seatKey && !["departed","rejected"].includes(x.status))) return "seat_occupied";
    c.status="seated"; c.seatKey=seatKey; c.assignedSeatKey=seatKey; c.queuePosition=null; return true;
  });
}

/**
 * Reserve a configured table seat and route the customer to its access cell.
 * Seat offsets are supplied by the item definition; no historical layout is inferred.
 */
export function assignCustomerToAvailableTable(state, id, customerId) {
  return command(state, id, (n) => {
    const customer = n.customers.find((item) => item.id === customerId);
    if (!customer) return "customer_not_found";
    if (customer.status !== "waiting") return "customer_not_waiting";
    const reserved = new Set(n.customers.filter((item) => item.id !== customerId &&
      item.seatKey && !["departed", "rejected"].includes(item.status)).map((item) => item.seatKey));
    const candidates = n.furniture.filter((item) => item.category === "table")
      .sort((a,b) => a.id-b.id)
      .flatMap((table) => (table.seats ?? []).map((seat) => ({
        seatKey: table.id + ":" + seat.key, access: seat.access, tableId: table.id
      })));
    const chosen = candidates.find((seat) => !reserved.has(seat.seatKey));
    if (!chosen) return "no_available_table_seat";
    const blocked = n.furniture.flatMap((item) => item.cells.map((cell) => {
      const [x,y] = cell.split(",").map(Number); return {x,y};
    }));
    for (const other of n.customers) if (other.id !== customerId && other.position &&
      !["departed","rejected"].includes(other.status)) blocked.push(other.position);
    for (const employee of n.employees ?? []) if (employee.position && employee.status!=="departed") blocked.push(employee.position);
    const path = findPath({width:n.config.width,height:n.config.height,start:customer.position,
      goal:chosen.access,blocked});
    if (!path) return "table_access_route_unavailable";
    customer.seatKey = chosen.seatKey;
    customer.assignedSeatKey = chosen.seatKey;
    customer.queuePosition = null;
    customer.assignedTableId = chosen.tableId;
    customer.destination = {...chosen.access};
    customer.route = path.slice(1);
    customer.status = "walking";
    customer.movementState = path.length === 1 ? "arrived" : "walking";
    customer.movementFailure = null;
    if (path.length === 1) {
      customer.status = "seated"; customer.destination = null; customer.route = [];
    }
    return true;
  });
}


export function assignCustomerGroupToAvailableTable(state, id, groupId) {
  return command(state, id, (n) => {
    const members=n.customers.filter((customer)=>customer.groupId===groupId && customer.status==="waiting")
      .sort((a,b)=>a.groupIndex-b.groupIndex);
    if (!members.length) return "customer_group_not_waiting";
    const reserved=new Set(n.customers.filter((customer)=>customer.seatKey &&
      !["departed","rejected"].includes(customer.status)).map((customer)=>customer.seatKey));
    const tables=n.furniture.filter((item)=>item.category==="table").sort((a,b)=>a.id-b.id);
    let chosen=null;
    for (const table of tables) {
      const seats=(table.seats ?? []).filter((seat)=>!reserved.has(table.id+":"+seat.key));
      if (seats.length<members.length) continue;
      const plans=[],accessReservations=[];
      let valid=true;
      for (let index=0;index<members.length;index++) {
        const member=members[index],seat=seats[index];
        const blocked=n.furniture.flatMap((item)=>item.cells.map((cell)=>{
          const [x,y]=cell.split(",").map(Number); return {x,y};
        }));
        for (const other of n.customers) if (!members.some((candidate)=>candidate.id===other.id) &&
          other.position && !["departed","rejected"].includes(other.status)) blocked.push(other.position);
        for (const employee of n.employees ?? []) if (employee.position && employee.status!=="departed") blocked.push(employee.position);
        blocked.push(...accessReservations);
        const path=findPath({width:n.config.width,height:n.config.height,start:member.position,goal:seat.access,blocked});
        if (!path) { valid=false; break; }
        plans.push({member,seat,path});
        accessReservations.push(seat.access);
      }
      if (valid) { chosen={table,plans}; break; }
    }
    if (!chosen) return "no_available_group_table";
    for (const {member,seat,path} of chosen.plans) {
      const seatKey=chosen.table.id+":"+seat.key;
      member.seatKey=seatKey; member.assignedSeatKey=seatKey;
      member.assignedTableId=chosen.table.id; member.queuePosition=null;
      member.destination=path.length===1 ? null : {...seat.access};
      member.route=path.slice(1);
      member.status=path.length===1 ? "seated" : "walking";
      member.movementState=path.length===1 ? "arrived" : "walking";
      member.movementFailure=null;
    }
    return true;
  });
}

export function setCustomerDestination(state, id, customerId, destination) {
  return command(state, id, (n) => {
    const customer=n.customers.find((item)=>item.id===customerId);
    if (!customer) return "customer_not_found";
    if (!["waiting","walking"].includes(customer.status)) return "customer_not_available_for_movement";
    const x=integer(destination?.x,"destination.x"), y=integer(destination?.y,"destination.y");
    if (x>=n.config.width || y>=n.config.height) return "destination_outside_restaurant_bounds";
    const blocked=n.furniture.flatMap((item)=>item.cells.map((cell)=>{const [cx,cy]=cell.split(",").map(Number);return {x:cx,y:cy};}));
    for (const other of n.customers) if (other.id!==customerId && other.position && !["departed","rejected"].includes(other.status)) blocked.push(other.position);
    for (const employee of n.employees ?? []) if (employee.position && employee.status!=="departed") blocked.push(employee.position);
    const path=findPath({width:n.config.width,height:n.config.height,start:customer.position,goal:{x,y},blocked});
    if (!path) return "route_unavailable";
    customer.destination={x,y}; customer.route=path.slice(1);
    customer.status="walking"; customer.movementState="walking"; customer.movementFailure=null;
    return true;
  });
}
function advanceCustomerMovement(state) {
  const moving=state.customers.filter((customer)=>["walking","leaving"].includes(customer.status) && customer.destination).sort((a,b)=>a.id-b.id);
  for (const customer of moving) {
    const blocked=state.furniture.flatMap((item)=>item.cells.map((cell)=>{const [x,y]=cell.split(",").map(Number);return {x,y};}));
    for (const other of state.customers) if (other.id!==customer.id && other.position && !["departed","rejected"].includes(other.status)) blocked.push(other.position);
    for (const employee of state.employees ?? []) if (employee.position && employee.status!=="departed") blocked.push(employee.position);
    let route=Array.isArray(customer.route) ? customer.route : [];
    const next=route[0];
    if (!next || blocked.some((cell)=>cell.x===next.x && cell.y===next.y)) {
      const path=findPath({width:state.config.width,height:state.config.height,start:customer.position,goal:customer.destination,blocked});
      if (!path) {
        if (customer.status==="leaving") {
          customer.route=[]; customer.movementState="blocked"; customer.movementFailure="route_unavailable";
          continue;
        }
        customer.status="waiting"; customer.destination=null; customer.route=[];
        customer.seatKey=null; customer.assignedSeatKey=null; customer.assignedTableId=null;
        customer.movementState="blocked"; customer.movementFailure="route_unavailable";
        continue;
      }
      route=path.slice(1);
    }
    if (route.length===0) {
      customer.status=customer.status==="leaving" ? "departed" : (customer.assignedSeatKey ? "seated" : "waiting"); customer.destination=null; customer.route=[];
      customer.movementState="arrived"; customer.movementFailure=null;
      continue;
    }
    customer.position=route[0]; customer.route=route.slice(1);
    if (customer.position.x===customer.destination.x && customer.position.y===customer.destination.y) {
      customer.status=customer.status==="leaving" ? "departed" : (customer.assignedSeatKey ? "seated" : "waiting"); customer.destination=null; customer.route=[];
      customer.movementState="arrived"; customer.movementFailure=null;
    }
  }
}

export function hireEmployee(state, id, employee = {}) {
  return command(state, id, (n) => {
    if (n.status !== "closed") return "employee_hiring_requires_closed_restaurant";
    if (!["waiter","cook","cleaner"].includes(employee.role)) return "employee_role_invalid";
    const position = findSpawnPosition(n);
    if (!position) return "no_spawn_cell";
    n.employees ??= [];
    n.nextIds.employee ??= n.employees.length + 1;
    n.employees.push({id:n.nextIds.employee++, role:employee.role, status:"idle",
      position, destination:null, route:[], movementState:"idle", movementFailure:null});
    return true;
  });
}
export function setEmployeeDestination(state, id, employeeId, destination) {
  return command(state, id, (n) => {
    const employee=n.employees.find((item)=>item.id===employeeId);
    if (!employee) return "employee_not_found";
    if (!["idle","walking","blocked"].includes(employee.status)) return "employee_not_available_for_movement";
    const x=integer(destination?.x,"destination.x"), y=integer(destination?.y,"destination.y");
    if (x>=n.config.width || y>=n.config.height) return "destination_outside_restaurant_bounds";
    const blocked=n.furniture.flatMap((item)=>item.cells.map((cell)=>{
      const [cx,cy]=cell.split(",").map(Number); return {x:cx,y:cy};
    }));
    for (const customer of n.customers) if (customer.position &&
      !["departed","rejected"].includes(customer.status)) blocked.push(customer.position);
    for (const other of n.employees) if (other.id!==employeeId && other.position &&
      other.status!=="departed") blocked.push(other.position);
    const path=findPath({width:n.config.width,height:n.config.height,start:employee.position,goal:{x,y},blocked});
    if (!path) return "route_unavailable";
    employee.destination={x,y}; employee.route=path.slice(1);
    employee.status=path.length===1 ? "idle" : "walking";
    employee.movementState=path.length===1 ? "arrived" : "walking";
    employee.movementFailure=null;
    return true;
  });
}
function advanceEmployeeMovement(state) {
  const employees=state.employees ?? [];
  const moving=employees.filter((employee)=>employee.status==="walking" && employee.destination)
    .sort((a,b)=>a.id-b.id);
  for (const employee of moving) {
    const blocked=state.furniture.flatMap((item)=>item.cells.map((cell)=>{
      const [x,y]=cell.split(",").map(Number); return {x,y};
    }));
    for (const customer of state.customers) if (customer.position &&
      !["departed","rejected"].includes(customer.status)) blocked.push(customer.position);
    for (const other of state.employees) if (other.id!==employee.id && other.position &&
      other.status!=="departed") blocked.push(other.position);
    let route=Array.isArray(employee.route) ? employee.route : [];
    if (!route[0] || blocked.some((cell)=>cell.x===route[0].x && cell.y===route[0].y)) {
      const path=findPath({width:state.config.width,height:state.config.height,start:employee.position,
        goal:employee.destination,blocked});
      if (!path) {
        const assignedOrderId=employee.assignedOrderId;
        employee.status=assignedOrderId?"idle":"blocked"; employee.destination=null; employee.route=[];
        employee.movementState="blocked"; employee.movementFailure="route_unavailable";
        if(assignedOrderId){
          const order=state.orders.find((item)=>item.id===assignedOrderId);
          if(order&&order.status==="awaiting_cook"){order.assignedCookId=null;order.cookStatus="blocked";}
          employee.assignedOrderId=null;
        }
        continue;
      }
      route=path.slice(1);
    }
    if (!route.length) {
      employee.status="idle"; employee.destination=null; employee.route=[];
      employee.movementState="arrived"; employee.movementFailure=null;
      continue;
    }
    employee.position=route[0]; employee.route=route.slice(1);
    if (employee.position.x===employee.destination.x && employee.position.y===employee.destination.y) {
      employee.status=(employee.assignedTaskId||employee.assignedOrderId) ? "working" : "idle";
      employee.destination=null; employee.route=[];
      employee.movementState="arrived"; employee.movementFailure=null;
      if(employee.assignedOrderId){
        const order=state.orders.find((item)=>item.id===employee.assignedOrderId);
        if(order&&order.status==="awaiting_cook"){
          order.status="preparing";order.startedAtTick=state.tick;order.readyAtTick=state.tick+order.prepTicks;order.cookStatus="working";
        }
      }
    }
  }
}


export function queueEmployeeTask(state, id, task = {}) {
  return command(state, id, (n) => {
    if (!["waiter","cook","cleaner"].includes(task.requiredRole)) return "task_role_invalid";
    const x=integer(task.destination?.x,"task.destination.x"), y=integer(task.destination?.y,"task.destination.y");
    if (x>=n.config.width || y>=n.config.height) return "task_destination_outside_bounds";
    if (n.furniture.some((item)=>item.cells.includes(x+","+y))) return "task_destination_blocked_by_furniture";
    const durationTicks=integer(task.durationTicks ?? 1,"task.durationTicks",1);
    const priority=integer(task.priority ?? 0,"task.priority",0);
    n.employeeTasks ??= [];
    n.nextIds.employeeTask ??= n.employeeTasks.length+1;
    n.employeeTasks.push({id:n.nextIds.employeeTask++,type:String(task.type ?? "service"),
      requiredRole:task.requiredRole,destination:{x,y},durationTicks,remainingTicks:durationTicks,
      priority,status:"queued",assignedEmployeeId:null,createdAtTick:n.tick,startedAtTick:null,completedAtTick:null});
    return true;
  });
}
export function dispatchEmployeeTasks(state, id) {
  return command(state, id, (n) => {
    n.employeeTasks ??= [];
    n.employees ??= [];
    const tasks=n.employeeTasks.filter((task)=>task.status==="queued")
      .sort((a,b)=>b.priority-a.priority || a.id-b.id);
    const employees=n.employees.filter((employee)=>employee.status==="idle" && !employee.assignedTaskId)
      .sort((a,b)=>a.id-b.id);
    const reserved=new Set(n.employeeTasks.filter((task)=>["assigned","in_progress"].includes(task.status))
      .map((task)=>task.destination.x+","+task.destination.y));
    for (const task of tasks) {
      const employee=employees.find((candidate)=>candidate.role===task.requiredRole);
      if (!employee) continue;
      const blocked=n.furniture.flatMap((item)=>item.cells.map((cell)=>{
        const [x,y]=cell.split(",").map(Number); return {x,y};
      }));
      for (const customer of n.customers) if (customer.position &&
        !["departed","rejected"].includes(customer.status)) blocked.push(customer.position);
      for (const other of n.employees) if (other.id!==employee.id && other.position &&
        other.status!=="departed") blocked.push(other.position);
      for (const key of reserved) { const [x,y]=key.split(",").map(Number); blocked.push({x,y}); }
      const path=findPath({width:n.config.width,height:n.config.height,start:employee.position,
        goal:task.destination,blocked});
      if (!path) continue;
      employee.assignedTaskId=task.id;
      employee.destination={...task.destination};
      employee.route=path.slice(1);
      employee.status=path.length===1 ? "working" : "walking";
      employee.movementState=path.length===1 ? "arrived" : "walking";
      task.status=path.length===1 ? "in_progress" : "assigned";
      if (path.length===1) task.startedAtTick=n.tick;
      task.assignedEmployeeId=employee.id;
      reserved.add(task.destination.x+","+task.destination.y);
      employees.splice(employees.indexOf(employee),1);
    }
    return true;
  });
}
function advanceEmployeeTasks(state) {
  for (const task of state.employeeTasks ?? []) {
    if (task.status==="assigned") {
      const employee=(state.employees ?? []).find((item)=>item.id===task.assignedEmployeeId);
      if (employee?.status==="working") { task.status="in_progress"; task.startedAtTick=state.tick; }
    }
    if (task.status!=="in_progress") continue;
    task.remainingTicks=Math.max(0,task.remainingTicks-1);
    if (task.remainingTicks===0) {
      task.status="completed"; task.completedAtTick=state.tick;
      const employee=(state.employees ?? []).find((item)=>item.id===task.assignedEmployeeId);
      if (employee) {
        employee.status="idle"; employee.assignedTaskId=null;
        employee.destination=null; employee.route=[];
        employee.movementState="task_completed";
      }
    }
  }
}


export function evaluateCustomerRecipePreference(customer, recipe) {
  const preferences=customer.preferences ?? {};
  const ingredientKeys=(recipe.ingredients ?? []).map((item)=>String(item.key));
  const avoided=(preferences.avoidIngredients ?? []).map(String);
  const conflicts=ingredientKeys.filter((key)=>avoided.includes(key));
  if (conflicts.length) return {accepted:false,score:-100,conflicts,matchedTags:[]};
  let score=0;
  const reasons=[];
  if (preferences.preferredCuisine && recipe.cuisine) {
    if (String(preferences.preferredCuisine).toLowerCase()===String(recipe.cuisine).toLowerCase()) {
      score+=10; reasons.push("preferred_cuisine_match");
    } else { score-=5; reasons.push("preferred_cuisine_mismatch"); }
  }
  const tags=(recipe.tags ?? []).map(String);
  const matchedTags=(preferences.preferredTags ?? []).map(String).filter((tag)=>tags.includes(tag));
  score+=matchedTags.length*5;
  if (matchedTags.length) reasons.push("preferred_tags_match");
  const dislikedTags=(preferences.dislikedTags ?? []).map(String).filter((tag)=>tags.includes(tag));
  score-=dislikedTags.length*5;
  if (dislikedTags.length) reasons.push("disliked_tags_match");
  return {accepted:true,score,conflicts:[],matchedTags,reasons};
}

export function createOrder(state, id, customerId, recipe) {
  return command(state, id, (n) => {
    const c=n.customers.find((x)=>x.id===customerId);
    if (!c) return "customer_not_found";
    if (c.status!=="seated") return "customer_not_seated";
    if (!recipe?.key || !Array.isArray(recipe.ingredients) || recipe.ingredients.length===0) return "recipe_definition_invalid";
    const price=amount(recipe.price,"recipe.price");
    if (price===0) return "recipe_price_must_be_positive";
    const preferenceEvaluation=evaluateCustomerRecipePreference(c,recipe);
    if (!preferenceEvaluation.accepted) return "recipe_conflicts_with_customer_preferences";
    n.orders.push({ id:n.nextIds.order++, customerId, recipeKey:recipe.key, stationType:String(recipe.stationType ?? "kitchen"),
      preferenceEvaluation,
      ingredients:recipe.ingredients.map((e)=>({key:e.key,quantity:amount(e.quantity,"ingredient.quantity")})),
      price,prepTicks:integer(recipe.prepTicks ?? 0,"recipe.prepTicks"),status:"queued",stationFurnitureId:null,queuedForStation:false,queueRequestedAtTick:null,
      startedAtTick:null,readyAtTick:null,servedAtTick:null });
    c.status="ordered"; return true;
  });
}
export function startPreparation(state, id, orderId) {
  return command(state, id, (n) => {
    const o=n.orders.find((x)=>x.id===orderId);
    if (!o) return "order_not_found";
    if (o.status!=="queued") return "order_not_queued";
    for (const i of o.ingredients) if ((n.inventory[i.key] ?? 0)<i.quantity) return "insufficient_ingredient_stock";
    const stations=n.furniture.filter((item)=>item.category==="station" && item.stationType===o.stationType)
      .sort((a,b)=>a.id-b.id);
    if (n.furniture.some((item)=>item.category==="station") && !stations.length) return "station_type_unavailable";
    let station=null;
    if (stations.length) {
      station=stations.find((item)=>(item.activeOrderIds ?? []).length < item.stationCapacity);
      if (!station) return "station_busy";
    }
    for (const i of o.ingredients) n.inventory[i.key]-=i.quantity;
    o.queuedForStation=false;
    if (station) { station.activeOrderIds ??= []; station.activeOrderIds.push(o.id); o.stationFurnitureId=station.id; }
    if(station?.workAccess){
      o.status="awaiting_cook"; o.startedAtTick=null; o.readyAtTick=null;
      assignCooksToStations(n);
    }else{
      o.status="preparing"; o.startedAtTick=n.tick; o.readyAtTick=n.tick+o.prepTicks;
    }
    return true;
  });
}

export function queuePreparation(state, id, orderId) {
  return command(state, id, (n) => {
    const order=n.orders.find((item)=>item.id===orderId);
    if (!order) return "order_not_found";
    if (order.status!=="queued") return "order_not_queued";
    const stations=n.furniture.filter((item)=>item.category==="station" && item.stationType===order.stationType);
    if (!stations.length) return "station_type_unavailable";
    const reserved={};
    for (const queued of n.orders.filter((item)=>item.status==="queued" && item.queuedForStation)) {
      for (const ingredient of queued.ingredients) reserved[ingredient.key]=(reserved[ingredient.key]??0)+ingredient.quantity;
    }
    for (const ingredient of order.ingredients) {
      if ((n.inventory[ingredient.key]??0)-(reserved[ingredient.key]??0)<ingredient.quantity) return "insufficient_ingredient_stock";
    }
    order.queuedForStation=true; order.queueRequestedAtTick=n.tick;
    return true;
  });
}
function advanceStationQueues(state) {
  const queued=state.orders.filter((order)=>order.status==="queued" && order.queuedForStation)
    .sort((a,b)=>(a.queueRequestedAtTick??0)-(b.queueRequestedAtTick??0) || a.id-b.id);
  for (const order of queued) {
    const stations=state.furniture.filter((item)=>item.category==="station" && item.stationType===order.stationType)
      .sort((a,b)=>a.id-b.id);
    const station=stations.find((item)=>(item.activeOrderIds ?? []).length < item.stationCapacity);
    if (!station) continue;
    if (order.ingredients.some((ingredient)=>(state.inventory[ingredient.key]??0)<ingredient.quantity)) continue;
    for (const ingredient of order.ingredients) state.inventory[ingredient.key]-=ingredient.quantity;
    station.activeOrderIds ??= [];
    station.activeOrderIds.push(order.id);
    order.stationFurnitureId=station.id;
    order.queuedForStation=false;
    if(station.workAccess){
      order.status="awaiting_cook";
      order.startedAtTick=null;
      order.readyAtTick=null;
    }else{
      order.status="preparing";
      order.startedAtTick=state.tick;
      order.readyAtTick=state.tick+order.prepTicks;
    }
  }
}


function assignCooksToStations(state) {
  const waiting=state.orders.filter((order)=>order.status==="awaiting_cook" && order.stationFurnitureId)
    .sort((a,b)=>(a.startedAtTick??0)-(b.startedAtTick??0)||a.id-b.id);
  const reserved=new Set((state.employees??[]).filter((employee)=>employee.destination)
    .map((employee)=>employee.destination.x+","+employee.destination.y));
  for(const order of waiting){
    const station=state.furniture.find((item)=>item.id===order.stationFurnitureId);
    if(!station?.workAccess)continue;
    const destination=station.workAccess,key=destination.x+","+destination.y;
    if(reserved.has(key))continue;
    const cook=(state.employees??[]).filter((employee)=>employee.role==="cook"&&employee.status==="idle"&&!employee.assignedTaskId&&!employee.assignedOrderId)
      .sort((a,b)=>a.id-b.id)[0];
    if(!cook)continue;
    const blocked=state.furniture.flatMap((item)=>item.cells.map((cell)=>{
      const [x,y]=cell.split(",").map(Number);return {x,y};
    }));
    for(const customer of state.customers)if(customer.position&&!["departed","rejected"].includes(customer.status))blocked.push(customer.position);
    for(const other of state.employees)if(other.id!==cook.id&&other.position&&other.status!=="departed")blocked.push(other.position);
    for(const cell of reserved){const [x,y]=cell.split(",").map(Number);blocked.push({x,y});}
    const path=findPath({width:state.config.width,height:state.config.height,start:cook.position,goal:destination,blocked});
    if(!path)continue;
    cook.assignedOrderId=order.id;
    cook.destination={...destination};
    cook.route=path.slice(1);
    cook.status=path.length===1?"working":"walking";
    cook.movementState=path.length===1?"arrived":"walking";
    cook.movementFailure=null;
    order.assignedCookId=cook.id;
    order.cookStatus=path.length===1?"working":"walking";
    reserved.add(key);
    if(path.length===1){
      order.status="preparing";order.startedAtTick=state.tick;order.readyAtTick=state.tick+order.prepTicks;
    }
  }
}

function advanceCustomerBehavior(state) {
  const waiting=state.customers.filter((customer)=>customer.status==="waiting")
    .sort((a,b)=>a.arrivedAtTick-b.arrivedAtTick || a.id-b.id);
  waiting.forEach((customer,index)=>{
    customer.queuePosition=index+1;
    customer.waitTicks=(customer.waitTicks??0)+1;
    customer.patienceRemainingTicks=Math.max(0,(customer.patienceRemainingTicks??state.config.customerPatienceTicks)-1);
    if (customer.patienceRemainingTicks===0) {
      customer.status="rejected"; customer.queuePosition=null;
      customer.movementState="patience_expired";
      customer.movementFailure="patience_expired";
    }
  });
}

export function advanceSimulation(state, id, ticks=1) {
  return command(state, id, (n) => {
    if (n.status!=="open") return "restaurant_not_open";
    integer(ticks,"ticks",1);
    for (let step=0; step<ticks; step++) {
      n.tick++;
      for (const o of n.orders) if (o.status==="preparing" && o.readyAtTick!==null && o.readyAtTick<=n.tick) {
        o.status="ready";o.cookStatus="completed";
        if (o.stationFurnitureId) {
          const station=n.furniture.find((item)=>item.id===o.stationFurnitureId);
          if (station) station.activeOrderIds=(station.activeOrderIds ?? []).filter((id)=>id!==o.id);
        }
        if(o.assignedCookId){
          const cook=n.employees.find((employee)=>employee.id===o.assignedCookId);
          if(cook){cook.status="idle";cook.assignedOrderId=null;cook.destination=null;cook.route=[];cook.movementState="task_completed";}
          o.assignedCookId=null;
        }
      }
      advanceStationQueues(n);
      assignCooksToStations(n);
      advanceCustomerMovement(n);
      advanceCustomerBehavior(n);
      advanceEmployeeMovement(n);
      advanceEmployeeTasks(n);
    }
    return true;
  });
}
export function serveOrder(state, id, orderId) {
  return command(state, id, (n) => {
    const o=n.orders.find((x)=>x.id===orderId);
    if (!o) return "order_not_found";
    if (o.status!=="ready") return "order_not_ready";
    const c=n.customers.find((x)=>x.id===o.customerId);
    if (!c || c.status!=="ordered") return "customer_not_awaiting_order";
    o.status="served"; o.servedAtTick=n.tick; c.status="served"; return true;
  });
}
export function settleCustomer(state, id, customerId, satisfaction=null) {
  return command(state, id, (n) => {
    const c=n.customers.find((x)=>x.id===customerId);
    if (!c) return "customer_not_found";
    if (c.status!=="served") return "customer_not_served";
    const orders=n.orders.filter((x)=>x.customerId===customerId);
    if (!orders.length || orders.some((x)=>x.status!=="served")) return "orders_not_fully_served";
    if (satisfaction!==null) { integer(satisfaction,"satisfaction",0); if (satisfaction>100) return "satisfaction_out_of_range"; }
    const exit=n.config.exitPoint;
    let exitPath=null;
    if (exit) {
      const blocked=n.furniture.flatMap((item)=>item.cells.map((cell)=>{
        const [x,y]=cell.split(",").map(Number); return {x,y};
      }));
      for (const other of n.customers) if (other.id!==customerId && other.position &&
        !["departed","rejected"].includes(other.status)) blocked.push(other.position);
      for (const employee of n.employees ?? []) if (employee.position && employee.status!=="departed") blocked.push(employee.position);
      exitPath=findPath({width:n.config.width,height:n.config.height,start:c.position,goal:exit,blocked});
      if (!exitPath) return "customer_exit_route_unavailable";
    }
    const total=orders.reduce((sum,o)=>sum+o.price,0);
    n.wallet=Number((n.wallet+total).toFixed(2));
    n.ledger.push({id:n.nextIds.ledger++,type:"customer_payment",customerId,amount:total,currency:n.config.currency,idempotencyKey:id,tick:n.tick});
    c.seatKey=null; c.assignedSeatKey=null; c.assignedTableId=null;
    if (satisfaction!==null) c.satisfaction=satisfaction;
    if (!exitPath) { c.status="departed"; return true; }
    c.destination={...exit}; c.route=exitPath.slice(1);
    c.status=exitPath.length===1 ? "departed" : "leaving";
    c.movementState=exitPath.length===1 ? "arrived" : "walking";
    c.movementFailure=null;
    return true;
  });
}
export function inspectRestaurant(state) {
  return {status:state.status,tick:state.tick,wallet:state.wallet,inventory:{...state.inventory},
    furnitureCount:state.furniture.length,
    customers:state.customers.map(({id,status,seatKey,position,destination,movementState,movementFailure,patienceRemainingTicks,waitTicks,queuePosition})=>({id,status,seatKey,position,destination,movementState,movementFailure,patienceRemainingTicks,waitTicks,queuePosition})),
    employees:(state.employees ?? []).map(({id,role,status,position,destination,movementState,movementFailure,assignedOrderId})=>({id,role,status,position,destination,movementState,movementFailure,assignedOrderId})),
    orders:state.orders.map(({id,customerId,recipeKey,status,stationFurnitureId,assignedCookId,cookStatus})=>({id,customerId,recipeKey,status,stationFurnitureId,assignedCookId,cookStatus})),ledgerEntries:state.ledger.length};
}
