import json,sys,numpy as np
sys.path.insert(0,'/home/claude/tools')
from relabel import fit
from cutout import cut
from PIL import Image,ImageFilter
def best(src,dst,fill=.83):
    im=Image.open(src);im.draft('RGB',(1800,1800));im.thumbnail((1800,1800));im=im.convert('RGB')
    a=np.asarray(im.convert('L').resize((200,200))).astype(int)
    border=np.concatenate([a[0],a[-1],a[:,0],a[:,-1],a[2],a[-3],a[:,2],a[:,-3]])
    if (border>238).mean()>0.93:
        fit(im,dst,fill=fill,thr=242)
    else:
        if max(im.size)<1200:
            s=1300/max(im.size);im=im.resize((int(im.width*s),int(im.height*s)),Image.LANCZOS)
        im.save('r2/t.png');cut('r2/t.png',dst,fill=fill)
    o=Image.open(dst).convert('RGB').filter(ImageFilter.UnsharpMask(1.0,50,2));o.save(dst)
if __name__=='__main__':
    best(sys.argv[1],sys.argv[2],float(sys.argv[3]) if len(sys.argv)>3 else .83)
