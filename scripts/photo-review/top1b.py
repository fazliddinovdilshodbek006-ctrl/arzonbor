import json,textwrap,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',11)
r=json.load(open('q13b_res.json'));Z=json.load(open('zn.json'))
a,b=int(sys.argv[1]),int(sys.argv[2]);out=sys.argv[3]
items=[]
for z in list(json.load(open('q13b.json')))[a:b]:
    L=r.get(z) or []
    L=[c for c in L if c[4]>=1 and c[3]>=0.8 and 0.05<c[5]<0.8]
    if L: items.append((z,L[:2]))
T=190;cols=8;per=48
for s in range(0,len(items),per):
    ch=items[s:s+per];rows=(len(ch)+cols-1)//cols
    sh=Image.new('RGB',(cols*T,rows*(T+40)),'#999');d=ImageDraw.Draw(sh)
    for n,(z,L) in enumerate(ch):
        x=(n%cols)*T;y=(n//cols)*(T+40)
        sh.paste(Image.new('RGB',(T-2,T-2),'white'),(x+1,y+1))
        for j,c in enumerate(L):
            try: im=Image.open(c[1]).convert('RGB');im.thumbnail(((T-6)//2,T-6));sh.paste(im,(x+2+j*(T//2),y+2))
            except: pass
        p=Z[z];lab=f"{s+n} {p['name']} [{int(p.get('price',0))//1000}k]"
        for k,l in enumerate(textwrap.wrap(lab,30)[:3]): d.text((x+2,y+T+k*12),l,font=F,fill='black')
    sh.save(f'{out}_{s//per:02d}.jpg',quality=75)
json.dump([[z,[c[1] for c in L]] for z,L in items],open(out+'_items.json','w'))
print(len(items))
