import json,base64,html,sys,re
# usage: mkjs.py ids.json(dict z->[name,cat,note]) imgdir out.js label
D=json.load(open(sys.argv[1]));imgdir=sys.argv[2];out=sys.argv[3];label=sys.argv[4]
H={}
for z,(n,c,note) in D.items():
    b='data:image/webp;base64,'+base64.b64encode(open(f'{imgdir}/{z}.webp','rb').read()).decode()
    nt=f'<p class="note">{html.escape(note)}</p>' if note else ''
    H.setdefault(c,[]).append(f'<article class="card status-check"><div class="thumb"><img src="{b}" alt="" loading="lazy" /></div><div class="card-body"><div class="card-top"><span class="pill status-check">Tekshirib ko\'ring</span><span class="id-tag">{z}</span></div><h3 class="name">{html.escape(n)}</h3>{nt}</div></article>')
H={c:''.join(v) for c,v in H.items()}
js=f"/* {label}. Faqat Chat A yangilaydi. */\n(function(){{var H="+json.dumps(H,ensure_ascii=False)+";\nObject.keys(H).forEach(function(c){var g=document.querySelector('#cat-'+c+' .grid');if(!g)return;var t=document.createElement('div');t.innerHTML=H[c];[].slice.call(t.querySelectorAll('article')).forEach(function(a){var id=a.querySelector('.id-tag').textContent;if([].some.call(document.querySelectorAll('article .id-tag'),function(x){return x.textContent==id}))return;g.appendChild(a)})});})();\n"
open(out,'w').write(js);print(len(D),len(js))
