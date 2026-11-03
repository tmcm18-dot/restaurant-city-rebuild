import {
  createRestaurant,openRestaurant,placeFurniture,addIngredientStock,admitCustomer,
  seatCustomer,createOrder,startPreparation,advanceSimulation,serveOrder,settleCustomer
} from "../core/src/engine.mjs";
import {tileToScreen,screenToTile,sortByIsometricDepth} from "../core/src/isometric.mjs";

const profileResponse=await fetch("../content/profiles/development-v1.json");
if(!profileResponse.ok) throw new Error("No se pudo cargar el perfil de desarrollo");
const profile=await profileResponse.json();
const canvas=document.querySelector("#scene"),ctx=canvas.getContext("2d");
const width=profile.restaurant.width,height=profile.restaurant.height,tile={tileWidth:54,tileHeight:28},origin={x:canvas.width/2,y:100};
const recipe=profile.recipes[0];
let state=createRestaurant(profile.restaurant),selected={x:5,y:5},rotation=0,serial=0;
let currentCustomerId=null,currentOrderId=null;
const $=id=>document.getElementById(id);
function say(message){$("message").textContent=message;}
function apply(result){if(!result.accepted){say("Operación rechazada: "+result.reason);return false;}state=result.state;render();return true;}
function center(x,y){return tileToScreen({x,y},tile,origin);}
function diamond(x,y,color,stroke="#55717c"){
 const p=center(x,y);ctx.beginPath();ctx.moveTo(p.x,p.y);ctx.lineTo(p.x+tile.tileWidth/2,p.y+tile.tileHeight/2);ctx.lineTo(p.x,p.y+tile.tileHeight);ctx.lineTo(p.x-tile.tileWidth/2,p.y+tile.tileHeight/2);ctx.closePath();ctx.fillStyle=color;ctx.fill();ctx.strokeStyle=stroke;ctx.stroke();
}
function render(){
 ctx.clearRect(0,0,canvas.width,canvas.height);
 for(let sum=0;sum<width+height-1;sum++)for(let x=0;x<width;x++){const y=sum-x;if(y>=0&&y<height)diamond(x,y,(x+y)%2?"#263b43":"#2a414a");}
 for(const item of sortByIsometricDepth(state.furniture)){
  const p=center(item.x,item.y);ctx.beginPath();ctx.moveTo(p.x,p.y-13);ctx.lineTo(p.x+23,p.y);ctx.lineTo(p.x,p.y+13);ctx.lineTo(p.x-23,p.y);ctx.closePath();
  ctx.fillStyle="#d38b45";ctx.fill();ctx.strokeStyle="#f2c17c";ctx.lineWidth=2;ctx.stroke();
  ctx.fillStyle="#18252b";ctx.font="11px system-ui";ctx.textAlign="center";ctx.fillText("M",p.x,p.y+4);
 }
 diamond(selected.x,selected.y,"rgba(103,202,219,.45)","#a6edf5");
 ctx.fillStyle="#d7e7ec";ctx.font="13px system-ui";ctx.textAlign="left";ctx.fillText("Celda: "+selected.x+", "+selected.y,20,28);
 $("status").textContent=state.status==="open"?"Abierto":"Cerrado";
 $("items").textContent=state.furniture.length;
 $("customers").textContent=state.customers.filter(c=>!["departed","rejected"].includes(c.status)).length;
 $("tick").textContent=state.tick;
 $("add-table").disabled=state.status!=="closed";$("rotate").disabled=state.status!=="closed";
 $("open").disabled=state.status!=="closed";$("stock").disabled=state.status!=="closed";
}
canvas.addEventListener("click",event=>{
 const rect=canvas.getBoundingClientRect(),sx=(event.clientX-rect.left)*canvas.width/rect.width,sy=(event.clientY-rect.top)*canvas.height/rect.height;
 const pos=screenToTile({x:sx,y:sy},tile,origin),x=Math.round(pos.x),y=Math.round(pos.y);
 if(x>=0&&y>=0&&x<width&&y<height){selected={x,y};say("Celda seleccionada "+x+", "+y+".");render();}
});
$("add-table").addEventListener("click",()=>{
 if(apply(placeFurniture(state,"layout-"+(++serial),{key:"prototype-table",width:1,height:1,category:"table"},{x:selected.x,y:selected.y,rotation})))say("Mobiliario de prueba colocado.");
});
$("rotate").addEventListener("click",()=>{rotation=(rotation+90)%360;say("Rotación siguiente: "+rotation+"°.");});
$("stock").addEventListener("click",()=>{
 if(apply(addIngredientStock(state,"stock-"+(++serial),"tomato",profile.stockFixtures.tomato)))say("Stock de prueba: 10 unidades de tomate. Valor provisional.");
});
$("open").addEventListener("click",()=>{
 if(apply(openRestaurant(state,"open-"+(++serial))))say("Restaurante abierto.");
});
$("customer").addEventListener("click",()=>{
 const id="arrival-"+(++serial);
 if(apply(admitCustomer(state,id,{externalKey:"prototype-"+serial}))){currentCustomerId=state.customers.at(-1).id;say("Cliente admitido. ID "+currentCustomerId+".");}
});
$("seat").addEventListener("click",()=>{
 if(currentCustomerId===null){say("Primero recibí un cliente.");return;}
 if(apply(seatCustomer(state,"seat-"+(++serial),currentCustomerId,"table-"+currentCustomerId)))say("Cliente sentado.");
});
$("order").addEventListener("click",()=>{
 if(currentCustomerId===null){say("Primero recibí un cliente.");return;}
 if(apply(createOrder(state,"order-"+(++serial),currentCustomerId,recipe))){currentOrderId=state.orders.at(-1).id;say("Pedido de prueba registrado.");}
});
$("prepare").addEventListener("click",()=>{
 if(currentOrderId===null){say("Primero registrá un pedido.");return;}
 if(apply(startPreparation(state,"prep-"+(++serial),currentOrderId)))say("Preparación iniciada; se descontó el ingrediente.");
});
$("tick").addEventListener("click",()=>{
 if(apply(advanceSimulation(state,"tick-"+(++serial),2)))say("Reloj lógico avanzado 2 ticks. Tiempo provisional.");
});
$("serve").addEventListener("click",()=>{
 if(currentOrderId===null){say("No hay pedido activo.");return;}
 if(apply(serveOrder(state,"serve-"+(++serial),currentOrderId)))say("Pedido servido.");
});
$("collect").addEventListener("click",()=>{
 if(currentCustomerId===null){say("No hay cliente activo.");return;}
 if(apply(settleCustomer(state,"settle-"+(++serial),currentCustomerId,80))){say("Cuenta cobrada. Saldo: "+state.wallet+" "+state.config.currency+".");currentCustomerId=null;currentOrderId=null;}
});
$("reset").addEventListener("click",()=>{
 state=createRestaurant(profile.restaurant);selected={x:5,y:5};rotation=0;serial=0;currentCustomerId=null;currentOrderId=null;say("Escena reiniciada.");render();
});
render();
