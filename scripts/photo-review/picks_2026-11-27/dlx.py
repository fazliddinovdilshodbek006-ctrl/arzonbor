import json,os,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
Q=json.load(open(sys.argv[1]));R=json.load(open(sys.argv[2]));jobs=[]
for z in Q:
  L=sorted([c for c in (R.get(z) or []) if c[4]>=1],key=lambda c:(-c[4],-c[3]))[:3]
  jobs+=[(c[0],c[1]) for c in L if not os.path.exists(c[1]) or os.path.getsize(c[1])<500]
def dl(j): subprocess.run(['curl','-sSL','--max-time','15','-A','Mozilla/5.0','-o',j[1],j[0]],capture_output=True)
with ThreadPoolExecutor(12) as ex: list(ex.map(dl,jobs))
print(len(jobs))
