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
      currency: config.currency ?? "GP" },
    tick: 0, status: "closed", wallet: 0, inventory: {}, furniture: [],
    customers: [], orders: [], ledger: [], processedCommands: [],
    nextIds: { furniture: 1, customer: 1, order: 1, ledger: 1 },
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
    n.furniture.push({ id:n.nextIds.furniture++, itemKey:item.key, x,y,rotation,width:fw,height:fh,cells,category:item.category ?? "unknown" });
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
    if (customer.position && !["departed","rejected"].includes(customer.status)) {
      occupied.add(customer.position.x + "," + customer.position.y);
    }
  }
  for (let y=0; y<state.config.height; y++) {
    for (let x=0; x<state.config.width; x++) {
      if (!occupied.has(x + "," + y)) return {x,y};
    }
  }
  return null;
}
export function admitCustomer(state, id, customer = {}) {
  return command(state, id, (n) => {
    if (n.status !== "open") return "restaurant_not_open";
    const active = n.customers.filter((c) => !["departed","rejected"].includes(c.status)).length;
    if (active >= n.config.capacity) return "restaurant_at_capacity";
    const position = findSpawnPosition(n);
    if (!position) return "no_spawn_cell";
    n.customers.push({ id:n.nextIds.customer++, externalKey:customer.externalKey ?? null,
      status:"waiting", arrivedAtTick:n.tick, seatKey:null, satisfaction:null,
      position, destination:null, route:[], movementState:"idle", movementFailure:null });
    return true;
  });
}
export function seatCustomer(state, id, customerId, seatKey) {
  return command(state, id, (n) => {
    const c=n.customers.find((x)=>x.id===customerId);
    if (!c) return "customer_not_found";
    if (c.status!=="waiting") return "customer_not_waiting";
    if (!seatKey) return "seat_key_required";
    if (n.customers.some((x)=>x.seatKey===seatKey && x.status==="seated")) return "seat_occupied";
    c.status="seated"; c.seatKey=seatKey; return true;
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
    for (const other of n.customers) {
      if (other.id!==customerId && other.position && !["departed","rejected"].includes(other.status)) blocked.push(other.position);
    }
    const path=findPath({width:n.config.width,height:n.config.height,start:customer.position,goal:{x,y},blocked});
    if (!path) return "route_unavailable";
    customer.destination={x,y};
    customer.route=path.slice(1);
    customer.status="walking";
    customer.movementState="walking";
    customer.movementFailure=null;
    return true;
  });
}
function advanceCustomerMovement(state) {
  const moving=state.customers.filter((customer)=>customer.status==="walking" && customer.destination)
    .sort((a,b)=>a.id-b.id);
  for (const customer of moving) {
    const blocked=state.furniture.flatMap((item)=>item.cells.map((cell)=>{const [x,y]=cell.split(",").map(Number);return {x,y};}));
    for (const other of state.customers) {
      if (other.id!==customer.id && other.position && !["departed","rejected"].includes(other.status)) blocked.push(other.position);
    }
    let route=Array.isArray(customer.route) ? customer.route : [];
    const next=route[0];
    if (!next || blocked.some((cell)=>cell.x===next.x && cell.y===next.y)) {
      const path=findPath({width:state.config.width,height:state.config.height,start:customer.position,goal:customer.destination,blocked});
      if (!path) {
        customer.status="waiting"; customer.destination=null; customer.route=[];
        customer.movementState="blocked"; customer.movementFailure="route_unavailable";
        continue;
      }
      route=path.slice(1);
    }
    if (route.length===0) {
      customer.status="waiting"; customer.destination=null; customer.route=[];
      customer.movementState="arrived"; customer.movementFailure=null;
      continue;
    }
    customer.position=route[0];
    customer.route=route.slice(1);
    if (customer.position.x===customer.destination.x && customer.position.y===customer.destination.y) {
      customer.status="waiting"; customer.destination=null; customer.route=[];
      customer.movementState="arrived"; customer.movementFailure=null;
    }
  }
}

