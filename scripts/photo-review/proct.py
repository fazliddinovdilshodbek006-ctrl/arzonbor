import json,sys,os
sys.path.insert(0,'/home/claude/tools/scripts/photo-review');sys.path.insert(0,'.')
from cutout import cut
from trim import trim
from PIL import Image
import numpy as np
items=json.load(open(sys.argv[1]));picks=open(sys.argv[2]).read().split();out=sys.argv[3];os.makedirs(out,exist_ok=True)
done=[]
for t in picks:
    i,j=map(int,t.split(":"));z,fs=items[i];f=fs[min(j,len(fs)-1)]
    try:
        im=Image.open(f).convert('RGB');a=np.asarray(im.convert('L'));b=np.concatenate([a[0],a[-1],a[:,0],a[:,-1]])
        if (b>245).mean()>0.97: trim(f,f'{out}/{z}.png',thr=246)
        else:
            im.thumbnail((1400,1400));im.save(out+'/tmp.png');cut(out+'/tmp.png',f'{out}/{z}.png')
        done.append(z);print(i,z,flush=True)
    except Exception as e: print('ERR',i,e)
json.dump(done,open(out+'/done.json','w'))
