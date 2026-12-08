import re,json,sys,subprocess,os
main={os.path.basename(p)[:-5] for p in subprocess.check_output(['git','-C','/home/claude/tools','ls-tree','-r','--name-only','origin/main','apps/miniapp/public/products']).decode().split() if p.endswith('.webp')}
REDO=set(sys.argv[3].split(','))
src,dst=sys.argv[1],sys.argv[2]
s=open(src).read();rem=[];tot=[0]
def f(m):
    a=m.group(0);t=re.search(r'id-tag\\?">([^<\\]+)<',a);tot[0]+=1
    if t and t.group(1) in main and t.group(1) not in REDO: rem.append(t.group(1));return ''
    return a
out=re.sub(r'(?:\\n\s*)?<article class=\\"card.*?</article>',f,s,flags=re.S)
open(dst,'w').write(out)
print(os.path.basename(src),'karta',tot[0],'olib tashlandi',len(rem),'hajm',round(len(s)/1e6,1),'->',round(len(out.encode())/1e6,1),'MB')
json.dump(rem,open(dst+'.removed.json','w'))
