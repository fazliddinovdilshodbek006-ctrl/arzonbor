import sys,json,hashlib,os,subprocess
sys.path.insert(0,'/home/claude/tools')
from yimg import yimg
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw
Q=json.load(open(sys.argv[1]));out_json=sys.argv[2];sheet=sys.argv[3]
def dl(u):
    f='r2/'+hashlib.md5(u.encode()).hexdigest()[:12]+'.img'
    if not os.path.exists(f): subprocess.run(['curl','-sSL','--max-time','20','-A','Mozilla/5.0','-o',f,u],capture_output=True)
    try: im=Image.open(f);return f,im.size
    except: return None
def one(item):
    z,qs=item;urls=[]
    for q in qs:
        try: urls+=[r[0] for r in yimg(q,10)]
        except: pass
    urls=list(dict.fromkeys(urls))[:16]
    with ThreadPoolExecutor(8) as ex: res=list(ex.map(dl,urls))
    return z,[[u,r[0],r[1]] for u,r in zip(urls,res) if r and min(r[1])>=350]
with ThreadPoolExecutor(4) as ex: out=dict(ex.map(one,Q.items()))
json.dump(out,open(out_json,'w'))
T=140;sh=Image.new('RGB',(T*16,(T+16)*len(out)),'#bbb');d=ImageDraw.Draw(sh)
for r,(z,L) in enumerate(out.items()):
    y=r*(T+16);d.text((2,y+T+2),z+' '+Q[z][0],fill='black')
    for j,(u,f,s) in enumerate(L):
        im=Image.open(f).convert('RGB');im.thumbnail((T-4,T-4));sh.paste(Image.new('RGB',(T-2,T-2),'white'),(j*T+1,y+1));sh.paste(im,(j*T+2,y+2));d.text((j*T+3,y+3),f'{j} {s[0]}x{s[1]}',fill='red')
sh.save(sheet)
