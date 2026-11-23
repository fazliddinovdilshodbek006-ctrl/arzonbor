import sys,json,hashlib,os,subprocess,re
sys.path.insert(0,'/home/claude/work')
from yimg3 import yimg
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
import numpy as np
Q=json.load(open(sys.argv[1]));out_json=sys.argv[2]
res=json.load(open(out_json)) if os.path.exists(out_json) else {}
def bad(u):
    h=u.split('/')[2].lower() if u.startswith('http') and u.count('/')>=2 else ''
    return 'korzinka' in h or 'uzum' in h
def dl(u):
    f='r2/'+hashlib.md5(u.encode()).hexdigest()[:12]+'.img'
    if not os.path.exists(f): subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',f,u],capture_output=True)
    try:
        im=Image.open(f);s=im.size
        a=np.asarray(im.convert('L').resize((100,100))).astype(int);b=np.concatenate([a[0],a[-1],a[:,0],a[:,-1]]);w=(b>235).mean()
        fill=(a<235).mean()
        return f,s,float(round(w,2)),float(round(fill,2))
    except: return None
def one(item):
    z,(name,keys,qs)=item;c=[]
    for q in qs:
        try: c+=yimg(q,12)
        except: pass
    seen=set();sel=[]
    for img,pg,t in c:
        if img in seen or bad(img) or bad(pg or 'x://x/'): continue
        seen.add(img);txt=(img+' '+pg+' '+t).lower()
        sel.append((img,sum(k in txt for k in keys)))
    sel.sort(key=lambda x:-x[1]);sel=sel[:10]
    with ThreadPoolExecutor(6) as ex: r=list(ex.map(lambda x:dl(x[0]),sel))
    L=[[u,x[0],x[1],x[2],h,x[3]] for (u,h),x in zip(sel,r) if x and min(x[1])>=300]
    L.sort(key=lambda t:(-t[4],-int(t[3]>0.85),-t[3]))
    return z,L
todo=[(z,v) for z,v in Q.items() if z not in res]
with ThreadPoolExecutor(10) as ex:
    for i,(z,L) in enumerate(ex.map(one,todo)):
        res[z]=L
        if i%50==0: json.dump(res,open(out_json+'.tmp','w'));os.replace(out_json+'.tmp',out_json);print(i,len(todo),flush=True)
json.dump(res,open(out_json,'w'));print('done')
