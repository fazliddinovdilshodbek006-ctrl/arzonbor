import json,sys
from PIL import Image
Z=json.load(open('zn.json'));out=sys.argv[1];drop=set(sys.argv[2].split(',')) if len(sys.argv)>2 and sys.argv[2] else set()
names=json.load(open(out+'/n.json'))
byn={v:k for k,v in names.items()}
C={}
for z in json.load(open(out+'/done.json')):
    if z in drop or Z[z]['name'] in drop: continue
    Image.open(f'{out}/{z}.png').convert('RGB').save(f'{out}/{z}.webp',quality=88)
    C[z]=[Z[z]['name'],Z[z]['cat'],'']
json.dump(C,open(out+'/cards.json','w'),ensure_ascii=False);print(len(C))
