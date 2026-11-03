/**
 * Independent Restaurant City reconstruction core.
 * Proposed rules for the new implementation, not recovered Playfish source.
 */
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
export function admitCustomer(state, id, customer = {}) {
  return command(state, id, (n) => {
    if (n.status !== "open") return "restaurant_not_open";
    const active = n.customers.filter((c) => !["departed","rejected"].includes(c.status)).length;
    if (active >= n.config.capacity) return "restaurant_at_capacity";
    n.customers.push({ id:n.nextIds.customer++, externalKey:customer.externalKey ?? null, status:"waiting", arrivedAtTick:n.tick, seatKey:null, satisfaction:null });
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
export function createOrder(state, id, customerId, recipe) {
  return command(state, id, (n) => {
    const c=n.customers.find((x)=>x.id===customerId);
    if (!c) return "customer_not_found";
    if (c.status!=="seated") return "customer_not_seated";
    if (!recipe?.key || !Array.isArray(recipe.ingredients) || recipe.ingredients.length===0) return "recipe_definition_invalid";
    const price=amount(recipe.price,"recipe.price");
    if (price===0) return "recipe_price_must_be_positive";
    n.orders.push({ id:n.nextIds.order++, customerId, recipeKey:recipe.key,
      ingredients:recipe.ingredients.map((e)=>({key:e.key,quantity:amount(e.quantity,"ingredient.quantity")})),
      price,prepTicks:integer(recipe.prepTicks ?? 0,"recipe.prepTicks"),status:"queued",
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
    for (const i of o.ingredients) n.inventory[i.key]-=i.quantity;
    o.status="preparing"; o.startedAtTick=n.tick; o.readyAtTick=n.tick+o.prepTicks; return true;
  });
}
export function advanceSimulation(state, id, ticks=1) {
  return command(state, id, (n) => {
    if (n.status!=="open") return "restaurant_not_open";
    integer(ticks,"ticks",1); n.tick+=ticks;
    for (const o of n.orders) if (o.status==="preparing" && o.readyAtTick<=n.tick) o.status="ready";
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
    const total=orders.reduce((sum,o)=>sum+o.price,0);
    n.wallet=Number((n.wallet+total).toFixed(2));
    n.ledger.push({id:n.nextIds.ledger++,type:"customer_payment",customerId,amount:total,currency:n.config.currency,idempotencyKey:id,tick:n.tick});
    c.status="departed"; if (satisfaction!==null) c.satisfaction=satisfaction; return true;
  });
}
export function inspectRestaurant(state) {
  return {status:state.status,tick:state.tick,wallet:state.wallet,inventory:{...state.inventory},
    furnitureCount:state.furniture.length,customers:state.customers.map(({id,status,seatKey})=>({id,status,seatKey})),
    orders:state.orders.map(({id,customerId,recipeKey,status})=>({id,customerId,recipeKey,status})),ledgerEntries:state.ledger.length};
}
