import json,subprocess,re,glob,os,math,collections
PR='/home/claude/tools/scripts/photo-review'
mainimg={os.path.basename(p)[:-5] for p in subprocess.check_output(['git','-C','/home/claude/tools','ls-tree','-r','--name-only','origin/main','apps/miniapp/public/products']).decode().split() if p.endswith('.webp')}
cards={}
for f in glob.glob(PR+'/*/*.webp'):
    cards.setdefault(os.path.basename(f)[:-5],f)
rows=[l.split('\t') for l in subprocess.check_output(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-AtF','\t','-c','select p.id,p.name,coalesce(p."nameRu",\'\'),coalesce(p."nameLatin",\'\'),p.category,string_agg(pr."storeId",\',\') from "Product" p join "Price" pr on pr."productId"=p.id group by 1,2,3,4,5']).decode().split('\n') if l]
TR=dict(zip('абвгдеёжзийклмнопрстуфхцчшщъыьэюяқғўҳ',['a','b','v','g','d','e','e','j','z','i','y','k','l','m','n','o','p','r','s','t','u','f','x','ts','ch','sh','sh','','i','','e','yu','ya','q','g','o','h']))
def tr(s): return ''.join(TR.get(c,c) for c in s.lower())
STOP=set('va bilan ta tamli tamli ml l kg g gr gramm litr dona pet butilkada butilka paket pakt pachka banka shisha tetra pakda karopka korobka polietilen plastik idish sht li ning uchun the and for with ozbek'.split())
def size(s):
    s=s.lower().replace(',','.')
    out=set()
    for v,u in re.findall(r'(\d+(?:\.\d+)?)\s*(kg|кг|gr|g|г|гр|ml|мл|l|л|litr|литр)\b',s):
        v=float(v);u=tr(u)
        if u in('kg',):v*=1000;u='g'
        elif u in('g','gr'):u='g'
        elif u in('ml',):v/=1000;u='l'
        else:u='l'
        out.add(f'{round(v,3)}{u}')
    return out
def toks(s):
    s=tr(s);s=re.sub(r"[\'`ʻ’]",'',s)
    return {w for w in re.findall(r'[a-z]{3,}',s) if w not in STOP}
P={}
for pid,n,ru,la,cat,st in rows:
    txt=' '.join([n,ru,la])
    P[pid]=dict(name=n,cat=cat,st=set(st.split(',')),t=toks(txt),sz=size(txt),img=(pid in mainimg or pid in cards))
df=collections.Counter(w for p in P.values() for w in p['t']);N=len(P)
idf=lambda w:math.log(N/(1+df[w]))
O=[k for k,p in P.items() if p['img']];U=[k for k,p in P.items() if not p['img']]
idx=collections.defaultdict(list)
for k in O:
    for w in P[k]['t']:
        if df[w]<400: idx[w].append(k)
res=[]
for u in U:
    pu=P[u];cand=collections.Counter()
    for w in pu['t']:
        for k in idx.get(w,[]): cand[k]+=1
    best=None
    for k,_ in cand.most_common(60):
        pk=P[k]
        if pk['st']&pu['st'] and not (pu['st']-pk['st']): continue  # same store set: different product
        if pu['sz'] and pk['sz'] and not (pu['sz']&pk['sz']): continue
        if bool(pu['sz'])!=bool(pk['sz']): continue
        sh=pu['t']&pk['t']
        if not sh: continue
        s=sum(idf(w) for w in sh)/max(1e-9,sum(idf(w) for w in pu['t']|pk['t']))
        rare=max(idf(w) for w in sh)
        if s>=0.45 and rare>=5 and (best is None or s>best[0]): best=(s,k)
    if best: res.append((u,best[1],round(best[0],3)))
res.sort(key=lambda x:-x[2])
json.dump(res,open('pairs.json','w'),ensure_ascii=False)
print(len(U),len(O),'pairs',len(res),collections.Counter(u[:3] for u,_,_ in res))
