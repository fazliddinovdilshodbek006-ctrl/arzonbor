import json,textwrap
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',12)
r=json.load(open('q3_res.json'));P=json.load(open('products.json'));items=list(r.items());per=12;T=150;LW=170;K=8
json.dump([z for z,_ in items],open('q3_order.json','w'))
for s in range(0,len(items),per):
    ch=items[s:s+per];sh=Image.new('RGB',(LW+K*T,len(ch)*T),'#999');d=ImageDraw.Draw(sh)
    for n,(z,L) in enumerate(ch):
        y=n*T;d.rectangle([0,y,LW-2,y+T-2],fill='#ffe')
        for k,l in enumerate(textwrap.wrap(f"{s+n} {P[z]['name']} [{int(P[z].get('price',0))//1000}k]",22)[:9]): d.text((3,y+3+k*15),l,font=F,fill='black')
        for j,c in enumerate(L[:K]):
            try: im=Image.open(c[1]).convert('RGB');im.thumbnail((T-6,T-16))
            except: continue
            bx=LW+j*T;sh.paste(Image.new('RGB',(T-4,T-4),'white'),(bx+1,y+1));sh.paste(im,(bx+2+(T-6-im.width)//2,y+2))
            d.text((bx+3,y+T-15),f"{j} {c[2][0]}x{c[2][1]}",font=F,fill='red')
    sh.save(f'sh3/s{s//per:02d}.jpg',quality=78)
print(len(items))
