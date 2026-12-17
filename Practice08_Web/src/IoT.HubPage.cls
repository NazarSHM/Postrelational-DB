Class IoT.HubPage Extends %CSP.Page
{
Parameter CONTENTTYPE = "text/html";
Parameter CHARSET = "UTF-8";

ClassMethod OnPage() As %Status
{
    Set rows=##class(IoT.HubStore).ListHubs()
    Write "<!doctype html>",!
    Write "<html lang=""en"">",!
    Write "<head>",!
    Write "<meta charset=""utf-8"">",!
    Write "<meta name=""viewport"" content=""width=device-width, initial-scale=1"">",!
    Write "<title>IoT Hub Manager</title>",!
    Write "<style>",!
    Write ":root{color-scheme:light;--ink:#172b3b;--muted:#607584;--border:#dce5eb;--accent:#087e83;--accent-dark:#066267;--surface:#fff;--bg:#f4f7f9;--danger:#a93838;font-family:Segoe UI,Arial,sans-serif}",!
    Write "*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font-size:15px}header{background:#163749;border-bottom:1px solid #163749;color:#fff;padding:22px max(24px,calc((100vw - 1200px)/2));display:flex;align-items:center;justify-content:space-between;gap:16px}header h1{margin:0;font-size:23px;font-weight:650;letter-spacing:-.4px}header p{font-size:13px;color:#c6d9e3;margin:5px 0"
    Write " 0}.header-actions{display:flex;gap:10px;align-items:center}main{max-width:1248px;margin:0 auto;padding:32px 24px}h2{font-size:20px;margin:0;font-weight:650}h3{font-size:13px;color:var(--muted);margin:0 0 6px;font-weight:600}.panel{background:var(--surface);border:1px solid var(--border);border-radius:11px;box-shadow:0 2px 6px #16374908}.toolbar{display:flex;justify-content:space-between;align-ite"
    Write "ms:center;gap:20px;margin-bottom:20px}.toolbar p{margin:7px 0 0;color:var(--muted)}.count{font-size:28px;font-weight:700;line-height:1}.count-box{border-left:3px solid var(--accent);padding:4px 14px;min-width:106px}.layout{display:grid;grid-template-columns:minmax(0,1.8fr) minmax(270px,1fr);gap:20px;align-items:start}.panel-head{padding:18px 20px;border-bottom:1px solid var(--border);display:flex;"
    Write "align-items:center;justify-content:space-between;gap:8px}.panel-head h2{font-size:17px}.table-wrap{overflow:auto}table{width:100%;border-collapse:collapse;white-space:nowrap}th,td{text-align:left;padding:14px 16px;border-bottom:1px solid var(--border)}th{font-size:12px;letter-spacing:.03em;text-transform:uppercase;background:#f8fafc;color:var(--muted)}td:first-child{color:var(--muted);font-variant"
    Write "-numeric:tabular-nums}tr:last-child td{border-bottom:0}tbody tr:hover{background:#f7fbfb}.row-actions{display:flex;gap:6px;justify-content:flex-end}.form-body{padding:20px}.field{display:flex;flex-direction:column;gap:7px;margin-bottom:17px}label{font-weight:600;font-size:13px}input,select{width:100%;font:inherit;border:1px solid #bdcdd5;border-radius:6px;padding:10px 11px;background:white;color:v"
    Write "ar(--ink)}input:focus,select:focus,button:focus-visible{outline:2px solid #07969c;outline-offset:2px}button{font:inherit;font-weight:600;cursor:pointer;border:1px solid #bfccd4;border-radius:6px;background:white;color:var(--ink);padding:9px 13px}button:hover{background:#f1f6f7}button:disabled{opacity:.55;cursor:not-allowed}.primary{color:white;background:var(--accent);border-color:var(--accent)}.p"
    Write "rimary:hover{background:var(--accent-dark)}.small{padding:6px 9px;font-size:12px}.danger{color:var(--danger);border-color:#e4c4c4}.danger:hover{background:#fff0f0}.header-actions button{background:#214b60;color:#fff;border-color:#41697b}.buttons{display:flex;gap:8px;align-items:center}.note{font-size:12px;color:var(--muted);line-height:1.55;margin:16px 0 0}.status{border-radius:6px;padding:12px 14"
    Write "px;background:#e7f2f1;color:#075d60;margin:0 0 18px;font-size:14px;overflow-wrap:anywhere}.status.error{background:#fcecec;color:#8f2525}.status[hidden]{display:none}dialog{border:1px solid var(--border);border-radius:12px;padding:24px;width:min(420px,calc(100% - 32px));color:var(--ink);box-shadow:0 16px 72px #0003}dialog::backdrop{background:#123a4c88}dialog h2{margin-bottom:20px}dialog .note{mar"
    Write "gin-bottom:16px}.empty{text-align:center;color:var(--muted);padding:30px}",!
    Write "@media(max-width:850px){.layout{grid-template-columns:1fr}header{padding:17px 20px}main{padding:24px 16px}.toolbar{align-items:flex-start}.header-actions button{font-size:12px}}",!
    Write "</style>",!
    Write "</head>",!
    Write "<body>",!
    Write "<header><div><h1>IoT Hub Manager</h1><p>InterSystems IRIS · DeviceHub</p></div><div class=""header-actions""><button type=""button"" id=""authButton"">API sign-in</button><button type=""button"" id=""refreshButton"">Refresh</button></div></header>",!
    Write "<main>",!
    Write "<div class=""toolbar""><div><h2>Device hubs</h2><p>Manage the concentrators stored in the USER namespace.</p></div><div class=""count-box""><h3>Total hubs</h3><span class=""count"" id=""hubCount"">",rows.%Size(),"</span></div></div>",!
    Write "<div class=""status"" id=""status"" role=""status"" aria-live=""polite"" hidden></div>",!
    Write "<div class=""layout"">",!
    Write "<section class=""panel""><div class=""panel-head""><h2>Stored hubs</h2><button class=""primary"" type=""button"" id=""newButton"">+ New hub</button></div><div class=""table-wrap"">",!
    Write "<table><thead><tr><th>ID</th><th>Code</th><th>Name</th><th>Actions</th></tr></thead><tbody id=""hubRows"">",!
    If rows.%Size()=0 {
        Write "<tr><td class=""empty"" colspan=""4"">No hubs found.</td></tr>",!
    }
    For i=0:1:rows.%Size()-1 {
        Set row=rows.%Get(i)
        Set id=..Escape(row.id), code=..Escape(row.code), name=..Escape(row.name)
        Write "<tr data-id=""",id,"""><td>",id,"</td><td>",code,"</td><td>",name,"</td>"
        Write "<td><div class=""row-actions""><button type=""button"" class=""small"" data-action=""edit"">Edit</button>"
        Write "<button type=""button"" class=""small danger"" data-action=""delete"">Delete</button></div></td></tr>",!
    }
    Write "</tbody></table>",!
    Write "</div></section>",!
    Write "<section class=""panel"" id=""editor""><div class=""panel-head""><h2 id=""editorTitle"">Create hub</h2></div><div class=""form-body"">",!
    Write "<form id=""hubForm"">",!
    Write "<div class=""field""><label for=""transport"">Service</label><select id=""transport""><option value=""REST"">REST · JSON</option><option value=""SOAP"">SOAP · XML</option></select></div>",!
    Write "<div class=""field""><label for=""code"">Hub code</label><input id=""code"" maxlength=""50"" required placeholder=""e.g. P08-TEST""></div>",!
    Write "<div class=""field""><label for=""name"">Name</label><input id=""name"" maxlength=""50"" required placeholder=""e.g. Test hub""></div>",!
    Write "<div class=""buttons""><button class=""primary"" id=""submitButton"" type=""submit"">Create hub</button><button type=""button"" id=""cancelButton"">Clear</button></div>",!
    Write "</form>",!
    Write "<p class=""note"">Select REST or SOAP before saving or deleting. Deleting a hub with connected devices is not allowed.</p>",!
    Write "</div></section></div>",!
    Write "</main>",!
    Write "<dialog id=""authDialog""><h2>API sign-in</h2><form id=""authForm"">",!
    Write "<div class=""field""><label for=""apiUser"">IRIS username</label><input id=""apiUser"" autocomplete=""username"" required></div>",!
    Write "<div class=""field""><label for=""apiPassword"">IRIS password</label><input id=""apiPassword"" type=""password"" autocomplete=""current-password"" required></div>",!
    Write "<p class=""note"">Credentials are kept in this tab only and sent to the local IRIS services. Use only a localhost connection.</p>",!
    Write "<div class=""buttons""><button type=""submit"" class=""primary"">Apply</button><button type=""button"" id=""closeAuth"">Cancel</button><button type=""button"" id=""clearAuth"">Clear</button></div>",!
    Write "</form></dialog>",!
    Write "<script>",!
    Write """use strict"";",!
    Write "const $=id=>document.getElementById(id);",!
    Write "let selectedId=null,auth="""",busy=false;",!
    Write "const originIsLocal=[""localhost"",""127.0.0.1"",""[::1]""].includes(location.hostname);",!
    Write "function setStatus(message,error=false){const el=$(""status"");el.hidden=false;el.textContent=message;el.classList.toggle(""error"",error);}",!
    Write "function setBusy(value){busy=value;document.querySelectorAll(""main button,#refreshButton"").forEach(b=>b.disabled=value);}",!
    Write "function resetEditor(){selectedId=null;$(""hubForm"").reset();$(""editorTitle"").textContent=""Create hub"";$(""submitButton"").textContent=""Create hub"";$(""cancelButton"").textContent=""Clear"";}",!
    Write "function clearEditor(){const mode=$(""transport"").value;resetEditor();$(""transport"").value=mode;}",!
    Write "function editRow(row){selectedId=row.dataset.id;$(""code"").value=row.children[1].textContent;$(""name"").value=row.children[2].textContent;$(""editorTitle"").textContent=""Edit hub #""+selectedId;$(""submitButton"").textContent=""Save changes"";$(""cancelButton"").textContent=""Cancel"";$(""code"").focus();}",!
    Write "const headersFor=(extra={})=>({...extra,...(auth?{Authorization:auth}:{})});",!
    Write "function checkAuth(response){if(response.status===401||response.status===403){$(""authDialog"").showModal();throw new Error(""Access denied. Sign in with your IRIS account, then retry."");}}",!
    Write "async function restRequest(action,id,data){",!
    Write "  const method={create:""POST"",update:""PUT"",delete:""DELETE""}[action];",!
    Write "  const response=await fetch(""/csp/iot08api/hubs""+(id?""/""+encodeURIComponent(id):""""),{method,credentials:""same-origin"",headers:headersFor({""Content-Type"":""application/json"",""Accept"":""application/json""}),...(data?{body:JSON.stringify(data)}:{})});",!
    Write "  checkAuth(response);",!
    Write "  let result;try{result=await response.json();}catch(e){throw new Error(""REST returned ""+response.status+"" instead of JSON. Check the API application and authentication."");}",!
    Write "  if(!response.ok||!result.ok)throw new Error(result.message||""REST request failed."");",!
    Write "  return result.message;",!
    Write "}",!
    Write "function xmlEscape(value){return String(value).replace(/[&<>""']/g,c=>({""&"":""&amp;"",""<"":""&lt;"","">"":""&gt;"",'""':""&quot;"",""'"":""&apos;""}[c]));}",!
    Write "function xmlText(doc,name){const node=Array.from(doc.getElementsByTagName(""*"")).find(n=>n.localName.toLowerCase()===name.toLowerCase());return node?node.textContent:"""";}",!
    Write "async function soapRequest(action,id,data){",!
    Write "  const method={create:""CreateHub"",update:""UpdateHub"",delete:""DeleteHub""}[action];",!
    Write "  const args=(id?{id}:{});if(data){args.code=data.code;args.name=data.name;}",!
    Write "  const fields=Object.entries(args).map(([k,v])=>""<""+k+"">""+xmlEscape(v)+""</""+k+"">"").join("""");",!
    Write "  const ns=""urn:IoT:HubService"";",!
    Write "  const xml='<?xml version=""1.0"" encoding=""UTF-8""?><soap:Envelope xmlns:soap=""http://schemas.xmlsoap.org/soap/envelope/""><soap:Body><'+method+' xmlns=""'+ns+'"">'+fields+'</'+method+'></soap:Body></soap:Envelope>';",!
    Write "  const response=await fetch(""/csp/iot08/IoT.HubSOAP.cls"",{method:""POST"",credentials:""same-origin"",headers:headersFor({""Content-Type"":""text/xml; charset=utf-8"",""SOAPAction"":'""'+ns+'/IoT.HubSOAP.'+method+'""'}),body:xml});",!
    Write "  checkAuth(response);",!
    Write "  const doc=new DOMParser().parseFromString(await response.text(),""application/xml"");",!
    Write "  const fault=xmlText(doc,""faultstring"");if(fault)throw new Error(fault);",!
    Write "  const success=xmlText(doc,""Success"");const message=xmlText(doc,""Message"");",!
    Write "  if(!response.ok||![""true"",""1""].includes(success.toLowerCase()))throw new Error(message||""SOAP request failed. Check the SOAP endpoint and authentication."");",!
    Write "  return message||""SOAP request completed."";",!
    Write "}",!
    Write "async function refreshTable(){",!
    Write "  const response=await fetch(location.pathname,{credentials:""same-origin"",cache:""no-store""});",!
    Write "  if(!response.ok)throw new Error(""Can't reload CSP table."");",!
    Write "  const doc=new DOMParser().parseFromString(await response.text(),""text/html"");",!
    Write "  const rows=doc.getElementById(""hubRows""),count=doc.getElementById(""hubCount"");",!
    Write "  if(!rows||!count)throw new Error(""CSP session expired. Reload the page and sign in."");",!
    Write "  $(""hubRows"").replaceChildren(...Array.from(rows.children));",!
    Write "  $(""hubCount"").textContent=count.textContent;",!
    Write "}",!
    Write "async function execute(action,id,data){",!
    Write "  if(busy)return;",!
    Write "  setBusy(true);const mode=$(""transport"").value;",!
    Write "  try{",!
    Write "    const message=await(mode===""REST""?restRequest(action,id,data):soapRequest(action,id,data));",!
    Write "    clearEditor();",!
    Write "    try{await refreshTable();setStatus(mode+"": ""+message);}catch(e){setStatus(mode+"": ""+message+"" Refresh failed: ""+e.message,true);}",!
    Write "  }catch(e){setStatus(mode+"": ""+e.message,true);}",!
    Write "  finally{setBusy(false);}",!
    Write "}",!
    Write "$(""hubForm"").addEventListener(""submit"",e=>{e.preventDefault();execute(selectedId?""update"":""create"",selectedId,{code:$(""code"").value.trim(),name:$(""name"").value.trim()});});",!
    Write "$(""hubRows"").addEventListener(""click"",e=>{const btn=e.target.closest(""button[data-action]"");if(!btn||busy)return;const row=btn.closest(""tr"");if(btn.dataset.action===""edit"")editRow(row);else if(confirm(""Delete hub ""+row.children[1].textContent+"" using ""+$(""transport"").value+""?""))execute(""delete"",row.dataset.id);});",!
    Write "$(""newButton"").onclick=()=>{clearEditor();$(""code"").focus();};",!
    Write "$(""cancelButton"").onclick=clearEditor;",!
    Write "$(""refreshButton"").onclick=async()=>{if(busy)return;setBusy(true);try{await refreshTable();setStatus(""Table refreshed from IRIS."");}catch(e){setStatus(e.message,true);}finally{setBusy(false);}};",!
    Write "$(""authButton"").onclick=()=>$(""authDialog"").showModal();",!
    Write "$(""closeAuth"").onclick=()=>$(""authDialog"").close();",!
    Write "$(""clearAuth"").onclick=()=>{auth="""";$(""apiPassword"").value="""";$(""authDialog"").close();setStatus(""API credentials cleared."");};",!
    Write "$(""authForm"").addEventListener(""submit"",e=>{e.preventDefault();if(!originIsLocal){$(""authDialog"").close();setStatus(""For this local lab, use http://127.0.0.1:52773."",true);return;}const raw=$(""apiUser"").value+"":""+$(""apiPassword"").value;auth=""Basic ""+btoa(String.fromCharCode(...new TextEncoder().encode(raw)));$(""apiPassword"").value="""";$(""authDialog"").close();setStatus(""API credentials set. Retry th"
    Write "e operation."");});",!
    Write "</script>",!
    Write "</body>",!
    Write "</html>",!
    Quit 1
}

ClassMethod Escape(value As %String) As %String
{
    Quit $ZConvert(value,"O","HTML")
}
}
