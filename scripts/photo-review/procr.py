# procr.py items picks outdir — j or j:c (c=crop "x0,y0,x1,y1" fractions) ; non-white -> cutbig
import json,sys,os
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutbig import cutbig
from trim import trim
from PIL import Image
import numpy as np
items=json.load(open(sys.argv[1]));picks=open(sys.argv[2]).read().split();out=sys.argv[3];os.makedirs(out,exist_ok=True)
done=[]
for t in picks:
    p=t.split(':');i,j=int(p[0]),int(p[1]);z,fs=items[i];f=fs[min(j,len(fs)-1)]
    try:
        im=Image.open(f)
        if im.mode in('RGBA','LA','P'): im=im.convert('RGBA');bg=Image.new('RGBA',im.size,'white');bg.alpha_composite(im);im=bg
        im=im.convert('RGB')
        if len(p)>2:
            x0,y0,x1,y1=map(float,p[2].split(','));w,h=im.size;im=im.crop((int(x0*w),int(y0*h),int(x1*w),int(y1*h)))
        im.save(f'{out}/{z}_s.png')
        a=np.asarray(im.convert('L'));b=np.concatenate([a[0],a[-1],a[:,0],a[:,-1]])
        if (b>245).mean()>0.97 and len(p)==2: trim(f'{out}/{z}_s.png',f'{out}/{z}.png',thr=246)
        else: cutbig(f'{out}/{z}_s.png',f'{out}/{z}.png')
        done.append(z);print(i,z,flush=True)
    except Exception as e: print('ERR',i,e)
json.dump(done,open(out+'/done.json','w'))
