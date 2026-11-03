/**
 * Deterministic agent route planning for the independent reconstruction.
 * This is a proposed navigation policy, not recovered Playfish AI behavior.
 */
import {findPath} from "./navigation.mjs";

export function planCustomerRoute({state,customerId,start,goal,blocked=[]}) {
  if (!state || !Array.isArray(state.customers) || !Array.isArray(state.furniture)) throw new TypeError("valid_restaurant_state_required");
  const customer=state.customers.find(item=>item.id===customerId);
  if (!customer) return {reachable:false,reason:"customer_not_found",path:[],steps:0};
  if (["departed","rejected"].includes(customer.status)) return {reachable:false,reason:"customer_not_active",path:[],steps:0};
  const furnitureCells=state.furniture.flatMap(item=>item.cells??[]);
  const dynamicBlocked=state.customers.filter(item=>item.id!==customerId && !["departed","rejected"].includes(item.status))
    .filter(item=>item.position && Number.isInteger(item.position.x) && Number.isInteger(item.position.y)).map(item=>item.position);
  const allBlocked=[...furnitureCells.map(value=>{const [x,y]=value.split(",").map(Number);return {x,y};}),...dynamicBlocked,...blocked];
  const path=findPath({width:state.config.width,height:state.config.height,start,goal,blocked:allBlocked});
  if (!path) return {reachable:false,reason:"route_unavailable",path:[],steps:0};
  return {reachable:true,reason:null,path,steps:Math.max(0,path.length-1)};
}
