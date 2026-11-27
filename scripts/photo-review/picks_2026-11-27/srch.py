# srch.py prefix "q1" "q2" ... -> rd/prefix_N.img + kontakt varaq /tmp/prefix.jpg
import sys,subprocess,hashlib
from yimg3 import yimg
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw,ImageFont
pre=sys.argv[1];c=[];seen=set()
for q in sys.argv[2:]:
  for u,pg,t in yimg(q,16):
    if u not in seen: seen.add(u);c.append((u,pg))
c=c[:30]
def dl(a):
  i,(u,pg)=a;f=f'rd/{pre}_{i}.img';subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',f,u],capture_output=True);return f
with ThreadPoolExecutor(8) as ex: fs=list(ex.map(dl,enumerate(c)))
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
T=240;W=Image.new('RGB',(6*T,5*(T+16)),'#888');d=ImageDraw.Draw(W)
for i,f in enumerate(fs):
  x,y=(i%6)*T,(i//6)*(T+16)
  try: im=Image.open(f).convert('RGB');sz=im.size;im.thumbnail((T-4,T-4));W.paste(Image.new('RGB',(T-4,T-4),'white'),(x+2,y+2));W.paste(im,(x+2,y+2));d.text((x+2,y+T),f'{i} {sz[0]}x{sz[1]} {c[i][1].split("/")[2] if c[i][1].count("/")>1 else c[i][0].split("/")[2]}'[:40],font=F,fill='black')
  except: pass
W.save(f'/tmp/{pre}.jpg',quality=80)
import json;json.dump(c,open(f'rd/{pre}.json','w'))
