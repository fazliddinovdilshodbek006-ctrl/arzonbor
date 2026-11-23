import json,sys,re
sys.path.insert(0,'/home/claude/tools/scripts/photo-review')
from ms import ms
from zs import zs
from concurrent.futures import ThreadPoolExecutor
rem=json.load(open('zl_rem.json'));out=sys.argv[1]
def short(n):
  t=[w for w in re.split(r'[\s,]+',n) if w and not re.search(r'[ўқғҳ]',w.lower()) and w.lower() not in ('dona','kg','kgli')]
  return ' '.join(t[:3])
def one(r):
  c,i,n,lc,rs=r;res=[]
  for f,src in ((ms,'m'),(zs,'z')):
    for qq in {n[:70],short(n)}:
      try: res+=[[src]+list(x) for x in f(qq,8)]
      except Exception: pass
  seen=set();u=[]
  for x in res:
    if x[3] in seen: continue
    seen.add(x[3]);u.append(x)
  return i,u
with ThreadPoolExecutor(6) as ex: R=dict(ex.map(one,[r for r in rem if r[3]!='x']))
json.dump(R,open(out,'w'),ensure_ascii=False);print(sum(1 for v in R.values() if v),len(R))
