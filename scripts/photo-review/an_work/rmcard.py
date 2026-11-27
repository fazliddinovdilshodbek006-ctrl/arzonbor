import json,sys,os
d='/home/claude/tools/scripts/photo-review/'+sys.argv[1];C=json.load(open(d+'/cards.json'))
for z in sys.argv[2:]:
  C.pop(z,None)
  if os.path.exists(f'{d}/{z}.webp'): os.remove(f'{d}/{z}.webp')
json.dump(C,open(d+'/cards.json','w'),ensure_ascii=False,indent=0);print(len(C))
