import json,subprocess,glob,os
PR='/home/claude/tools/scripts/photo-review';tgt=PR+'/mt_2026-12-08';os.makedirs(tgt,exist_ok=True)
r=json.load(open('pairs.json'));ok=[int(x) for x in open('ok.txt').read().split()]
cards={}
for f in glob.glob(PR+'/*/*.webp'):
    if '/mt_' not in f: cards.setdefault(os.path.basename(f)[:-5],f)
F=json.load(open(PR+'/category_fixes.json'))
ids=[r[i][0] for i in ok]+[r[i][1] for i in ok]
q=dict((l.split('\t')[0],l.split('\t')[1:]) for l in subprocess.check_output(['psql','-h','/tmp/pg','-p','5499','-U','pg','ab','-AtF','\t','-c','select id,name,category from "Product" where id in (%s)'%','.join("'%s'"%i for i in ids)]).decode().split('\n') if l)
C=json.load(open(tgt+'/cards.json')) if os.path.exists(tgt+'/cards.json') else {}
miss=0
for i in ok:
    u,o,_=r[i]
    if u in C: continue
    if o in cards: data=open(cards[o],'rb').read()
    else:
        try: data=subprocess.check_output(['git','-C','/home/claude/tools','show',f'origin/main:apps/miniapp/public/products/{o}.webp'])
        except Exception: miss+=1;continue
    open(f'{tgt}/{u}.webp','wb').write(data)
    cat=F.get(o,[0,q[o][1]])[1] if o in F else q[o][1]
    C[u]=[q[u][0],F.get(u,[0,cat])[1] if u in F else cat,f'Bir xil mahsulot: {q[o][0]} ({o}) rasmi']
json.dump(C,open(tgt+'/cards.json','w'),ensure_ascii=False,indent=0);print(len(C),'miss',miss)
