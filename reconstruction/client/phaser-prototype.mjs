import Phaser from "phaser";

const stage=document.querySelector("#phaser-stage");
const samples=[];
let selectedCount=500;
let game;
class RendererScene extends Phaser.Scene{
  constructor(){super("renderer");this.entities=[];this.lastReport=0;}
  create(){
    this.drawGrid();
    this.rebuild(selectedCount);
    this.input.on("pointerdown",pointer=>{
      const world=this.cameras.main.getWorldPoint(pointer.x,pointer.y);
      document.querySelector("#message").textContent="Input Phaser activo · posición "+Math.round(world.x)+", "+Math.round(world.y);
    });
    this.scale.on("resize",()=>{this.drawGrid();this.rebuild(selectedCount);});
  }
  drawGrid(){
    this.grid?.destroy();
    this.grid=this.add.graphics();
    const width=this.scale.width;
    for(let y=0;y<12;y++)for(let x=0;x<12;x++){
      const sx=width/2+(x-y)*27,sy=95+(x+y)*14;
      this.grid.fillStyle((x+y)%2?0x263b43:0x2a414a,1);
      this.grid.lineStyle(1,0x55717c,1);
      this.grid.beginPath();this.grid.moveTo(sx,sy);this.grid.lineTo(sx+27,sy+14);this.grid.lineTo(sx,sy+28);this.grid.lineTo(sx-27,sy+14);this.grid.closePath();this.grid.fillPath();this.grid.strokePath();
    }
  }
  rebuild(count){
    this.entities.forEach(item=>item.destroy());this.entities=[];
    for(let i=0;i<count;i++){
      const x=i%12,y=Math.floor(i/12)%12;
      const sx=this.scale.width/2+(x-y)*27+(Math.floor(i/144)-Math.floor(count/144)/2)*3;
      const sy=95+(x+y)*14+Math.floor(i/144)*2;
      const colors=[0xd38b45,0x67cadb,0x86b78c];
      const entity=this.add.circle(sx,sy-5,4+(i%3),colors[i%3]);
      entity.setDepth(x+y+0.01+(i/Math.max(1,count))*0.001);
      this.entities.push(entity);
    }
    document.querySelector("#object-count").textContent="Objetos: "+count;
  }
  update(time,delta){
    if(Number.isFinite(delta)&&delta>0){samples.push(delta);if(samples.length>180)samples.shift();}
    if(time-this.lastReport>=750&&samples.length){
      const sorted=[...samples].sort((a,b)=>a-b);
      document.querySelector("#fps").textContent="FPS aprox.: "+this.game.loop.actualFps.toFixed(1);
      document.querySelector("#p95").textContent="Frame p95: "+sorted[Math.floor((sorted.length-1)*0.95)].toFixed(2)+" ms";
      this.lastReport=time;
    }
  }
}
function start(){
  game=new Phaser.Game({
    type:Phaser.WEBGL,parent:stage,width:stage.clientWidth,height:560,
    backgroundColor:"#17232b",antialias:true,
    scale:{mode:Phaser.Scale.RESIZE,width:"100%",height:560},
    scene:[RendererScene],render:{roundPixels:false}
  });
  document.querySelector("#message").textContent="Phaser inicializado. Seleccioná una carga y ejecutá la misma prueba en PixiJS y Canvas.";
}
for(const button of document.querySelectorAll("[data-count]")){
  button.addEventListener("click",()=>{
    selectedCount=Number(button.dataset.count);
    game.scene.getScene("renderer").rebuild(selectedCount);
  });
}
start();
