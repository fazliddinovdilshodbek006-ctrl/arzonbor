# cutbig(src,dst): rembg bilan fonni olib, faqat eng katta ob'ektni (va unga yaqin kattaliklarni emas) qoldiradi — banner/reklama rasmlaridan mahsulotni ajratish uchun.
import sys,cv2,numpy as np
from PIL import Image, ImageFilter
from rembg import remove
from cutout import S
def cutbig(src,dst,fill=0.83,keep=0.0):
    im=Image.open(src).convert('RGB');im.thumbnail((1400,1400))
    big=im.resize((im.width*2,im.height*2),Image.LANCZOS) if max(im.size)<800 else im
    a=np.asarray(remove(big,session=S,post_process_mask=True).getchannel('A'))
    m=(a>128).astype(np.uint8);n,lab,st,_=cv2.connectedComponentsWithStats(m,8)
    if n<=1: raise ValueError('bo\'sh')
    areas=st[1:,cv2.CC_STAT_AREA];top=1+int(np.argmax(areas))
    keepids=[top]+[i+1 for i,v in enumerate(areas) if keep and i+1!=top and v>=keep*areas.max()]
    mask=np.isin(lab,keepids)
    a2=np.where(mask,a,0).astype(np.uint8)
    A=Image.fromarray(a2).filter(ImageFilter.GaussianBlur(1.0))
    bb=Image.fromarray((a2>30).astype(np.uint8)*255).getbbox()
    rgb=big.crop(bb);A=A.crop(bb);w,h=rgb.size;s=400*fill/max(w,h)
    rgb=rgb.resize((max(1,round(w*s)),max(1,round(h*s))),Image.LANCZOS);A=A.resize(rgb.size,Image.LANCZOS)
    c=Image.new('RGB',(400,400),'white');c.paste(rgb,((400-rgb.width)//2,(400-rgb.height)//2),A);c.save(dst)
