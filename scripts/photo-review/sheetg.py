# sheetg.py a b prefix : q15 natijalaridan relaxed varaq (3 nomzod, hits>=1)
import json,textwrap,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',11)
r=json.load(open('q15_res.json'));Q=json.load(open('q15.json'))
a,b,pre=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]
items=[]
for z in list(Q)[a:b]:
  L=sorted([c for c in (r.get(z) or []) if c[4]>=1],key=lambda c:(-c[4],-c[3]))[:3]
  if L: items.append((z,L))
T=150;cols=6;per=48;W3=3*120
for s in range(0,len(items),per):
  ch=items[s:s+per];rows=(len(ch)+cols-1)//cols
  sh=Image.new('RGB',(cols*W3,rows*(T+28)),'#999');d=ImageDraw.Draw(sh)
  for n,(z,L) in enumerate(ch):
    x=(n%cols)*W3;y=(n//cols)*(T+28);sh.paste(Image.new('RGB',(W3-2,T-2),'white'),(x+1,y+1))
    for j,c in enumerate(L):
      try: im=Image.open(c[1]).convert('RGB');im.thumbnail((116,T-6));sh.paste(im,(x+2+j*120,y+2))
      except: pass
    for k,l in enumerate(textwrap.wrap(f"{s+n} {Q[z][0]}",52)[:2]): d.text((x+2,y+T+k*12),l,font=F,fill='black')
  sh.save(f'{pre}_{s//per:02d}.jpg',quality=72)
json.dump([[z,[c[1] for c in L]] for z,L in items],open(pre+'_items.json','w'));print(len(items))
