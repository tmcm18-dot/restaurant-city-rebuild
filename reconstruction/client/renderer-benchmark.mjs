import {chromium} from "playwright";
import {spawn} from "node:child_process";

const origin="http://127.0.0.1:4173";
const server=spawn("npm",["run","preview","--","--host","127.0.0.1","--port","4173","--strictPort"],{stdio:"ignore"});
const delay=ms=>new Promise(resolve=>setTimeout(resolve,ms));
async function waitForServer(){
  for(let attempt=0;attempt<60;attempt++){
    try{const response=await fetch(origin+"/pixi-prototype.html");if(response.ok)return;}
    catch{}
    await delay(500);
  }
  throw new Error("vite_preview_did_not_start");
}
function numeric(text){
  const match=String(text??"").match(/:\s*([0-9]+(?:\.[0-9]+)?)/);
  return match?Number(match[1]):null;
}
try{
  await waitForServer();
  const browser=await chromium.launch({headless:true,args:[
    "--enable-webgl","--use-gl=angle","--use-angle=swiftshader",
    "--disable-dev-shm-usage","--no-sandbox"
  ]});
  const results=[];
  try{
    for(const route of ["canvas-prototype.html","pixi-prototype.html","phaser-prototype.html"]){
      for(const count of [500,1000,2000]){
        const page=await browser.newPage({viewport:{width:1280,height:900},deviceScaleFactor:1});
        page.setDefaultTimeout(10000);
        const failures=[];
        page.on("pageerror",error=>failures.push(error.message));
        await page.goto(origin+"/"+route,{waitUntil:"domcontentloaded"});
        await page.waitForFunction(()=>document.querySelector("#object-count")?.textContent?.includes("500"),null,{timeout:10000});
        if(count!==500){
          await page.locator('[data-count="'+count+'"]').click();
          await page.waitForFunction(value=>document.querySelector("#object-count")?.textContent?.includes(String(value)),count,{timeout:10000});
        }
        // Each load is isolated so frame samples from the previous object count cannot leak into this measurement.
        await page.waitForTimeout(1800);
        const sample=await page.evaluate(()=>{
          const navigation=performance.getEntriesByType("navigation")[0];
          return {
            fps:document.querySelector("#fps")?.textContent??"",
            p95:document.querySelector("#p95")?.textContent??"",
            objectCount:document.querySelector("#object-count")?.textContent??"",
            heapBytes:performance.memory?.usedJSHeapSize??null,
            canvasWidth:document.querySelector("canvas")?.getBoundingClientRect().width??0,
            loadMs:navigation?.loadEventEnd??null
          };
        });
        const fps=numeric(sample.fps),p95=numeric(sample.p95);
        if(!fps||!p95||sample.canvasWidth<=0)throw new Error(route+" failed metrics at "+count+": "+JSON.stringify(sample));
        results.push({renderer:route,objects:count,fpsApprox:fps,frameP95Ms:p95,heapBytes:sample.heapBytes,loadMs:sample.loadMs});
        await page.setViewportSize({width:390,height:844});
        await page.waitForTimeout(250);
        const resized=await page.locator("canvas").evaluate(el=>el.getBoundingClientRect().width);
        if(resized<=0)throw new Error(route+" failed responsive resize");
        if(route==="phaser-prototype.html"){
          await page.locator("canvas").click({position:{x:80,y:80}});
          await page.waitForFunction(()=>document.querySelector("#message")?.textContent?.includes("Input Phaser activo"),null,{timeout:5000});
        }
        if(failures.length)throw new Error(route+" browser errors: "+failures.join("; "));
        await page.close();
      }
    }
  }finally{await browser.close();}
  console.log("RENDERER_BENCHMARK_PASS "+JSON.stringify({environment:"GitHub Actions Ubuntu Chromium headless + SwiftShader",results}));
}finally{
  server.kill("SIGTERM");
}
