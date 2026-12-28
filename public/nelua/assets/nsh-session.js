(() => {
//__HEAD__
var c=Symbol.for("imba");var d=new Map,_=globalThis[c]||(globalThis[c]={counter:0,classes:d});function f(e){var t;return((t=e==null?void 0:e.toIterable)==null?void 0:t.call(e))||e}var r={cache:{},self:null,target:null,proxy:new Proxy({},{apply:(e,t,o)=>Reflect.apply(r.target,t,o),get:(e,t)=>{let o=Reflect.get(r.target,t,r.self);return o instanceof Function?o.bind(r.self):o},set:(e,t,o,n)=>Reflect.set(r.target,t,o,r.self)})};var u=globalThis.document.getElementById("replay"),i=Array.from(globalThis.document.querySelectorAll("#screen p")),p=window.matchMedia("(prefers-reduced-motion: reduce)"),l;function s(){clearTimeout(l);for(let e=0,t=f(i),o=t.length;e<o;e++){let n=t[e];n.hidden=!1}return u.hidden=p.matches}function a(e){return e==i.length?s():(i[e].hidden=!1,l=setTimeout(a,670,e+1))}u.addEventListener("click",function(){clearTimeout(l);for(let e=0,t=f(i),o=t.length;e<o;e++){let n=t[e];n.hidden=!0}return a(0)});p.addEventListener("change",s);s();
//__FOOT__

})();
