# zs1.py start count prefix : faqat eng yaxshi nomzod, 40 mahsulot/varaq (5x8), items -> prefix_items.json
import json,sys,textwrap
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',13)
S=json.load(open('zn_sc.json'));Q=json.load(open('q15.json'));a,n,pre=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]
items=json.load(open('rank_order.json'))[a:a+n];out=[]
for z in items:
  L=sorted(S[z],key=lambda x:-(x[1]+0.08*x[2]))[:3];out.append([z,[c[0] for c in L]])
json.dump(out,open(pre+'_items.json','w'))
T=300
for s in range(0,len(out),40):
  ch=out[s:s+40];W=Image.new('RGB',(5*(T+6),8*(T+40)),'#777');d=ImageDraw.Draw(W)
  for r,(z,fs) in enumerate(ch):
    x=(r%5)*(T+6);y=(r//5)*(T+40)
    try: im=Image.open(fs[0]).convert('RGB');im.thumbnail((T,T));W.paste(Image.new('RGB',(T,T),'white'),(x,y));W.paste(im,(x,y))
    except: pass
    for k,l in enumerate(textwrap.wrap(f'{s+r} {Q[z][0]}',38)[:2]): d.text((x+2,y+T+2+k*15),l,font=F,fill='black')
  W.save(f'{pre}_{s//40:02d}.jpg',quality=80)
print(len(out))
