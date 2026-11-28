import json,re,subprocess,sys
def q(s): return [r.split('\t') for r in subprocess.run(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-At','-F','\t','-c',s],capture_output=True,text=True,check=True).stdout.strip().split('\n')]
rows=q('select p.id,p.name,p.category,(p."imageUrl" is not null)::int, coalesce(string_agg(distinct pr."storeId",\',\'),\'\') from "Product" p join "Price" pr on pr."productId"=p.id group by p.id order by p.id')
CATS=['ICHIMLIK','SUT_TUXUM','GOSHT_KOLBASA','NON','MEVA_SABZAVOT','YORMA_DON','SHIRINLIK_GAZAK','MAISHIY_KIMYO']
W='/home/claude/work/'
L={}
for fn,t in [('topilmadi.md','t'),('noma_lum.md','n')]:
  for line in open('/home/claude/tools/scripts/photo-review/'+fn):
    m=re.match(r'- (.*) \(((?:zl|zn)_r?\d+)\)(?: — (.*))?',line.strip())
    if m: L[m[2]]=(t,m[3] or '')
# extra per-id overrides (moslash kerak etc.) written by me during review
try: L.update({k:tuple(v) for k,v in json.load(open(W+'stats/extra_lists.json')).items()})
except FileNotFoundError: pass
res={}
for f in ['q13_res.json','q13b_res.json','q13c_res.json']:
  try: res.update(json.load(open(W+f)))
  except Exception: pass
BAK=re.compile(r'(paxlava|pahlava|пахлава|napaleon|napoleon|наполеон|medovik|pirojn|пирожн|\btort\b|^прага, торт|^сникерс, торт|baraka (praga )?shirinlik)',re.I)
ANR=set(json.load(open('/home/claude/tools/scripts/photo-review/an_work/reviewed.json')))
FIX=json.load(open('/home/claude/tools/scripts/photo-review/category_fixes.json'))
P=[]
cnt={}
for id_,name,cat,img,st in rows:
  ss=st.split(',');mask=(1 if 'zelen' in ss else 0)|(2 if 'zelen-neoclassic' in ss else 0)|(4 if 'bisyor' in ss else 0)|(8 if 'anora' in ss else 0)
  lc,rs='',''
  if img=='0':
    if BAK.search(name): lc,rs='x','Pishiriq — qoidaga ko\'ra rasm qo\'yilmaydi'
    elif id_ in L: lc,rs=L[id_]
    elif id_.startswith('zn'):
      if id_ in res:
        good=[c for c in res[id_] if c[4]>=1 and c[3]>=0.8 and 0.05<c[5]<0.8]
        lc,rs=('m','Internetda o\'xshash rasm bor, lekin varianti/hajmi/brendi aniq mos kelmadi') if good else ('t','Qidiruvda bu mahsulot rasmi chiqmadi')
      else: lc,rs='q','Hali qidirilmagan'
    elif id_.startswith('an'):
      lc,rs=('m','Ko\'rib chiqildi — mos rasm topilmadi (boshqa variant/hajm/brend)') if id_ in ANR else ('q','Hali ko\'rib chiqilmagan (navbatda)')
    else: lc,rs='q','Hali ro\'yxatga kiritilmagan'
  cnt[lc]=cnt.get(lc,0)+1
  cat=FIX.get(id_,[None,cat])[1]
  P.append([id_,name,CATS.index(cat),mask,int(img),lc,rs])
# compress reasons
R=sorted(set(p[6] for p in P)); ri={r:i for i,r in enumerate(R)}
for p in P: p[6]=ri[p[6]]
print(len(P),cnt,file=sys.stderr)
js='window.ARZ_STATS='+json.dumps({'cats':CATS,'reasons':R,'p':P,'built':sys.argv[1] if len(sys.argv)>1 else ''},ensure_ascii=False,separators=(',',':'))+';\n'
open('data4.js','w').write(js)
