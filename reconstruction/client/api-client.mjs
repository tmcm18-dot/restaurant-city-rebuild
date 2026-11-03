/**
 * Same-origin browser client for the authenticated Restaurant City BFF.
 * Session cookies are HttpOnly; CSRF tokens are held only in memory.
 */
export function createApiClient({baseUrl="",fetchImpl=globalThis.fetch}={}) {
  if(typeof fetchImpl!=="function") throw new TypeError("fetch_implementation_required");
  let csrfToken=null;
  async function request(path,{method="GET",body,csrf=false}={}) {
    const headers={"accept":"application/json"};
    if(body!==undefined) headers["content-type"]="application/json";
    if(csrf) {
      if(!csrfToken) throw new Error("authentication_required");
      headers["x-csrf-token"]=csrfToken;
    }
    const response=await fetchImpl(baseUrl+path,{
      method,headers,credentials:"same-origin",
      ...(body===undefined?{}:{body:JSON.stringify(body)})
    });
    const payload=await response.json().catch(()=>({error:"invalid_server_response"}));
    if(!response.ok) {
      const error=new Error(payload.error??("http_"+response.status));
      error.status=response.status; error.payload=payload;
      throw error;
    }
    return payload;
  }
  return Object.freeze({
    async login(username,password) {
      const result=await request("/auth/login",{method:"POST",body:{username,password}});
      csrfToken=result.csrfToken;
      return result;
    },
    async me() {
      const result=await request("/auth/me");
      csrfToken=result.csrfToken;
      return result;
    },
    async logout() {
      const result=await request("/auth/logout",{method:"POST",body:{},csrf:true});
      csrfToken=null;
      return result;
    },
    createSession(options={}) {
      return request("/v1/sessions",{method:"POST",body:options,csrf:true});
    },
    getSession(sessionId) {
      return request("/v1/sessions/"+encodeURIComponent(sessionId));
    },
    command(sessionId,{commandId,type,payload={}}) {
      if(typeof commandId!=="string"||!commandId.trim()) throw new TypeError("command_id_required");
      if(typeof type!=="string"||!type.trim()) throw new TypeError("command_type_required");
      return request("/v1/sessions/"+encodeURIComponent(sessionId)+"/commands",{
        method:"POST",csrf:true,body:{commandId,type,payload}
      });
    },
    isAuthenticated() { return csrfToken!==null; }
  });
}
