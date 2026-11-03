import {Application,Container,Graphics} from "pixi.js";
import {createApiClient} from "./api-client.mjs";
const api=createApiClient(),$=id=>document.getElementById(id);
const profile=await fetch("../content/profiles/development-v1.json").then(r=>{if(!r.ok)throw new Error("No se pudo cargar el perfil provisional");return r.json();});
const app=new Application();await app.init({background:0x17232b,antialias:true,preference:"webgl",resolution:Math.min(devicePixelRatio||1,2),autoDensity:true});$("beta-stage").appendChild(app.canvas);
const world=new Container();app.stage.addChild(world);const tile={w:46,h:24},origin={x:0,y:70},size=profile.restaurant.width;
let state=null,sessionId=null,serial=0,selected={x:5,y:5},customerId=null,orderId=null;const log=[];
function say(v){$("beta-message").textContent=v;log.unshift(v);$("beta-log").textContent=log.slice(0,8).join("\n");}
function point(x,y){return{x:origin.x+(x-y)*tile.w/2,y:origin.y+(x+y)*tile.h/2};}
function toTile(px,py){const dx=(px-origin.x)/(tile.w/2),dy=(py-origin.y)/(tile.h/2);return{x:Math.round((dx+dy)/2),y:Math.round((dy-dx)/2)};}
function diamond(g,x,y,color,stroke=0x506c76){const p=point(x,y);g.poly([p.x,p.y,p.x+tile.w/2,p.y+tile.h/2,p.x,p.y+tile.h,p.x-tile.w/2,p.y+tile.h/2]).fill(color).stroke({color:stroke,width:1});}
function draw(){world.removeChildren().forEach(child=>child.destroy());const grid=new Graphics();for(let sum=0;sum<size*2-1;sum++)for(let x=0;x<size;x++){const y=sum-x;if(y>=0&&y<size)diamond(grid,x,y,(x+y)%2?0x263b43:0x2a414a);}world.addChild(grid);
if(state){for(const item of [...state.furniture].sort((a,b)=>(a.x+a.y)-(b.x+b.y))){const p=point(item.x,item.y),g=new Graphics();g.roundRect(p.x-15,p.y-15,30,24,5).fill(item.category==="station"?0x8d5c36:0xd38b45).stroke({color:0xf2c17c,width:2});world.addChild(g);}
for(const c of state.customers.filter(c=>!["departed","rejected"].includes(c.status))){const p=point(c.position?.x??0,c.position?.y??0),g=new Graphics();g.circle(p.x,p.y-7,7).fill(c.status==="seated"?0x86b78c:0x67cadb).stroke({color:0xe6f4f5,width:1});world.addChild(g);}
for(const e of state.employees??[]){if(!e.position)continue;const p=point(e.position.x,e.position.y),g=new Graphics();g.rect(p.x-5,p.y-14,10,14).fill(0xc49be8);world.addChild(g);}}
const mark=new Graphics();diamond(mark,selected.x,selected.y,0x416b77,0xb7f2fa);world.addChild(mark);
const w=$("beta-stage").clientWidth,h=$("beta-stage").clientHeight,boundsY=size*tile.h+120,scale=Math.min(w/(size*tile.w+40),h/boundsY,1.25);world.scale.set(scale);world.position.set((w-(size*tile.w+40)*scale)/2+size*tile.w/2*scale,Math.max(10,(h-boundsY*scale)/2));updateStats();}
function updateStats(){
  $("beta-status").textContent=state?.status==="open"?"Abierto":state?"Cerrado":"—";
  $("beta-wallet").textContent=(state?.wallet??0)+" "+(state?.config?.currency??"GP");
  $("beta-customers").textContent=state?.customers?.filter(c=>!["departed","rejected"].includes(c.status)).length??0;
  $("beta-tick-value").textContent=state?.tick??0;
  const active=api.isAuthenticated()&&sessionId!==null,closed=state?.status==="closed",open=state?.status==="open";
  const customer=state?.customers?.find(c=>c.id===customerId);
  const order=state?.orders?.find(o=>o.id===orderId);
  for(const id of ["beta-table","beta-station","beta-cook","beta-exit","beta-stock","beta-open"])$(id).disabled=!active||!closed;
  $("beta-arrive").disabled=!active||!open;
  $("beta-seat").disabled=!active||!open||!customer||customer.status!=="waiting";
  $("beta-order").disabled=!active||!open||!customer||customer.status!=="seated";
  $("beta-prepare").disabled=!active||!open||!order||order.status!=="queued"||order.queuedForStation;
  $("beta-tick").disabled=!active||!open;
  $("beta-serve").disabled=!active||!open||!order||order.status!=="ready";
  $("beta-pay").disabled=!active||!open||!customer||!state.orders.some(o=>o.customerId===customerId&&o.status==="served");
}
async function act(fn){try{await fn();}catch(e){say("Error "+(e.status??"")+": "+e.message);}}
async function command(type,payload={}){if(!sessionId)throw new Error("Primero creá o recuperá una sesión");const r=await api.command(sessionId,{commandId:"beta-"+(++serial),type,payload});if(!r.accepted)throw new Error(r.reason??"command_rejected");state=r.state;draw();say(type+" · versión "+r.version);}
function authUi(){const yes=api.isAuthenticated();$("beta-auth-state").textContent=yes?"Sesión autenticada":"No autenticado";$("beta-logout").disabled=!yes;$("beta-create").disabled=!yes;$("beta-load").disabled=!yes;updateStats();}
$("beta-login").addEventListener("submit",e=>{e.preventDefault();act(async()=>{await api.login($("beta-user").value,$("beta-pass").value);authUi();say("Autenticación correcta.");});});
$("beta-logout").addEventListener("click",()=>act(async()=>{await api.logout();sessionId=null;state=null;customerId=null;orderId=null;$("beta-session-id").value="";authUi();draw();say("Sesión cerrada.");}));
$("beta-create").addEventListener("click",()=>act(async()=>{const r=await api.createSession({restaurantName:$("beta-restaurant-name").value});sessionId=r.sessionId;state=r.state;customerId=null;orderId=null;$("beta-session-id").value=sessionId;draw();say("Restaurante creado y guardado en PostgreSQL.");}));
$("beta-load").addEventListener("click",()=>act(async()=>{const id=Number($("beta-session-id").value);if(!Number.isSafeInteger(id)||id<=0)throw new Error("ID de sesión inválido");const r=await api.getSession(id);sessionId=id;state=r.state;customerId=state.customers.filter(c=>!["departed","rejected"].includes(c.status)).at(-1)?.id??null;orderId=state.orders.filter(o=>!["settled","cancelled"].includes(o.status)).at(-1)?.id??null;draw();say("Sesión recuperada · versión "+r.version);}));
$("beta-table").addEventListener("click",()=>act(()=>command("PLACE_FURNITURE",{item:{key:"beta-table",width:1,height:1,category:"table",seats:[{key:"seat-a",access:{x:0,y:1}},{key:"seat-b",access:{x:1,y:0}}]},position:selected})));
$("beta-station").addEventListener("click",()=>act(()=>command("PLACE_FURNITURE",{item:{key:"beta-station",width:1,height:1,category:"station",stationType:"kitchen",stationCapacity:1,workAccess:{x:1,y:0}},position:selected})));
$("beta-cook").addEventListener("click",()=>act(()=>command("HIRE_EMPLOYEE",{employee:{role:"cook"}})));
$("beta-exit").addEventListener("click",()=>act(()=>command("CONFIGURE_RESTAURANT_EXIT",{point:{x:size-1,y:size-1}})));
$("beta-stock").addEventListener("click",()=>act(()=>command("ADD_INGREDIENT_STOCK",{ingredientKey:"tomato",quantity:10})));
$("beta-open").addEventListener("click",()=>act(()=>command("OPEN_RESTAURANT")));
$("beta-arrive").addEventListener("click",()=>act(async()=>{await command("ADMIT_CUSTOMER",{customer:{externalKey:"beta-customer-"+(serial+1)}});customerId=state.customers.at(-1)?.id??null;}));
$("beta-seat").addEventListener("click",()=>act(async()=>{if(!customerId)throw new Error("Recibí primero un cliente");await command("ASSIGN_CUSTOMER_TO_TABLE",{customerId});}));
$("beta-order").addEventListener("click",()=>act(async()=>{if(!customerId)throw new Error("No hay cliente activo");await command("CREATE_ORDER",{customerId,recipe:profile.recipes[0]});orderId=state.orders.at(-1)?.id??null;}));
$("beta-prepare").addEventListener("click",()=>act(()=>{if(!orderId)throw new Error("Creá primero un pedido");return command("QUEUE_PREPARATION",{orderId});}));
$("beta-tick").addEventListener("click",()=>act(()=>command("ADVANCE_SIMULATION",{ticks:2})));
$("beta-serve").addEventListener("click",()=>act(()=>{if(!orderId)throw new Error("No hay pedido");return command("SERVE_ORDER",{orderId});}));
$("beta-pay").addEventListener("click",()=>act(async()=>{if(!customerId)throw new Error("No hay cliente para cobrar");await command("SETTLE_CUSTOMER",{customerId,satisfaction:80});customerId=null;orderId=null;}));
app.canvas.addEventListener("pointerdown",event=>{if(!state||state.status!=="closed")return;const rect=app.canvas.getBoundingClientRect(),s=world.scale.x,px=(event.clientX-rect.left-world.position.x)/s,py=(event.clientY-rect.top-world.position.y)/s,next=toTile(px,py);if(next.x>=0&&next.y>=0&&next.x<size&&next.y<size){selected=next;draw();}});
new ResizeObserver(()=>{app.renderer.resize($("beta-stage").clientWidth,$("beta-stage").clientHeight);draw();}).observe($("beta-stage"));
try{await api.me();authUi();say("Sesión web recuperada. Cargá un restaurante para continuar.");}catch(e){authUi();if(e.status!==401)say("API no disponible: "+e.message);}draw();
