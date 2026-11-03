import {Application,Container,Graphics} from "pixi.js";

async function start(){

const stageElement=document.querySelector("#pixi-stage");
const app=new Application();
await app.init({
  width:stageElement.clientWidth,
  height:560,
  background:0x17232b,
  antialias:true,
  preference:"webgl",
  resolution:Math.min(window.devicePixelRatio||1,2),
  autoDensity:true
});
stageElement.appendChild(app.canvas);
const world=new Container();
world.sortableChildren=true;
app.stage.addChild(world);
const grid=new Graphics();
for(let y=0;y<12;y++)for(let x=0;x<12;x++){
  const sx=stageElement.clientWidth/2+(x-y)*27,sy=95+(x+y)*14;
  grid.poly([sx,sy,sx+27,sy+14,sx,sy+28,sx-27,sy+14])
    .fill({color:(x+y)%2?0x263b43:0x2a414a})
    .stroke({color:0x55717c,width:1});
}
world.addChild(grid);
let entities=[];
function buildEntities(count){
  for(const entity of entities)world.removeChild(entity);
  entities=[];
  for(let i=0;i<count;i++){
    const x=i%12,y=Math.floor(i/12)%12;
    const sx=stageElement.clientWidth/2+(x-y)*27+(Math.floor(i/144)-Math.floor(count/144)/2)*3;
    const sy=95+(x+y)*14+Math.floor(i/144)*2;
    const entity=new Graphics().circle(0,0,4+(i%3)).fill({color:[0xd38b45,0x67cadb,0x86b78c][i%3]});
    entity.position.set(sx,sy-5);
    entity.zIndex=x+y+0.01+(i/Math.max(1,count))*0.001;
    world.addChild(entity);
    entities.push(entity);
  }
  document.querySelector("#object-count").textContent="Objetos: "+count;
}
buildEntities(500);
for(const button of document.querySelectorAll("[data-count]")){
  button.addEventListener("click",()=>buildEntities(Number(button.dataset.count)));
}
let samples=[],lastReport=performance.now();
app.ticker.add(()=>{
  const delta=app.ticker.deltaMS;
  if(Number.isFinite(delta)&&delta>0){samples.push(delta);if(samples.length>180)samples.shift();}
  const now=performance.now();
  if(now-lastReport>=750&&samples.length){
    const sorted=[...samples].sort((a,b)=>a-b);
    const mean=samples.reduce((sum,value)=>sum+value,0)/samples.length;
    document.querySelector("#fps").textContent="FPS aprox.: "+(1000/mean).toFixed(1);
    document.querySelector("#p95").textContent="Frame p95: "+sorted[Math.floor((sorted.length-1)*0.95)].toFixed(2)+" ms";
    lastReport=now;
  }
});
const resize=()=>{
  const width=stageElement.clientWidth;
  app.renderer.resize(width,560);
  grid.clear();
  for(let y=0;y<12;y++)for(let x=0;x<12;x++){
    const sx=width/2+(x-y)*27,sy=95+(x+y)*14;
    grid.poly([sx,sy,sx+27,sy+14,sx,sy+28,sx-27,sy+14])
      .fill({color:(x+y)%2?0x263b43:0x2a414a})
      .stroke({color:0x55717c,width:1});
  }
  buildEntities(entities.length);
};
window.addEventListener("resize",resize);
document.querySelector("#message").textContent="PixiJS inicializado en modo WebGL. Seleccioná una carga de objetos para medir el dispositivo.";

}
start().catch(error=>{document.querySelector("#message").textContent="No se pudo iniciar PixiJS: "+error.message;});
