# Berilgan hududda yozuv rangiga yaqin piksellarning chegarasini topadi.
import numpy as np
from PIL import Image
def textbox(src,region,color,tol=60,minpix=3):
    im=np.asarray(Image.open(src).convert('RGB')).astype(int) if isinstance(src,str) else np.asarray(src.convert('RGB')).astype(int)
    x0,y0,x1,y1=region; p=im[y0:y1,x0:x1]
    m=(np.abs(p-np.array(color)).sum(2)<tol)
    cols=np.where(m.sum(0)>=minpix)[0]; rows=np.where(m.sum(1)>=minpix)[0]
    return (x0+cols.min(),y0+rows.min(),x0+cols.max()+1,y0+rows.max()+1), m
