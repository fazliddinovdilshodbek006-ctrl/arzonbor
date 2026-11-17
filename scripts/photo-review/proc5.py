import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
r=json.load(open('st_res.json'));o=json.load(open('st_order.json'))
done=json.load(open('st_done.json')) if len(sys.argv)<2 and False else []
for tok in open('st_pick.txt').read().split():
    i,c=tok.split(':');i=int(i)
    if '.' in c: si,j=c.split('.');si=int(si);j=int(j)
    else: si,j=i,int(c)
    z=o[i];f=r[o[si]][j][1]
    try:
        im=Image.open(f).convert('RGB');im.thumbnail((1400,1400));im.save('tmp8.png');cut('tmp8.png',f'out6/{z}.png');done.append(z)
    except Exception as e: print('ERR',z,e)
    print(i,z,flush=True)
json.dump(done,open('st_done.json','w'))
