import json,sys
sys.path.insert(0,'/home/claude/arzonbor/scripts/photo-review')
from cutout import cut
from PIL import Image
C=json.load(open('fix/cands.json'))
P={ # zid: (source zid, cand idx, crop-fraction)
'zl_10652':('zl_10652',1,None),'zl_10653':('zl_10653',4,None),'zl_10830':('zl_10830',0,None),
'zl_11135':('zl_11135',3,None),'zl_11205':('zl_11205',5,None),'zl_11357':('zl_21937',1,None),
'zl_11740':('zl_11740',6,(0,0,.5,1)),'zl_11805':('zl_11805',4,None),'zl_12057':('zl_12057',0,None),
'zl_12213':('zl_12213',4,None),'zl_15582':('zl_15582',1,None),'zl_18226':('zl_18226',0,None),
'zl_20528':('zl_20528',0,None),'zl_20568':('zl_11205',0,None),'zl_20908':('zl_20908',1,None),
'zl_20946':('zl_20946',2,None),'zl_20964':('zl_20964',0,None),'zl_20968':('zl_20968',0,None),
'zl_21209':('zl_21209',1,None),'zl_21428':('zl_21428',2,None),'zl_21863':('zl_21863',0,None),
'zl_21865':('zl_21865',6,None),'zl_21915':('zl_21915',2,None),'zl_21933':('zl_21933',4,None),
'zl_21937':('zl_21937',1,None),'zl_22031':('zl_22031',0,None),'zl_22039':('zl_22039',5,None),
'zl_22084':('zl_22084',4,None),'zl_22545':('zl_22545',0,None),'zl_22596':('zl_22596',1,None),
'zl_22616':('zl_22616',3,None)}
import os;os.makedirs('fix/out',exist_ok=True)
for z,(s,i,cr) in P.items():
    f=C[s][i]['file'];im=Image.open(f).convert('RGB')
    if cr: W,H=im.size;im=im.crop((int(cr[0]*W),int(cr[1]*H),int(cr[2]*W),int(cr[3]*H)))
    im.thumbnail((1400,1400));im.save('fix/tmp.png')
    cut('fix/tmp.png',f'fix/out/{z}.png');print(z,flush=True)
