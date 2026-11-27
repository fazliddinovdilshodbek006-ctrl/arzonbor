# retry.py picks done_dir idxs mode out_picks : buzilganlarni boshqa rejimda qayta
import sys,json
p=open(sys.argv[1]).read().split();d=json.load(open(sys.argv[2]+'/done.json'))
idx=[int(x) for x in sys.argv[3].split(',')];m=sys.argv[4]
open(sys.argv[5],'w').write(' '.join(p[i].split('!')[0]+'!'+m for i in idx))
