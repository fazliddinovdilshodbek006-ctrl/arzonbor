import json,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
out=sys.argv[1];Q=json.load(open(sys.argv[2]));d=json.load(open(out+'/done.json'))
for p in range(0,len(d),30):
  ch=d[p:p+30];W=Image.new('RGB',(6*230,5*255),'#ddd');dr=ImageDraw.Draw(W)
  for n,z in enumerate(ch):
    x,y=(n%6)*230,(n//6)*255;W.paste(Image.open(f'{out}/{z}.png').convert('RGB').resize((220,220)),(x+5,y+5));dr.text((x+5,y+228),f'{p+n} {Q[z][0][:34]}',fill='black',font=F)
  W.save(f'/tmp/{out}_{p//30}.jpg',quality=78)
print(len(d))
