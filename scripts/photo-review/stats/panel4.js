/* Holat paneli v2 (4 do'kon, Chat C): do'kon / katalog bo'yicha rasm foizlari + rasmsiz mahsulotlar ro'yxati. Ma'lumot: window.ARZ_STATS (botdagi baza holati). */
(function(){
var S=window.ARZ_STATS;if(!S)return;
var CL={ICHIMLIK:'Ichimliklar',SUT_TUXUM:'Sut va tuxum',GOSHT_KOLBASA:"Go'sht va kolbasa",NON:'Non',MEVA_SABZAVOT:'Meva-sabzavot',YORMA_DON:'Yorma-don',SHIRINLIK_GAZAK:'Shirinlik va gazak',MAISHIY_KIMYO:'Maishiy kimyo'};
var STORES=[[1,'Zelen (asosiy do\'kon)'],[2,'Zelen 1-filiali (Neoclassic)'],[4,'Bisyor'],[8,'Anora']];
var LISTS=[['m','Rasm topildi, lekin mos emas — moslash kerak'],['t','Internetda topilmadi'],['n','Nomidan nima ekani noma\'lum'],['q','Hali qidirilmagan / navbatda'],['x','Pishiriqlar — rasm qo\'yilmaydi']];
var css='.st-wrap{background:var(--surface);border:1px solid var(--border);border-radius:14px;padding:16px;margin:14px 0;box-shadow:var(--shadow)}'+
'.st-wrap h2{font-size:17px;margin:0 0 4px;font-weight:800}.st-sub{color:var(--muted-dark);font-size:12.5px;margin:0 0 12px}'+
'.st-big{display:flex;flex-wrap:wrap;gap:12px;margin-bottom:12px}.st-box{flex:1 1 260px;border:1px solid var(--border);border-radius:12px;padding:12px;background:var(--surface-alt)}'+
'.st-box h3{margin:0 0 6px;font-size:14px}.st-pct{font-size:26px;font-weight:800;color:var(--primary);font-variant-numeric:tabular-nums}.st-pct small{font-size:13px;color:var(--muted-dark);font-weight:600}'+
'.st-bar{display:flex;height:12px;border-radius:99px;overflow:hidden;background:var(--missing-tint);margin:6px 0}.st-bar i{display:block;height:100%}'+
'.c-bot{background:var(--primary)}.c-ok{background:#7FB89A}.c-wait{background:var(--check)}.c-redo{background:var(--check-strong)}'+
'.st-leg{display:flex;flex-wrap:wrap;gap:4px 12px;font-size:12px;color:var(--muted-dark)}.st-leg b{display:inline-block;width:9px;height:9px;border-radius:2px;margin-right:4px;vertical-align:-1px}'+
'.st-tbl{width:100%;border-collapse:collapse;font-size:12.5px;margin-top:8px}.st-tbl th,.st-tbl td{padding:5px 6px;border-bottom:1px solid var(--border);text-align:right;font-variant-numeric:tabular-nums;white-space:nowrap}'+
'.st-tbl th:first-child,.st-tbl td:first-child{text-align:left}.st-tbl td.bar{width:30%;min-width:80px}.st-tbl .st-bar{margin:0;height:8px}'+
'details.st-d{margin-top:10px}details.st-d>summary{cursor:pointer;font-weight:700;font-size:13.5px;padding:6px 0}'+
'.st-tabs{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0}.st-tabs button,.st-ctl select{border:1px solid var(--border-strong);background:var(--surface-alt);color:var(--ink);border-radius:999px;padding:5px 11px;font:600 12.5px inherit;cursor:pointer}'+
'.st-tabs button[aria-pressed="true"]{background:var(--primary);border-color:var(--primary);color:#fff}'+
'.st-ctl{display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px}.st-ctl input{flex:1 1 180px;border:1px solid var(--border-strong);border-radius:8px;padding:6px 9px;font:13px inherit;background:var(--surface);color:var(--ink)}'+
'.st-list{list-style:none;margin:0;padding:0;font-size:12.5px}.st-list li{padding:6px 2px;border-bottom:1px solid var(--border)}.st-list .id-tag{margin-right:6px}.st-list .why{display:block;color:var(--muted-dark);font-size:11.5px}'+
'.st-more{margin-top:8px;border:1px solid var(--border-strong);background:var(--surface-alt);color:var(--ink);border-radius:8px;padding:6px 12px;font:600 12.5px inherit;cursor:pointer}';
var st=document.createElement('style');st.textContent=css;document.head.appendChild(st);
var box=document.createElement('section');box.className='st-wrap';box.id='holat';
var old=document.getElementById('holat');if(old)old.remove();
var anchor=document.querySelector('.summary-bar')||document.querySelector('header.top');
if(anchor&&anchor.parentNode)anchor.parentNode.insertBefore(box,anchor);else document.body.prepend(box);
function pageState(){var m={};[].forEach.call(document.querySelectorAll('article.card'),function(c){var t=c.querySelector('.id-tag');if(!t)return;var id=t.textContent.trim();m[id]=c.classList.contains('rv-is-ok')?'ok':c.classList.contains('rv-is-redo')?'redo':'wait'});return m}
function stateOf(p,pg){if(p[4])return 'bot';if(p[5]==='x')return 'x';return pg[p[0]]||'none'}
function pct(a,b){return b?Math.round(a*1000/b)/10:0}
function z(){return {all:0,bot:0,ok:0,wait:0,redo:0,none:0,x:0}}
function add(o,s){o[s]++;if(s!=='x')o.all++}
function bar(o){if(!o.all)return '<div class="st-bar"></div>';return '<div class="st-bar">'+[['bot','c-bot'],['ok','c-ok'],['wait','c-wait'],['redo','c-redo']].map(function(k){return o[k[0]]?'<i class="'+k[1]+'" style="width:'+(o[k[0]]*100/o.all)+'%"></i>':''}).join('')+'</div>'}
function bigBox(title,o){var done=o.bot;return '<div class="st-box"><h3>'+title+'</h3><div class="st-pct">'+pct(done,o.all)+'% <small>botda rasm bor · '+done+' / '+o.all+'</small></div>'+bar(o)+
'<div class="st-leg"><span><b class="c-ok"></b>Tasdiqlangan, PR kutmoqda: '+o.ok+' ('+pct(o.ok,o.all)+'%)</span><span><b class="c-wait"></b>Tekshiruvda: '+o.wait+' ('+pct(o.wait,o.all)+'%)</span><span><b class="c-redo"></b>Qayta ishlashda: '+o.redo+'</span><span><b style="background:var(--missing-tint);border:1px solid var(--border-strong)"></b>Rasmsiz: '+o.none+' ('+pct(o.none,o.all)+'%)</span></div>'+
'<div class="st-leg" style="margin-top:4px"><span><strong>Bajarildi (botda + tasdiqlangan): '+pct(o.bot+o.ok,o.all)+'%</strong></span><span><strong>Qoldi: '+pct(o.all-o.bot-o.ok,o.all)+'%</strong></span></div></div>'}
function table(rows){return '<div style="overflow-x:auto"><table class="st-tbl"><thead><tr><th>Katalog</th><th>Jami</th><th>Botda</th><th>Tasdiq.</th><th>Tekshir.</th><th>Rasmsiz</th><th>Bajarildi</th><th></th></tr></thead><tbody>'+rows.map(function(r){var o=r[1];return '<tr><td>'+r[0]+'</td><td>'+o.all+'</td><td>'+o.bot+' ('+pct(o.bot,o.all)+'%)</td><td>'+o.ok+'</td><td>'+(o.wait+o.redo)+'</td><td>'+o.none+' ('+pct(o.none,o.all)+'%)</td><td><strong>'+pct(o.bot+o.ok,o.all)+'%</strong></td><td class="bar">'+bar(o)+'</td></tr>'}).join('')+'</tbody></table></div>'}
var lt='m',lq='',ls='0',lc='-1',lim=150,lastSig='';
function e(s){return String(s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})}
function render(force){
  var pg=pageState();var sig=JSON.stringify(pg).length+':'+Object.keys(pg).length+':'+Object.values(pg).join('').length+Object.values(pg).filter(function(v){return v==='ok'}).length+'/'+Object.values(pg).filter(function(v){return v==='redo'}).length;
  if(!force&&sig===lastSig)return;lastSig=sig;
  var tot=z(),byS={1:z(),2:z(),4:z(),8:z()},byC={1:{},2:{},4:{},8:{}},lists={};LISTS.forEach(function(l){lists[l[0]]=[]});
  S.p.forEach(function(p){var s=stateOf(p,pg);add(tot,s);STORES.forEach(function(x){if(p[3]&x[0]){add(byS[x[0]],s);var c=byC[x[0]][p[2]]=byC[x[0]][p[2]]||z();add(c,s)}});
    if((s==='none'||s==='x')&&lists[p[5]])lists[p[5]].push(p)});
  var h='<h2>Rasm qo\'yish holati</h2><p class="st-sub">Botdagi bazaga ko\'ra ('+e(S.built)+'), sahifadagi tasdiq belgilari bilan birga avtomatik yangilanadi. Bir mahsulot ikkala do\'konda sotilsa, umumiy sonda bir marta sanaladi. Pishiriqlar ('+tot.x+' ta) hisobga olinmagan.</p>';
  h+='<div class="st-big">'+bigBox('Hamma do\'konlar — umumiy ('+tot.all+' mahsulot)',tot)+STORES.map(function(x){return bigBox(x[1],byS[x[0]])}).join('')+'</div>';
  STORES.forEach(function(x){h+='<details class="st-d"><summary>'+x[1]+' — kataloglar bo\'yicha</summary>'+table(S.cats.map(function(c,i){return [CL[c]||c,byC[x[0]][i]||z()]}).filter(function(r){return r[1].all||r[1].x}))+'</details>'});
  h+='<details class="st-d" id="st-lists"'+(document.getElementById('st-lists')&&document.getElementById('st-lists').open?' open':'')+'><summary>Rasmsiz mahsulotlar ro\'yxatlari</summary><div class="st-tabs">'+LISTS.map(function(l){return '<button type="button" data-l="'+l[0]+'" aria-pressed="'+(l[0]===lt)+'">'+l[1]+' · '+lists[l[0]].length+'</button>'}).join('')+'</div>'+
    '<div class="st-ctl"><input type="search" placeholder="Nomi yoki id bo\'yicha qidirish" value="'+e(lq)+'"><select data-k="s"><option value="0">Hamma do\'kon</option>'+STORES.map(function(x){return '<option value="'+x[0]+'"'+(ls==x[0]?' selected':'')+'>'+x[1]+'</option>'}).join('')+'</select><select data-k="c"><option value="-1">Hamma katalog</option>'+S.cats.map(function(c,i){return '<option value="'+i+'"'+(lc==i?' selected':'')+'>'+(CL[c]||c)+'</option>'}).join('')+'</select></div>';
  var q=lq.toLowerCase(),arr=lists[lt].filter(function(p){return (ls==='0'||(p[3]&+ls))&&(lc==='-1'||p[2]==+lc)&&(!q||p[1].toLowerCase().indexOf(q)>=0||p[0].indexOf(q)>=0)});
  h+='<p class="st-sub" style="margin:0 0 4px">Ko\'rsatilmoqda: '+Math.min(lim,arr.length)+' / '+arr.length+'</p><ul class="st-list">'+arr.slice(0,lim).map(function(p){return '<li><span class="id-tag">'+p[0]+'</span>'+e(p[1])+' <span class="why">'+e(CL[S.cats[p[2]]]||'')+(S.reasons[p[6]]?' · '+e(S.reasons[p[6]]):'')+'</span></li>'}).join('')+'</ul>'+(arr.length>lim?'<button type="button" class="st-more">Yana ko\'rsatish</button>':'')+'</details>';
  var inp=document.activeElement&&box.contains(document.activeElement)&&document.activeElement.tagName==='INPUT';
  box.innerHTML=h;
  box.querySelectorAll('.st-tabs button').forEach(function(b){b.onclick=function(){lt=b.dataset.l;lim=150;render(true)}});
  var i=box.querySelector('.st-ctl input');i.oninput=function(){lq=i.value;lim=150;render(true);var j=box.querySelector('.st-ctl input');j.focus();j.setSelectionRange(j.value.length,j.value.length)};
  if(inp){i.focus();i.setSelectionRange(i.value.length,i.value.length)}
  box.querySelectorAll('.st-ctl select').forEach(function(s){s.onchange=function(){if(s.dataset.k==='s')ls=s.value;else lc=s.value;lim=150;render(true)}});
  var mb=box.querySelector('.st-more');if(mb)mb.onclick=function(){lim+=300;render(true)};
}
function go(){render(true);setInterval(function(){if(!(document.activeElement&&box.contains(document.activeElement)))render(false)},2500)}
if(document.readyState!=='loading')setTimeout(go,600);else document.addEventListener('DOMContentLoaded',function(){setTimeout(go,600)});
})();
