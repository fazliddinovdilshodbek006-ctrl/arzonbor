import json,glob,os,subprocess,sys
from PIL import Image,ImageDraw,ImageFont
D=[x for x in json.load(open('/tmp/dup.json')) if x[2]<=5]
base='/home/claude/tools/scripts/photo-review/';new=sys.argv[1]
P={}
for f in glob.glob(base+'**/*.webp',recursive=True): P.setdefault(os.path.basename(f)[:-5],f)
P.update({os.path.basename(f)[:-5]:f for f in glob.glob(base+new+'/*.webp')})
ids=set(a for x in D for a in x[:2])
q=subprocess.run(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-At','-F','\t','-c','select id,name from "Product" where id in (%s)'%','.join("'%s'"%i for i in ids)],capture_output=True,text=True).stdout
N=dict(l.split('\t',1) for l in q.strip().split('\n'))
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
W=Image.new('RGB',(4*330,((len(D)+1)//2)*190),'#ccc');d=ImageDraw.Draw(W)
for i,(a,b,s) in enumerate(D):
  x=(i%2)*660;y=(i//2)*190
  for j,z in enumerate((a,b)):
    W.paste(Image.open(P[z]).convert('RGB').resize((160,160)),(x+j*330,y));d.text((x+j*330+162,y+5),f'{i}{"ab"[j]}',font=F,fill='red');d.text((x+j*330,y+162),N.get(z,"")[:44],font=F,fill='black')
W.save('/tmp/dups.jpg',quality=75);json.dump(D,open('/tmp/dup5.json','w'))
