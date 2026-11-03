import {createApiClient} from "./api-client.mjs";

const api=createApiClient();
const $=id=>document.getElementById(id);
let sessionId=null,serial=0;
function message(value){$("message").textContent=value;}
function render(state){$("state").textContent=JSON.stringify(state,null,2);}
function setAuthenticated(value){
  $("account-status").textContent=value?"Sesión autenticada":"No autenticado";
  $("logout").disabled=!value;
  $("create-session").disabled=!value;
  $("load-session").disabled=!value;
  updateCommands();
}
function updateCommands(){
  const enabled=api.isAuthenticated()&&sessionId!==null;
  for(const id of ["open","stock","customer","tick"]) $(id).disabled=!enabled;
}
async function run(action){
  try{await action();}
  catch(error){message("Error "+(error.status??"")+": "+error.message);}
}
$("login-form").addEventListener("submit",event=>{
  event.preventDefault();
  run(async()=>{
    const result=await api.login($("username").value,$("password").value);
    setAuthenticated(true);
    message("Autenticado como "+(result.player?.displayName??result.player?.id??"jugador")+".");
  });
});
$("logout").addEventListener("click",()=>run(async()=>{
  await api.logout();sessionId=null;$("session-id").value="";render(null);
  setAuthenticated(false);message("Sesión cerrada.");
}));
$("create-session").addEventListener("click",()=>run(async()=>{
  const result=await api.createSession({restaurantName:$("restaurant-name").value});
  sessionId=result.sessionId;$("session-id").value=String(sessionId);
  render(result.state);updateCommands();message("Sesión creada y persistida. ID "+sessionId+".");
}));
$("load-session").addEventListener("click",()=>run(async()=>{
  const value=Number($("session-id").value);
  if(!Number.isSafeInteger(value)||value<=0)throw new Error("session_id_invalid");
  const result=await api.getSession(value);
  sessionId=value;render(result.state);updateCommands();message("Estado recuperado desde PostgreSQL. Versión "+result.version+".");
}));
async function send(type,payload={}){
  if(sessionId===null)throw new Error("session_required");
  const result=await api.command(sessionId,{commandId:"browser-"+(++serial),type,payload});
  render(result.state);message("Comando "+type+" aceptado. Versión "+result.version+".");
}
$("open").addEventListener("click",()=>run(()=>send("OPEN_RESTAURANT")));
$("stock").addEventListener("click",()=>run(()=>send("ADD_INGREDIENT_STOCK",{ingredientKey:"tomato",quantity:10})));
$("customer").addEventListener("click",()=>run(()=>send("ADMIT_CUSTOMER",{customer:{externalKey:"browser-"+serial}})));
$("tick").addEventListener("click",()=>run(()=>send("ADVANCE_SIMULATION",{ticks:1})));
run(async()=>{
  try{
    const result=await api.me();
    setAuthenticated(true);
    message("Sesión recuperada para "+(result.player?.displayName??"el jugador")+".");
  }catch(error){
    if(error.status===401){setAuthenticated(false);return;}
    throw error;
  }
});
