import json,sys
p='/home/claude/tools/scripts/photo-review/category_fixes.json';F=json.load(open(p))
for a in sys.argv[1:]:
  z,old,new=a.split(':');F[z]=[old,new]
json.dump(F,open(p,'w'),ensure_ascii=False,indent=0);print(len(F))
