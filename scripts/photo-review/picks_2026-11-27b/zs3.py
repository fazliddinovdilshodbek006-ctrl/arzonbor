# zs3.py sc.json start count prefix -> rank qilingan zm-uslub varaqlar (20 mahsulot/varaq, 3 nomzod 260px) + prefix_items.json
import json,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',13)
S=json.load(open(sys.argv[1]));Q=json.load(open('q15.json'));a,n,pre=int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
items=json.load(open('rank_order.json'))[a:a+n]
out=[]
for z in items:
  L=sorted(S[z],key=lambda x:-(x[1]+0.08*x[2]))[:3];out.append([z,[c[0] for c in L]])
json.dump(out,open(pre+'_items.json','w'))
T=260;cw=3*(T+4)+12
for s in range(0,len(out),20):
  ch=out[s:s+20];rows=(len(ch)+1)//2
  W=Image.new('RGB',(2*cw,rows*(T+36)),'#777');d=ImageDraw.Draw(W)
  for r,(z,fs) in enumerate(ch):
    x0=(r%2)*cw;y=(r//2)*(T+36)
    for j,f in enumerate(fs):
      try: im=Image.open(f).convert('RGB');im.thumbnail((T,T));W.paste(Image.new('RGB',(T,T),'white'),(x0+4+j*(T+4),y));W.paste(im,(x0+4+j*(T+4),y))
      except: pass
    d.text((x0+4,y+T+3),f'{s+r} {Q[z][0]}'[:95],font=F,fill='black')
  W.save(f'{pre}_{s//20:03d}.jpg',quality=80)
print(len(out))
