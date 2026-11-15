import sys
from rembg import new_session, remove
from PIL import Image, ImageFilter, ImageChops
import numpy as np
S=new_session('isnet-general-use')
def cut(src,dst,fill=0.83,crop=None):
    im=Image.open(src).convert('RGB')
    if crop: im=im.crop(crop)
    big=im.resize((im.width*2,im.height*2),Image.LANCZOS)
    rgba=remove(big,session=S,post_process_mask=True)
    a=rgba.getchannel('A')
    a=a.point(lambda v:255 if v>140 else (0 if v<60 else int((v-60)*255/80)))
    a=a.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    bb=a.point(lambda v:255 if v>30 else 0).getbbox()
    rgb=big.crop(bb); a=a.crop(bb)
    w,h=rgb.size; s=400*fill/max(w,h)
    rgb=rgb.resize((max(1,round(w*s)),max(1,round(h*s))),Image.LANCZOS); a=a.resize(rgb.size,Image.LANCZOS)
    c=Image.new('RGB',(400,400),'white'); c.paste(rgb,((400-rgb.width)//2,(400-rgb.height)//2),a)
    c.save(dst)
if __name__=='__main__':
    for arg in sys.argv[1:]:
        i=int(arg); cut(f'c/{i:02d}.png',f'cut/{i:02d}.png'); print('done',i)
