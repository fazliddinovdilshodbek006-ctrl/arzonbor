# qs.py name.json out_prefix : {key:[q1,q2..]} -> sheet jpgs with numbered candidates, cands json
import sys,json,hashlib,os,subprocess
sys.path.insert(0,'/home/claude/work')
from yimg2 import yimg
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw
Q=json.load(open(sys.argv[1]));pre=sys.argv[2];N=int(os.environ.get('NC','8'))
ALLOW=os.environ.get('ALLOW','').split(',')
def bad(u):
    try: h=u.split('/')[2].lower()
    except: return False
    if h.endswith('.uz') or '.uz.' in h: return not any(a and a in h for a in ALLOW)
    return False
def dl(u):
    f='r2/'+hashlib.md5(u.encode()).hexdigest()[:12]+'.img'
    if not os.path.exists(f): subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',f,u],capture_output=True)
    try: im=Image.open(f);im.load();return f if min(im.size)>=250 else None
    except: return None
def one(kv):
    k,qs=kv;c=[]
    for q in qs:
        try: c+=yimg(q,12)
        except: pass
    seen=[];[seen.append(x) for x,p,t in c if x not in seen and not bad(x) and not bad(p or 'x://x/')]
    with ThreadPoolExecutor(8) as ex: fs=list(ex.map(dl,seen[:16]))
    return k,[[u,f] for u,f in zip(seen,fs) if f][:N]
with ThreadPoolExecutor(4) as ex: R=dict(ex.map(one,Q.items()))
json.dump(R,open(pre+'_c.json','w'))
keys=list(R);per=6
for s in range(0,len(keys),per):
    W=Image.new('RGB',(N*170,per*190),'white');d=ImageDraw.Draw(W)
    for r,k in enumerate(keys[s:s+per]):
        d.text((4,r*190+2),k,fill='red')
        for j,(u,f) in enumerate(R[k]):
            try:
                im=Image.open(f).convert('RGB');im.thumbnail((160,160));W.paste(im,(j*170+5,r*190+16))
                d.text((j*170+5,r*190+178),str(j)+' '+u.split('/')[2][:22],fill='blue')
            except: pass
    W.save(f'{pre}_{s//per}.jpg',quality=82)
print(len(R),{k:len(v) for k,v in R.items()})
