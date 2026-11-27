import json,sys,glob,subprocess
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
B='/home/claude/tools/scripts/photo-review/';P=json.loads(sys.argv[1]);out=sys.argv[2]
ids=sorted({x for p in P for x in p[:2]})
nm=dict(r.split('\t') for r in subprocess.run(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-At','-F','\t','-c','select id,name from "Product" where id in (%s)'%','.join("'%s'"%z for z in ids)],capture_output=True,text=True).stdout.strip().split('\n'))
W=Image.new('RGB',(2*250*2,(len(P)+1)//2*270),'#ddd');d=ImageDraw.Draw(W)
for i,(a,b,s) in enumerate(P):
  x0=(i%2)*500;y=(i//2)*270
  for k,z in enumerate((a,b)):
    f=glob.glob(B+'**/'+z+'.webp',recursive=True)[0];W.paste(Image.open(f).convert('RGB').resize((240,240)),(x0+k*250,y))
    d.text((x0+k*250,y+242),f'{z} {nm.get(z,"?")[:32]}',fill='black',font=F)
W.save(out,quality=75)
