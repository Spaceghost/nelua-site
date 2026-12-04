//__HEAD__
var v=Symbol.for("imba");var U=new Map,q=globalThis[v]||(globalThis[v]={counter:0,classes:U});function _(e){var t;return((t=e==null?void 0:e.toIterable)==null?void 0:t.call(e))||e}var h={cache:{},self:null,target:null,proxy:new Proxy({},{apply:(e,t,o)=>Reflect.apply(h.target,t,o),get:(e,t)=>{let o=Reflect.get(h.target,t,h.self);return o instanceof Function?o.bind(h.self):o},set:(e,t,o,n)=>Reflect.set(h.target,t,o,h.self)})};var w=[{id:"orbit",name:"Orbit plot",note:"Change radius or turns and see how the output changes. The coordinates use the C math library.",source:`require 'math'
require 'io'

local radius: number = 6
local turns = 2

for row = -7, 7 do
  for col = -15, 15 do
    local lit = false
    for i = 0, 63 do
      local a = i * math.pi / 32
      local r = radius + math.sin(a * turns) * 2
      local x = math.floor(math.cos(a) * r * 1.7 + 0.5)
      local y = math.floor(math.sin(a) * r + 0.5)
      if x == col and y == row then lit = true end
    end
    io.write(lit and '*' or ' ')
  end
  io.write('\\n')
end
`},{id:"optional",name:"Check a missing value",note:"Try changing find(2) to find(1), or delete the nil case to see an exhaustiveness error.",source:`require 'optional'

local function find(id: integer): integer?
  if id == 1 then return 42 end
  return nil
end

local value = find(2)
match value do
case local n: integer then
  print('Found', n)
case nil then
  print('No value for that ID')
end
`},{id:"comptime",name:"Compute at compile time",note:"Find the precomputed value in the emitted C and see what runs when you launch the program.",source:`local function tiles(width: integer, height: integer): integer <comptime>
  return width * height
end

local total = comptime(tiles(16, 16))
print('Tiles:', total)
`},{id:"c-call",name:"Call C directly",note:"Declare puts from the C standard library and follow the call into generated C.",source:`local function puts(text: cstring): cint
  <cimport, nodecl, cinclude '<stdio.h>'> end

puts('Hello through C')
`},{id:"export",name:"Export a C interface",note:"Choose Generate header to see the declaration a C host would include.",source:`local function double(value: cint): cint <cexport 'nelua_double'>
  return value * 2
end

print(double(21))
`},{id:"syntax",name:"Extend the language",note:"The opt-in syntax pack expands the loop and assignment before C generation.",source:`#syntax 'syntax.all'

local total = 0
times 5 as i do total += i end
print(total)
`}];var r=function(e){return globalThis.document.getElementById(e)},c=r("studio-source"),F=r("studio-result"),s=r("studio-view"),p=r("studio-status"),b=r("studio-example"),L=r("studio-optimization"),j=r("studio-stop"),C=r("studio-download"),k=["run","emit","header","build"],W=globalThis.document.currentScript,z=new URL("./worker.js",W.src),A=["source","c","wasm","run"],l,i,$,B=0,f={},m,d="",y=w[0];function a(e,t){var o;let n=r("studio-stage-"+e);return t?n.dataset.state=t:(o=n.dataset.state,delete n.dataset.state,o)}function g(){let e=s.value;return F.textContent=e=="console"?d||"Build messages and program output will appear here.":f[e]||"Generate this file from the current Nelua source.",C.disabled=e=="console"?!m:!f[e],C.textContent=e=="console"?"Download Wasm":"Download "+(e=="c"?"C":"header")}function D(){f={},m=null,d="";for(let e=0,t=_(A),o=t.length;e<o;e++){let n=t[e];a(n,n=="source"?"ready":"")}return g()}function I(e){return y=w.find(function(t){return t.id==e})||w[0],b.value=y.id,c.value=y.source,r("studio-example-note").textContent=y.note,D(),p.textContent="Example loaded. Choose a build action to begin."}function P(e){b.disabled=e,L.disabled=e,c.readOnly=e;for(let t=0,o=_(k),n=o.length;t<n;t++){let x=o[t];r("studio-"+x).disabled=e}return j.hidden=!e}function S(e){return clearTimeout($),i=null,P(!1),p.textContent=e,g()}function T(e){if(l&&l.terminate(),l=null,i)return a(i.stage,""),S(e)}function H(e){return clearTimeout($),$=setTimeout(function(){return T("The current stage timed out. Edit the program or try again.")},e*1e3)}function u(e){return d+=e,d=d.slice(-131072)}function N(e){let t=e.data;if(i&&t.id==i.id){switch(t.kind){case"status":{i.stage=t.stage,a(t.stage,"active"),p.textContent=t.label,H(t.stage=="wasm"?120:8);break}case"c":{f.c=t.text,a("c","ready"),u(t.log);break}case"header":{f.header=t.text,a("c","ready"),u(t.log),s.value="header";break}case"wasm":{m=t.bytes,a("wasm","ready"),u(t.log),i.action!="run"&&u("WebAssembly built. "+m.byteLength.toLocaleString()+` bytes.
`);break}case"run":{a("run",t.code==0?"ready":"error"),u(t.output),u(t.errors),u(`
Process exit: `+t.code+`
`),i.exitCode=t.code;break}case"done":{let o={emit:"Generated C is ready.",header:"The C header is ready.",build:"WebAssembly built. Run it or download the module.",run:i.exitCode==0?"Program finished.":"Program exited with an error."};S(o[t.action]);break}case"error":{a(t.stage,"error"),u(t.text),s.value="console",S("Build or execution stopped. See the console.");break}}return g()}}function M(e){if(!i){if(!c.value.trim()){p.textContent="Enter a Nelua program before building.",c.focus();return}return l||(l=new Worker(z),l.onmessage=N,l.onerror=function(){return T("The browser could not load the compiler worker. Reload and try again.")}),i={id:++B,stage:"c",action:e},d="",e=="run"&&a("run",""),s.value=e=="emit"?"c":e=="header"?"header":"console",P(!0),p.textContent="Opening the compiler…",g(),H(20),l.postMessage({id:i.id,source:c.value,action:e,optimization:L.value})}}function E(e,t,o){let n=URL.createObjectURL(new Blob([e],{type:o})),x=globalThis.document.createElement("a");return x.href=n,x.download=t,x.click(),setTimeout(function(){return URL.revokeObjectURL(n)},1e3)}for(let e=0,t=_(k),o=t.length;e<o;e++){let n=t[e];r("studio-"+n).addEventListener("click",function(){return M(n)})}c.addEventListener("input",function(){return D(),p.textContent="Source changed. Build again to refresh the results."});L.addEventListener("change",function(){return m=null,d="",a("wasm",""),a("run",""),g(),p.textContent="Optimization changed. Build again to compare the WebAssembly."});s.addEventListener("change",g);b.addEventListener("change",function(){I(b.value);let e=new URL(location.href);return e.searchParams.set("example",y.id),history.replaceState(null,"",e)});j.addEventListener("click",function(){return T("Stopped. The editor is ready.")});r("studio-source-download").addEventListener("click",function(){return E(c.value,"program.nelua","text/plain")});C.addEventListener("click",function(){if(s.value=="console"&&m)return E(m,"program.wasm","application/wasm");if(f[s.value])return E(f[s.value],s.value=="c"?"program.c":"program.h","text/plain")});c.addEventListener("keydown",function(e){if(e.key=="Enter"&&(e.ctrlKey||e.metaKey))return e.preventDefault(),M("run")});var R=new URLSearchParams(location.search).get("example");R&&I(R);a("source","ready");P(!1);
//__FOOT__
