# zm.py items.json out.jpg i,i,i  -> 2 mahsulot qatorda, har nomzod 260px
import json,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',13)
it=json.load(open(sys.argv[1]));Q=json.load(open('q15.json')) ;idx=[int(x) for x in sys.argv[3].split(',')]
T=260;cw=3*(T+4)+12;rows=(len(idx)+1)//2
W=Image.new('RGB',(2*cw,rows*(T+36)),'#777');d=ImageDraw.Draw(W)
for r,i in enumerate(idx):
  z,fs=it[i];x0=(r%2)*cw;y=(r//2)*(T+36)
  for j,f in enumerate(fs):
    try: im=Image.open(f).convert('RGB');im.thumbnail((T,T));W.paste(Image.new('RGB',(T,T),'white'),(x0+4+j*(T+4),y));W.paste(im,(x0+4+j*(T+4),y))
    except: pass
  nm=Q[z][0] if z in Q else z
  d.text((x0+4,y+T+3),f'{i} {nm}'[:95],font=F,fill='black')
W.save(sys.argv[2],quality=80)
