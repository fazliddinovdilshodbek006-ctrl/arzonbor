import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
r=json.load(open(sys.argv[1]));items=list(r.items())
P=json.loads(sys.argv[2])  # list of [idx,cand,targetidx or null,crop or null]
done={}
for i,j,t,cr in P:
    z,v=items[i];tz=items[t][0] if t is not None else z
    f=v['cands'][j]['file'];im=Image.open(f).convert('RGB')
    if cr: W,H=im.size;im=im.crop((int(cr[0]*W),int(cr[1]*H),int(cr[2]*W),int(cr[3]*H)))
    im.thumbnail((1400,1400));im.save('tmp.png')
    cut('tmp.png',f'out/{tz}.png');Image.open(f'out/{tz}.png').save(f'out/{tz}.webp',quality=88);done[tz]=items[t if t is not None else i][1]['name']
    print(tz,flush=True)
json.dump(done,open(sys.argv[3],'w'),ensure_ascii=False)
