from PIL import Image,ImageChops
def trim(src,dst,fill=0.83,crop=None,thr=242):
    im=Image.open(src).convert('RGB')
    if crop: W,H=im.size;im=im.crop((int(crop[0]*W),int(crop[1]*H),int(crop[2]*W),int(crop[3]*H)))
    g=im.convert('L').point(lambda v:255 if v<thr else 0);bb=g.getbbox();im=im.crop(bb)
    w,h=im.size;s=400*fill/max(w,h);im=im.resize((max(1,round(w*s)),max(1,round(h*s))),Image.LANCZOS)
    c=Image.new('RGB',(400,400),'white');c.paste(im,((400-im.width)//2,(400-im.height)//2));c.save(dst)
