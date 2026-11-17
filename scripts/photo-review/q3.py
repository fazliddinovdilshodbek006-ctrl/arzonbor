import sys,json,hashlib,os,subprocess
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from yimg import yimg
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
import numpy as np
Q=json.load(open(sys.argv[1]));out_json=sys.argv[2]
res=json.load(open(out_json)) if os.path.exists(out_json) else {}
def dl(u):
    f='r2/'+hashlib.md5(u.encode()).hexdigest()[:12]+'.img'
    if not os.path.exists(f): subprocess.run(['curl','-sSL','--max-time','20','-A','Mozilla/5.0','-o',f,u],capture_output=True)
    try:
        im=Image.open(f);s=im.size
        a=np.asarray(im.convert('L').resize((100,100))).astype(int);b=np.concatenate([a[0],a[-1],a[:,0],a[:,-1]]);w=(b>235).mean()
        return f,s,round(w,2)
    except: return None
def one(item):
    z,qs=item;urls=[]
    for q in qs:
        try: urls+=[r[0] for r in yimg(q,12)]
        except: pass
    urls=list(dict.fromkeys(urls))[:20]
    with ThreadPoolExecutor(8) as ex: r=list(ex.map(dl,urls))
    L=[[u,x[0],x[1],x[2]] for u,x in zip(urls,r) if x and min(x[1])>=350]
    L.sort(key=lambda t:-t[3])
    return z,L
todo=[(z,q) for z,q in Q.items() if z not in res]
with ThreadPoolExecutor(4) as ex:
    for i,(z,L) in enumerate(ex.map(one,todo)):
        res[z]=L
        if i%10==0: json.dump(res,open(out_json,'w'));print(i,len(todo),flush=True)
json.dump(res,open(out_json,'w'));print('done')
