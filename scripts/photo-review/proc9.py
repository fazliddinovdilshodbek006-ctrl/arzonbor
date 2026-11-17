import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
q6=json.load(open('q6_res.json'));o6=list(q6);q7=json.load(open('q7_res.json'));o7=list(q7)
J=[('zl_13693',6,0,6,None),('zl_16176',6,0,6,None),('zl_17488',6,2,2,None),('zl_22943',6,2,2,None),('zl_14326',6,4,7,None),('zl_16314',6,6,5,None),
('zl_14941',6,7,0,None),('zl_21982',6,8,3,None),('zl_22556',6,9,7,(0,0,1,0.62)),('zl_22558',6,10,1,None),('zl_22635',6,11,2,None),('zl_19541',6,12,2,None),
('zl_20427',6,13,7,None),('zl_14921',6,15,4,None),('zl_15161',6,15,4,None),('zl_14960',6,17,0,None),('zl_14527',6,19,0,None),('zl_21367',6,23,0,None),
('zl_21313',6,24,1,None),('zl_14329',6,5,4,None),('zl_22938',6,44,5,None),('zl_16634',6,46,0,None),('zl_13001',6,48,1,None),('zl_21488',6,47,0,(0.02,0.02,0.5,0.34)),
('zl_14489',7,2,2,None),('zl_20779',7,3,2,None),('zl_21228',7,4,0,None),('zl_21338',7,5,1,None),('zl_21423',7,7,2,None),('zl_21509',7,8,7,None),
('zl_21510',7,9,0,None),('zl_22319',7,10,0,None),('zl_22320',7,11,0,None)]
for z,q,i,j,cr in J:
    r,o=(q6,o6) if q==6 else (q7,o7)
    f=r[o[i]][j][1];im=Image.open(f).convert('RGB')
    if cr: W,H=im.size;im=im.crop((int(cr[0]*W),int(cr[1]*H),int(cr[2]*W),int(cr[3]*H)))
    im.thumbnail((1600,1600));im.save('tmp12.png');im.save(f'out9/{z}_src.png')
    cut('tmp12.png',f'out9/{z}.png');print(z,flush=True)
