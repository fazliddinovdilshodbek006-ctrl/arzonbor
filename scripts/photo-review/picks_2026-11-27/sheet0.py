# sheet0.py a b prefix : hits==0 bo'lgan (hech qachon ko'rilmagan) mahsulotlar, top3 nomzod, yuklab olib
import json,sys,os,subprocess,glob
from concurrent.futures import ThreadPoolExecutor
Q=json.load(open('q15.json'));R=json.load(open('q15_res.json'))
ids=set(os.path.basename(f).split('.')[0] for f in glob.glob('/home/claude/tools/scripts/photo-review/**/*.webp',recursive=True))
a,b,pre=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]
items=[]
for z in list(Q)[a:b]:
  L=R.get(z) or []
  if not L or any(c[4]>=1 for c in L) or z in ids: continue
  items.append((z,L[:3]))
jobs=[(c[0],c[1]) for z,L in items for c in L if not os.path.exists(c[1])]
def dl(j): subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',j[1],j[0]],capture_output=True)
with ThreadPoolExecutor(12) as ex: list(ex.map(dl,jobs))
json.dump([[z,[c[1] for c in L]] for z,L in items],open(pre+'_items.json','w'));print(len(items),len(jobs))
