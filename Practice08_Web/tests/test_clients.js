// Service request unit checks with mocked fetch and XML response DOM.
const assert=require("node:assert/strict");
const fs=require("node:fs"),vm=require("node:vm"),path=require("node:path");
const template=fs.readFileSync(path.join(__dirname,"../web/page.html"),"utf8");
const script=template.match(/<script>([\s\S]*?)<\/script>/)[1];
const nodes=new Map();
const doc={getElementById:id=>{if(!nodes.has(id))nodes.set(id,{addEventListener(){},showModal(){}});return nodes.get(id);}};
const calls=[];
let response={};
class MockDOMParser{parseFromString(){return {getElementsByTagName:()=>response.nodes||[]};}}
const ctx=vm.createContext({document:doc,location:{hostname:"127.0.0.1"},DOMParser:MockDOMParser,fetch:async(url,options)=>{calls.push({url,...options});return response;}});
vm.runInContext(script,ctx);
async function run(){
 const rest=[["create",null,"POST"],["update","25","PUT"],["delete","25","DELETE"]];
 for(const [action,id,method] of rest){
  response={status:method==="POST"?201:200,ok:true,json:async()=>({ok:true,message:"OK"})};
  assert.equal(await vm.runInContext(`restRequest("${action}",${JSON.stringify(id)},${action==="delete"?"null":'{"code":"P08","name":"Demo"}'})`,ctx),"OK");
  const call=calls.pop(); assert.equal(call.method,method);assert.equal(call.url,"/csp/iot08api/hubs"+(id?"/"+id:""));
  if(action!=="delete")assert.deepEqual(JSON.parse(call.body),{code:"P08",name:"Demo"});
 }
 for(const [action,id,method] of [["create",null,"CreateHub"],["update","25","UpdateHub"],["delete","25","DeleteHub"]]){
  response={status:200,ok:true,text:async()=>"<test/>",nodes:[{localName:"Success",textContent:"true"},{localName:"Message",textContent:"OK"}]};
  assert.equal(await vm.runInContext(`soapRequest("${action}",${JSON.stringify(id)},${action==="delete"?"null":'{"code":"P08","name":"A&B <Lab>"}'})`,ctx),"OK");
  const call=calls.pop();assert.equal(call.method,"POST");assert.equal(call.url,"/csp/iot08/IoT.HubSOAP.cls");
  assert.equal(call.headers.SOAPAction,'"urn:IoT:HubService/IoT.HubSOAP.'+method+'"');
  assert.ok(call.body.includes("<"+method+' xmlns="urn:IoT:HubService">'));if(id)assert.ok(call.body.includes("<id>25</id>"));
  if(action!=="delete")assert.ok(call.body.includes("<name>A&amp;B &lt;Lab&gt;</name>"));
 }
 response={status:409,ok:false,json:async()=>({ok:false,message:"Hub has connected devices."})};
 await assert.rejects(vm.runInContext('restRequest("delete","1",null)',ctx),/connected devices/);
 response={status:200,ok:true,text:async()=>"<test/>",nodes:[{localName:"Success",textContent:"false"},{localName:"Message",textContent:"Hub has connected devices."}]};
 await assert.rejects(vm.runInContext('soapRequest("delete","1",null)',ctx),/connected devices/);
 console.log("Mock client checks passed: six CRUD requests, XML escaping, REST and SOAP errors.");
}
run().catch(e=>{console.error(e);process.exit(1);});
