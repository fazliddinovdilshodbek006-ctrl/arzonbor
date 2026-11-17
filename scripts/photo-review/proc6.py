import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from cutout import cut
from PIL import Image
g=json.load(open('gk_res.json'));o=list(g);g2=json.load(open('gk2_res.json'));o2=list(g2)
# target_idx: (src_idx, cand) in gk ; or ('b', z2idx, cand)
P={0:(0,0),3:(3,2),13:(13,0),16:(16,0),19:(19,0),27:(27,0),28:(40,4),29:(40,4),38:(38,7),41:(41,0),49:(49,0),54:(54,1),59:(59,5),61:(41,0),63:(61,3),64:(64,3),67:(67,0),69:(69,0),70:(71,5),72:(72,5),78:(69,0),83:(83,0),84:(84,1),85:(85,4),
97:(101,0),99:(101,0),100:(101,0),101:(101,0),102:(102,4),106:(106,1),107:(107,6),109:(109,5),112:(112,6),113:(113,4),116:(116,4),117:(117,1),118:(118,1),120:(120,0)}
B={5:(0,2),2:(1,2),10:(2,3),11:(3,1)}
done=[]
for t,(s,j) in P.items():
    f=g[o[s]][j][1];z=o[t]
    im=Image.open(f).convert('RGB');im.thumbnail((1400,1400));im.save('tmp9.png');cut('tmp9.png',f'out7/{z}.png');done.append(z);print(t,z,flush=True)
for t,(s,j) in B.items():
    f=g2[o2[s]][j][1];z=o[t]
    im=Image.open(f).convert('RGB');im.thumbnail((1400,1400));im.save('tmp9.png');cut('tmp9.png',f'out7/{z}.png');done.append(z);print(t,z,flush=True)
json.dump(done,open('gk_done.json','w'))
