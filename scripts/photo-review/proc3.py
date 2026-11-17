import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
r=json.load(open('q3_res.json'));items=list(r.items())
P=json.loads(sys.argv[1]);done={}
for i,j,t,cr in P:
    tz=items[t if t is not None else i][0]
    im=Image.open(items[i][1][j][1]).convert('RGB')
    if cr: W,H=im.size;im=im.crop((int(cr[0]*W),int(cr[1]*H),int(cr[2]*W),int(cr[3]*H)))
    im.thumbnail((1400,1400));im.save('tmp3.png')
    cut('tmp3.png',f'out3/{tz}.png');Image.open(f'out3/{tz}.png').save(f'out3/{tz}.webp',quality=88);done[tz]=1;print(tz,flush=True)
json.dump(list(done),open(sys.argv[2],'w'))
