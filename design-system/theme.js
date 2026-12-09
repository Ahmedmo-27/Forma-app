/* Shared preview switches for index.html + concept.html + icons.html, remembered per browser:
   - #themeSel : light / dark (defaults to the OS preference)
   - #gymSel   : which sample gym palette (seed + background) the derived roles come from
   - #langSel2 : English (LTR) / Arabic (RTL) — concept copy swaps via data-ar attributes
   Storage failures (private mode, file://) are ignored. */
(function(){
  var root=document.documentElement;
  function get(k){try{return localStorage.getItem(k);}catch(e){return null;}}
  function put(k,v){try{localStorage.setItem(k,v);}catch(e){}}
  var theme=get('ds-theme');
  if(theme===null && window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches) theme='dark';
  var gym=get('ds-gym')||'', lang=get('ds-lang')||'en';
  function setAttr(n,v){ if(v) root.setAttribute(n,v); else root.removeAttribute(n); }
  setAttr('data-theme',theme); setAttr('data-gym',gym);
  function applyLang(v){
    root.setAttribute('lang',v); root.setAttribute('dir',v==='ar'?'rtl':'ltr');
    document.querySelectorAll('[data-ar]').forEach(function(el){
      if(!el.hasAttribute('data-en')) el.setAttribute('data-en',el.innerHTML);
      el.innerHTML=v==='ar'?el.getAttribute('data-ar'):el.getAttribute('data-en');
    });
  }
  document.addEventListener('DOMContentLoaded',function(){
    var t=document.getElementById('themeSel'), g=document.getElementById('gymSel'), l=document.getElementById('langSel2');
    if(t){ t.value=theme||''; t.addEventListener('change',function(){ setAttr('data-theme',t.value); put('ds-theme',t.value); }); }
    if(g){ g.value=gym; g.addEventListener('change',function(){ setAttr('data-gym',g.value); put('ds-gym',g.value); }); }
    if(l){ l.value=lang; applyLang(lang); l.addEventListener('change',function(){ applyLang(l.value); put('ds-lang',l.value); }); }
  });
})();
