import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
r=json.load(open('q5_res.json'));o=json.load(open('q5_order.json'));done=[]
for tok in open('q5pick2.txt').read().split():
    i,c=tok.split(':');i=int(i)
    if '.' in c: si,j=map(int,c.split('.'))
    else: si,j=i,int(c)
    z=o[i]
    try:
        im=Image.open(r[o[si]][j][1]).convert('RGB');im.thumbnail((1400,1400));im.save('tmp10.png');cut('tmp10.png',f'out8/{z}.png');done.append(z)
    except Exception as e: print('ERR',i,e)
    print(i,flush=True)
json.dump(done,open('q5_done2.json','w'))
