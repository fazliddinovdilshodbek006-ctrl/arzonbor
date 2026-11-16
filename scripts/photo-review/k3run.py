import sys,json,os,hashlib,subprocess
sys.path.insert(0,'/home/claude/tools')
from yimg import yimg
from ybatch import score
from concurrent.futures import ThreadPoolExecutor
items=json.load(open(sys.argv[1]));outp=sys.argv[2]
res=json.load(open(outp)) if os.path.exists(outp) else {}
def dl(u):
    f='yimgs/'+hashlib.md5(u.encode()).hexdigest()[:16]+'.img'
    if not os.path.exists(f): subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',f,u],capture_output=True)
    return f
def one(it):
    z,n,qs=it;urls=[]
    for q in qs:
        try: urls+=[r[0] for r in yimg(q,8)][:6]
        except: pass
    urls=list(dict.fromkeys(urls))[:10];c=[]
    for u in urls:
        f=dl(u);s,m=score(f)
        if s>0: c.append(dict(img=u,file=f,s=round(s,3),meta=m))
    c.sort(key=lambda x:-x['s'])
    return z,dict(name=n,cat=os.environ.get('CAT','SHIRINLIK_GAZAK'),cands=c[:3])
todo=[i for i in items if i[0] not in res]
with ThreadPoolExecutor(12) as ex:
    for k,(z,v) in enumerate(ex.map(one,todo)):
        res[z]=v
        if k%20==0: json.dump(res,open(outp+'.tmp','w'),ensure_ascii=False);os.replace(outp+'.tmp',outp);print(k,len(todo),flush=True)
json.dump(res,open(outp+'.tmp','w'),ensure_ascii=False);os.replace(outp+'.tmp',outp);print('done')
