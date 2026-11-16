import json,sys,os,textwrap
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',12)
r=json.load(open(sys.argv[1]));P=json.load(open('/home/claude/work/products.json'));out=sys.argv[2];per=int(sys.argv[3]) if len(sys.argv)>3 else 20
items=list(r.items());T=170;LW=190
for s in range(0,len(items),per):
    ch=items[s:s+per];rows=(len(ch)+1)//2
    sh=Image.new('RGB',(2*(LW+3*T),rows*T),'#999');d=ImageDraw.Draw(sh)
    for n,(z,v) in enumerate(ch):
        x=(n%2)*(LW+3*T);y=(n//2)*T
        d.rectangle([x,y,x+LW-2,y+T-2],fill='#ffe')
        lab=f"{s+n} {v['name']} [{int(P[z].get('price',0))//1000}k]"
        for k,l in enumerate(textwrap.wrap(lab,24)[:9]): d.text((x+3,y+3+k*15),l,font=F,fill='black')
        for j,c in enumerate(v['cands'][:3]):
            try: im=Image.open(c['file']).convert('RGB');im.thumbnail((T-6,T-16))
            except: continue
            bx=x+LW+j*T;sh.paste(Image.new('RGB',(T-4,T-4),'white'),(bx+1,y+1));sh.paste(im,(bx+2+(T-6-im.width)//2,y+2))
            d.text((bx+3,y+T-15),f"{j} {c['meta'][0]}x{c['meta'][1]}",font=F,fill='red')
    sh.save(f'{out}/s{s//per:02d}.jpg',quality=80)
print('ok')
