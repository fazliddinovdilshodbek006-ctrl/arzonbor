# mkcards.py srcdir target_name "idx,idx..reject" — kartalar papkasini tuzadi va kategoriyani ko'rsatadi
import json,os,subprocess,sys
from PIL import Image
src,tgt=sys.argv[1],sys.argv[2];rej={int(x) for x in sys.argv[3].split(',') if x} if len(sys.argv)>3 else set()
d=json.load(open(src+'/done.json'));acc=[z for i,z in enumerate(d) if i not in rej]
q=lambda s: [r.split('\t') for r in subprocess.run(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-At','-F','\t','-c',s],capture_output=True,text=True).stdout.strip().split('\n')]
rows={r[0]:r for r in q('select id,name,category,("imageUrl" is not null)::int from "Product" where id in (%s)'%','.join("'%s'"%z for z in acc))}
F=json.load(open('/home/claude/tools/scripts/photo-review/category_fixes.json'))
out='/home/claude/tools/scripts/photo-review/'+tgt;os.makedirs(out,exist_ok=True)
C=json.load(open(out+'/cards.json')) if os.path.exists(out+'/cards.json') else {}
for z in acc:
  if z not in rows: print('NO ROW',z);continue
  if rows[z][3]!='0': print('HAS IMG',z);continue
  Image.open(f'{src}/{z}.png').convert('RGB').save(f'{out}/{z}.webp',quality=88)
  C[z]=[rows[z][1],F.get(z,[0,rows[z][2]])[1],'']
  print(z,C[z][1][:6],C[z][0][:60])
json.dump(C,open(out+'/cards.json','w'),ensure_ascii=False,indent=0);print('jami',len(C))
