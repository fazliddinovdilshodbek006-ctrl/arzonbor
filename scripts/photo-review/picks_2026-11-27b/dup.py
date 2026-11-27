# dup.py newdir : yangi kartalarni sahifadagi barcha rasmlar bilan dHash orqali solishtiradi
import sys,glob,os,json
from PIL import Image
import numpy as np
def dh(f):
  a=np.asarray(Image.open(f).convert('L').resize((17,16)),dtype=int);return (a[:,1:]>a[:,:-1]).flatten()
new=sys.argv[1];base='/home/claude/tools/scripts/photo-review/'
old=[f for f in glob.glob(base+'**/*.webp',recursive=True) if not f.startswith(base+new+'/')]
H={};
for f in old:
  z=os.path.basename(f)[:-5]
  try: H.setdefault(z,dh(f))
  except: pass
ks=list(H);M=np.array([H[k] for k in ks])
N=[f for f in glob.glob(base+new+'/*.webp')];NH={os.path.basename(f)[:-5]:dh(f) for f in N}
nk=list(NH);NM=np.array([NH[k] for k in nk])
out=[]
for i,k in enumerate(nk):
  d=(M!=NM[i]).sum(1);j=d.argmin()
  if d[j]<=18 and ks[j]!=k: out.append((k,ks[j],int(d[j])))
  d2=(NM!=NM[i]).sum(1);d2[i]=999;j2=d2.argmin()
  if d2[j2]<=18 and k<nk[j2]: out.append((k,nk[j2],int(d2[j2])))
print(json.dumps(out))
