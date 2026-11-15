# Yorliqdagi hajm yozuvini almashtirish va mahsulotni kerakli kattalikda joylash.
#
#   relabel(src, dst, box, text, ...)  — box ichidagi eski yozuvni o'chirib (inpaint), yangisini yozadi.
#     box=(x0,y0,x1,y1) manba rasm koordinatalarida; mode='light' (och yozuv) | 'dark' | 'all' (butun box)
#     cap = katta harf balandligi (px), align='center'|'left'|'right', color=None -> eski yozuv rangi
#     fill = mahsulot kanvasda egallaydigan ulush (0.83 standart; kichik hajm uchun kamroq)
#   fit(im, dst, fill) — oq fonga 400x400, o'rtaga joylash.
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
FONTS={'bold':'/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf',
       'black':'/usr/share/fonts/opentype/inter/InterDisplay-Black.otf',
       'xbold':'/usr/share/fonts/opentype/inter/InterDisplay-ExtraBold.otf'}

def _font(name,size):
    return ImageFont.truetype(FONTS.get(name,name),max(4,int(size)))

def relabel(src,dst,box,text,color=None,mode='light',font='black',cap=None,align='center',
            fill=0.83,thr=40,grow=2,K=None,dx=0,dy=0,tracking=0,xscale=None):
    """xscale: matnni gorizontal siqish (masalan 0.7) yoki 'fit' — box kengligiga sig'dirish."""
    if xscale is not None:
        return _relabel_scaled(src,dst,box,text,color,mode,font,cap,align,fill,thr,grow,K,dx,dy,tracking,xscale)
    im=Image.open(src).convert('RGB') if isinstance(src,str) else src.convert('RGB')
    W,H=im.size; K=K or (4 if max(W,H)<=600 else 1)
    big=im.resize((W*K,H*K),Image.LANCZOS) if K>1 else im.copy()
    a=np.asarray(big).copy(); x0,y0,x1,y1=[int(v*K) for v in box]
    patch=a[y0:y1,x0:x1]; g=cv2.cvtColor(patch,cv2.COLOR_RGB2GRAY).astype(int)
    ring=np.concatenate([g[0],g[-1],g[:,0],g[:,-1]]); bg=np.median(ring)
    if mode=='all': m=np.ones_like(g,bool)
    elif mode=='light': m=g>bg+thr
    else: m=g<bg-thr
    if color is None:
        px=patch[m] if mode!='all' else patch.reshape(-1,3)
        color=tuple(int(v) for v in np.median(px,0))
    mask=np.zeros(a.shape[:2],np.uint8); mask[y0:y1,x0:x1]=m.astype(np.uint8)*255
    if mode!='all': mask=cv2.dilate(mask,np.ones((3,3),np.uint8),iterations=grow*K)
    out=Image.fromarray(cv2.inpaint(a,mask,max(3,3*K),cv2.INPAINT_TELEA))
    d=ImageDraw.Draw(out)
    capk=(cap or (box[3]-box[1])*0.9)*K
    f=_font(font,capk/0.727)
    # harflarni alohida chizish (tracking uchun)
    widths=[d.textbbox((0,0),ch,font=f)[2]-d.textbbox((0,0),ch,font=f)[0] for ch in text]
    adv=[d.textlength(ch,font=f) for ch in text]
    total=sum(adv)+tracking*K*(len(text)-1)
    bb=d.textbbox((0,0),'H',font=f)
    cy=(y0+y1)/2+dy*K; top=cy-capk/2-bb[1]
    if align=='left': x=x0+dx*K
    elif align=='right': x=x1-total+dx*K
    else: x=(x0+x1)/2-total/2+dx*K
    for ch,ad in zip(text,adv):
        d.text((x,top),ch,font=f,fill=color); x+=ad+tracking*K
    out=out.resize((W,H),Image.LANCZOS) if K>1 else out
    if fill: return fit(out,dst,fill)
    if dst: out.save(dst)
    return out

def fit(im,dst=None,fill=0.83,thr=238,size=400,crop=None):
    im=Image.open(im).convert('RGB') if isinstance(im,str) else im.convert('RGB')
    if crop: im=im.crop(crop)
    a=np.asarray(im.convert('L')); ys,xs=np.where(a<thr)
    im=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1)); w,h=im.size; k=size*fill/max(w,h)
    im=im.resize((max(1,round(w*k)),max(1,round(h*k))),Image.LANCZOS)
    c=Image.new('RGB',(size,size),'white'); c.paste(im,((size-im.width)//2,(size-im.height)//2))
    if dst: c.save(dst)
    return c

def _relabel_scaled(src,dst,box,text,color,mode,font,cap,align,fill,thr,grow,K,dx,dy,tracking,xscale):
    im=Image.open(src).convert('RGB') if isinstance(src,str) else src.convert('RGB')
    W,H=im.size; K=K or (4 if max(W,H)<=600 else 1)
    big=im.resize((W*K,H*K),Image.LANCZOS) if K>1 else im.copy()
    a=np.asarray(big).copy(); x0,y0,x1,y1=[int(v*K) for v in box]
    patch=a[y0:y1,x0:x1]; g=cv2.cvtColor(patch,cv2.COLOR_RGB2GRAY).astype(int)
    ring=np.concatenate([g[0],g[-1],g[:,0],g[:,-1]]); bg=np.median(ring)
    m=np.ones_like(g,bool) if mode=='all' else ((g>bg+thr) if mode=='light' else (g<bg-thr))
    if color is None:
        px=patch[m] if mode!='all' else patch.reshape(-1,3); color=tuple(int(v) for v in np.median(px,0))
    mask=np.zeros(a.shape[:2],np.uint8); mask[y0:y1,x0:x1]=m.astype(np.uint8)*255
    if mode!='all': mask=cv2.dilate(mask,np.ones((3,3),np.uint8),iterations=grow*K)
    out=Image.fromarray(cv2.inpaint(a,mask,max(3,3*K),cv2.INPAINT_TELEA)).convert('RGBA')
    capk=(cap or (box[3]-box[1])*0.9)*K; f=_font(font,capk/0.727)
    tmp=Image.new('RGBA',(int(capk*len(text)*1.5)+50,int(capk*2.2)),(0,0,0,0)); d=ImageDraw.Draw(tmp)
    x=10; bbH=d.textbbox((0,0),'H',font=f); top=int(capk*0.4)-bbH[1]
    for ch in text:
        d.text((x,top),ch,font=f,fill=tuple(color)+(255,)); x+=d.textlength(ch,font=f)+tracking*K
    bb=tmp.getbbox(); tmp=tmp.crop((bb[0],0,bb[2],tmp.height))
    sx=((x1-x0)/tmp.width) if xscale=='fit' else xscale
    tmp=tmp.resize((max(1,int(tmp.width*sx)),tmp.height),Image.LANCZOS)
    cy=(y0+y1)/2+dy*K; ty=int(cy-capk/2-int(capk*0.4))
    if align=='left': tx=x0
    elif align=='right': tx=x1-tmp.width
    else: tx=int((x0+x1)/2-tmp.width/2)
    out.alpha_composite(tmp,(int(tx+dx*K),ty))
    out=out.convert('RGB'); out=out.resize((W,H),Image.LANCZOS) if K>1 else out
    if fill: return fit(out,dst,fill)
    if dst: out.save(dst)
    return out
