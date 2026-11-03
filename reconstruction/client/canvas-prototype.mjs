const stage=document.querySelector("#canvas-stage");
const canvas=document.querySelector("#scene");
const ctx=canvas.getContext("2d",{alpha:false});
let count=500,frameSamples=[],lastReport=performance.now(),lastFrame=performance.now();
const colors=["#d38b45","#67cadb","#86b78c"];
function resize(){
  const ratio=Math.min(window.devicePixelRatio||1,2);
  canvas.width=Math.floor(stage.clientWidth*ratio);
  canvas.height=Math.floor(560*ratio);
  canvas.style.width=stage.clientWidth+"px";
  canvas.style.height="560px";
  ctx.setTransform(ratio,0,0,ratio,0,0);
}
function draw(){
  const width=stage.clientWidth;
  ctx.fillStyle="#17232b";ctx.fillRect(0,0,width,560);
  for(let y=0;y<12;y++)for(let x=0;x<12;x++){
    const sx=width/2+(x-y)*27,sy=95+(x+y)*14;
    ctx.beginPath();ctx.moveTo(sx,sy);ctx.lineTo(sx+27,sy+14);ctx.lineTo(sx,sy+28);ctx.lineTo(sx-27,sy+14);ctx.closePath();
    ctx.fillStyle=(x+y)%2?"#263b43":"#2a414a";ctx.fill();
    ctx.strokeStyle="#55717c";ctx.lineWidth=1;ctx.stroke();
  }
  for(let i=0;i<count;i++){
    const x=i%12,y=Math.floor(i/12)%12;
    const sx=width/2+(x-y)*27+(Math.floor(i/144)-Math.floor(count/144)/2)*3;
    const sy=95+(x+y)*14+Math.floor(i/144)*2;
    ctx.beginPath();ctx.arc(sx,sy-5,4+(i%3),0,Math.PI*2);
    ctx.fillStyle=colors[i%3];ctx.fill();
  }
}
function frame(now){
  const delta=now-lastFrame;lastFrame=now;
  if(Number.isFinite(delta)&&delta>0){frameSamples.push(delta);if(frameSamples.length>180)frameSamples.shift();}
  draw();
  if(now-lastReport>=750&&frameSamples.length){
    const sorted=[...frameSamples].sort((a,b)=>a-b);
    const mean=frameSamples.reduce((sum,value)=>sum+value,0)/frameSamples.length;
    document.querySelector("#fps").textContent="FPS aprox.: "+(1000/mean).toFixed(1);
    document.querySelector("#p95").textContent="Frame p95: "+sorted[Math.floor((sorted.length-1)*0.95)].toFixed(2)+" ms";
    lastReport=now;
  }
  requestAnimationFrame(frame);
}
for(const button of document.querySelectorAll("[data-count]")){
  button.addEventListener("click",()=>{count=Number(button.dataset.count);document.querySelector("#object-count").textContent="Objetos: "+count;});
}
window.addEventListener("resize",resize);
resize();requestAnimationFrame(frame);
