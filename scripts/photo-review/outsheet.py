import json,sys,textwrap
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',12)
d0=json.load(open(sys.argv[1]));ks=list(d0)[int(sys.argv[3]):int(sys.argv[4])];T=220;cols=6;rows=(len(ks)+cols-1)//cols
sh=Image.new('RGB',(cols*T,rows*(T+30)),'#888');d=ImageDraw.Draw(sh)
for n,z in enumerate(ks):
    im=Image.open(f'out/{z}.png').convert('RGB').resize((T-4,T-4));x=(n%cols)*T;y=(n//cols)*(T+30);sh.paste(im,(x+2,y+2))
    for k,l in enumerate(textwrap.wrap(d0[z],34)[:2]): d.text((x+2,y+T+k*13),l,font=F,fill='black')
sh.save(sys.argv[2],quality=85)
