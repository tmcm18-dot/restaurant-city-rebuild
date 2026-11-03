import {createRestaurant,openRestaurant,placeFurniture,admitCustomer} from "../core/src/engine.mjs";
import {tileToScreen,screenToTile,sortByIsometricDepth} from "../core/src/isometric.mjs";

const canvas=document.querySelector("#scene"),ctx=canvas.getContext("2d");
const width=12,height=12,tile={tileWidth:54,tileHeight:28};
const origin={x:canvas.width/2,y:100};
let state=createRestaurant({width,height,capacity:8});
let selected={x:5,y:5},rotation=0,serial=0;
const $=id=>document.getElementById(id);
function say(message){$("message").textContent=message;}
function center(x,y){return tileToScreen({x,y},tile,origin);}
function diamond(x,y,color,stroke="#55717c"){
 const p=center(x,y);ctx.beginPath();ctx.moveTo(p.x,p.y);ctx.lineTo(p.x+tile.tileWidth/2,p.y+tile.tileHeight/2);ctx.lineTo(p.x,p.y+tile.tileHeight);ctx.lineTo(p.x-tile.tileWidth/2,p.y+tile.tileHeight/2);ctx.closePath();ctx.fillStyle=color;ctx.fill();ctx.strokeStyle=stroke;ctx.stroke();
}
function render(){
 ctx.clearRect(0,0,canvas.width,canvas.height);
 for(let sum=0;sum<width+height-1;sum++)for(let x=0;x<width;x++){const y=sum-x;if(y>=0&&y<height)diamond(x,y,(x+y)%2?"#263b43":"#2a414a");}
 const objects=sortByIsometricDepth(state.furniture);
 for(const item of objects){
  const p=center(item.x,item.y);
  ctx.beginPath();ctx.moveTo(p.x,p.y-13);ctx.lineTo(p.x+23,p.y);ctx.lineTo(p.x,p.y+13);ctx.lineTo(p.x-23,p.y);ctx.closePath();
  ctx.fillStyle="#d38b45";ctx.fill();ctx.strokeStyle="#f2c17c";ctx.lineWidth=2;ctx.stroke();
  ctx.fillStyle="#18252b";ctx.font="11px system-ui";ctx.textAlign="center";ctx.fillText("M",p.x,p.y+4);
 }
 diamond(selected.x,selected.y,"rgba(103,202,219,.45)","#a6edf5");
 ctx.fillStyle="#d7e7ec";ctx.font="13px system-ui";ctx.textAlign="left";ctx.fillText("Celda: "+selected.x+", "+selected.y,20,28);
 $("status").textContent=state.status==="open"?"Abierto":"Cerrado";
 $("items").textContent=state.furniture.length;
 $("customers").textContent=state.customers.length;
 $("tick").textContent=state.tick;
 $("add-table").disabled=state.status!=="closed";
 $("rotate").disabled=state.status!=="closed";
 $("open").disabled=state.status!=="closed";
}
canvas.addEventListener("click",event=>{
 const rect=canvas.getBoundingClientRect(),sx=(event.clientX-rect.left)*canvas.width/rect.width,sy=(event.clientY-rect.top)*canvas.height/rect.height;
 const tilePos=screenToTile({x:sx,y:sy},tile,origin);
 const x=Math.round(tilePos.x),y=Math.round(tilePos.y);
 if(x>=0&&y>=0&&x<width&&y<height){selected={x,y};say("Celda seleccionada "+x+", "+y+".");render();}
});
$("add-table").addEventListener("click",()=>{
 const result=placeFurniture(state,"layout-"+(++serial),{key:"prototype-table",width:1,height:1,category:"table"},{x:selected.x,y:selected.y,rotation});
 if(!result.accepted){say("No se pudo colocar: "+result.reason);return;}
 state=result.state;say("Mobiliario colocado en "+selected.x+", "+selected.y+".");render();
});
$("rotate").addEventListener("click",()=>{rotation=(rotation+90)%360;say("Rotación de próxima colocación: "+rotation+"°.");});
$("open").addEventListener("click",()=>{
 const result=openRestaurant(state,"open-"+(++serial));
 if(!result.accepted){say("No se pudo abrir: "+result.reason);return;}
 state=result.state;say("Restaurante abierto. La escena de prueba está lista para recibir clientes.");render();
});
$("customer").addEventListener("click",()=>{
 const result=admitCustomer(state,"arrival-"+(++serial),{externalKey:"prototype-"+serial});
 if(!result.accepted){say("No se pudo admitir el cliente: "+result.reason);return;}
 state=result.state;say("Cliente de prueba admitido. El ciclo de pedidos se valida en el núcleo automatizado.");render();
});
$("reset").addEventListener("click",()=>{state=createRestaurant({width,height,capacity:8});selected={x:5,y:5};rotation=0;serial=0;say("Escena reiniciada.");render();});
render();
