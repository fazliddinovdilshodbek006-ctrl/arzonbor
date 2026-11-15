import json,re,sys
sys.path.insert(0,'/home/claude')
from zs import zs
from ms import ms
from batch import size,tsize,q,brand
ALIAS={'makfa':['makfa','макфа'],'nestle':['nestle','нестле'],'milka':['milka'],'president':['president'],'hochland':['hochland'],'danone':['danone','активия'],'actimel':['actimel']}
cache={}
def mcache(b):
    if b not in cache:
        r=[]
        for a in ALIAS.get(b,[b]): r+=ms(a,200)
        cache[b]=r
    return cache[b]
KEYS={'гречка':['греч'],'перловка':['перлов'],'сули':['овся','геркулес'],'сўли':['овся','геркулес'],'олий нав':['мука','высш'],'qaymoqli':['сливоч'],'қаймоқли':['сливоч'],'қўзиқоринли':['гриб'],'нордон сутли тузланмаган':['кислослив','несолен'],'ўтлар':['зелен'],'коктейл':['коктейл'],'шоколадли':['шокол'],'қулубнай':['клубн'],'tvorog':['творог'],'чизбургер':['чизбург'],'fetaksa':['фетакс'],'plastinka':['ломтик','нарез']}
def score(n,t,b,sz):
    tl=t.lower(); sc=0
    if b in tl or any(a in tl for a in ALIAS.get(b,[])): sc+=2
    ts=tsize(t.replace('гр.','г').replace('гр','г'))
    if sz and sz in ts: sc+=3
    elif sz and ts: sc-=2
    nl=n.lower()
    for k,vs in KEYS.items():
        if k in nl:
            sc+= 2 if any(v in tl for v in vs) else -2
    words=[w for w in re.findall(r'[a-zа-яё]{4,}',q(n).lower()) if w!=b and w not in('бутилка','tetra','brick','aseptic')]
    sc+=sum(1 for w in words if w[:5] in tl)
    return sc
def run(items,out):
    res=json.load(open(out)) if __import__('os').path.exists(out) else {}
    for k,n,c in items:
        if k in res: continue
        sz=size(n); b=brand(n)
        cands=[(t,u,i,'magnit') for t,u,i in mcache(b)]
        cands+=[(t,u,i,'zakaz') for t,u,i in zs(q(n),10)]
        sc=sorted([(score(n,t,b,sz),t,u,i,s) for t,u,i,s in cands],key=lambda x:-x[0])[:3]
        res[k]={'name':n,'cat':c,'top':sc}
        print(k,n,'=>',sc[0][0] if sc else None,'|',sc[0][1] if sc else '',flush=True)
        json.dump(res,open(out,'w'),ensure_ascii=False)
if __name__=='__main__':
    items=json.load(open(sys.argv[1]))[int(sys.argv[2]):int(sys.argv[3])]
    run([x for x in items if x[2]!='MEVA_SABZAVOT'],sys.argv[4])
