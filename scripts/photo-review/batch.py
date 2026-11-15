import json,re,sys
sys.path.insert(0,'/home/claude')
from zs import zs
UZ={'қаймоқли':'сливочный','қўзиқоринли':'грибы','нордон сутли тузланмаган':'кисломолочное несоленое','ўтлар билан':'зелень','шоколадли':'шоколадный','коктейл':'коктейль','қулубнай':'клубника','ёрмаси':'крупа','қути':'','пишлоқли':'сыр','чой ва кофе учун':'для кофе','соус учун':'','ёғлилиги':'','газланган':'','ширин':'','ичимлик':'','бутилка':'','пэт':'','апелсин':'апельсин','таъмли':'','сут':'молоко','шампун':'шампунь','совун':'мыло','тиш пастаси':'зубная паста','қадоғи':'','истеъмол':'','яшил':'','олма':'яблоко','шафтоли':'персик','гилос':'вишня','ананас':'ананас','банан':'банан','лимон':'лимон','мевали':'фрукт','ёнғоқли':'орех','кокос':'кокос','ванилли':'ваниль','какао':'какао','кукун':'порошок','суюқ':'жидкое','идиш ювиш':'для посуды','кир ювиш':'стиральный','вosita':''}
def size(n):
    m=re.search(r'(\d+(?:[.,]\d+)?)\s*(kg|g|гр|г|ml|мл|l|л|L)\b',n,re.I)
    if not m: return None
    v=float(m.group(1).replace(',','.')); u=m.group(2).lower()
    if u in('kg',): v*=1000;u='g'
    if u in('гр','г'): u='g'
    if u in('l','л'): v*=1000;u='ml'
    if u=='мл': u='ml'
    return (round(v),u)
def tsize(t):
    m=re.findall(r'(\d+(?:[.,]\d+)?)\s*(кг|г|мл|л)\b',t)
    out=[]
    for a,u in m:
        v=float(a.replace(',','.'))
        if u=='кг': v*=1000;u='g'
        elif u=='г': u='g'
        elif u=='л': v*=1000;u='ml'
        else: u='ml'
        out.append((round(v),u))
    return out
def q(n):
    s=n.lower()
    for k,v in UZ.items(): s=s.replace(k,v)
    s=re.sub(r'tetra brick aseptic|ПЭТ|фл/п|қути',' ',s,flags=re.I)
    s=re.sub(r'(\d+(?:[.,]\d+)?)\s*(kg|g|ml|l)\b',lambda m:m.group(1)+{'kg':'кг','g':'г','ml':'мл','l':'л'}[m.group(2).lower()],s,flags=re.I)
    s=re.sub(r'[,"()%]',' ',s); s=re.sub(r'\s+',' ',s).strip()
    return s
def brand(n):
    return re.split(r'[\s,]+',n.strip())[0].lower()
def run(items,out):
    res={}
    for k,n,c in items:
        sz=size(n); qs=[q(n)]
        b=brand(n); 
        if sz: qs.append(b+' '+str(sz[0] if sz[1]=='g' else sz[0])+(' г' if sz[1]=='g' else ' мл'))
        qs.append(b)
        best=None
        for qq in qs:
            r=zs(qq,10)
            for t,url,img in r:
                tl=t.lower(); sc=0
                if b in tl or b.replace('-','') in tl: sc+=2
                if sz and sz in tsize(t): sc+=3
                words=[w for w in re.findall(r'[a-zа-яё]{4,}',q(n).lower()) if w!=b]
                sc+=sum(1 for w in words if w[:5] in tl)
                if best is None or sc>best[0]: best=(sc,t,url,img,qq)
            if best and best[0]>=6: break
        res[k]={'name':n,'cat':c,'best':best}
        print(k,n,'=>',best[0] if best else None,best[1] if best else '',flush=True)
        json.dump(res,open(out,'w'),ensure_ascii=False)
if __name__=='__main__':
    items=json.load(open(sys.argv[1]))[int(sys.argv[2]):int(sys.argv[3])]
    items=[x for x in items if x[2]!='MEVA_SABZAVOT']
    run(items,sys.argv[4])
