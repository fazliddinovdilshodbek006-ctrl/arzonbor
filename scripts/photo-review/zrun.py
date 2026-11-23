import json,sys
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from zs import zs
from concurrent.futures import ThreadPoolExecutor
Q=json.load(open(sys.argv[1]));out=sys.argv[2]
def one(kv):
  try: return kv[0],zs(kv[1],8)
  except Exception: return kv[0],[]
with ThreadPoolExecutor(5) as ex: R=dict(ex.map(one,Q.items()))
json.dump(R,open(out,'w'),ensure_ascii=False);print(sum(1 for v in R.values() if v),len(R))
