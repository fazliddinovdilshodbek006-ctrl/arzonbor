import json,sys,textwrap
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',13)
r=json.load(open('q3_res.json'));P=json.load(open('products.json'));items=list(r.items())
Z=[tuple(map(int,x.split(':'))) for x in sys.argv[2].split(',')];out=sys.argv[1]
T=300;cols=5;rows=(len(Z)+cols-1)//cols
sh=Image.new('RGB',(cols*T,rows*(T+36)),'#999');d=ImageDraw.Draw(sh)
for n,(i,j) in enumerate(Z):
    z,L=items[i];im=Image.open(L[j][1]).convert('RGB');im.thumbnail((T-6,T-6))
    x=(n%cols)*T;y=(n//cols)*(T+36)
    sh.paste(Image.new('RGB',(T-2,T-2),'white'),(x+1,y+1));sh.paste(im,(x+3+(T-6-im.width)//2,y+3))
    for k,l in enumerate(textwrap.wrap(f"{i}:{j} {P[z]['name']}",38)[:2]): d.text((x+3,y+T+k*16),l,font=F,fill='black')
sh.save(out,quality=85)
