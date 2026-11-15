# Avtomatik moslash: Zelen nomidan brend va hajm/og'irlikni ajratib, magnit.tj va zakaz.ua dan
# BREND + HAJM ikkalasi mos kelgan nomzodlarni topadi. Natija -> JSON (keyin ko'z bilan tekshiriladi).
# Ishlatish: python3 automatch.py items.json out.json   (items.json = [[zl_id, name, cat], ...])
import re, json, sys, os, time
sys.path.insert(0, os.path.dirname(__file__))
from zs import zs
from ms import ms

GENERIC = r'(напиток|энергетик|энергетический|газированный|вода|сок|нектар|чай|кофе|шампунь|гель|мыло|зубная|паста|дезодорант|антиперспирант|стиральный|средство|порошок|крем|салфетки|подгузники|для|ичимлик|шарбати)'

def size(n):
    """'0,5 L' -> ('ml',500); '450 g' -> ('g',450); '1.5 kg' -> ('g',1500)"""
    s = n.lower().replace(',', '.')
    m = re.search(r'(\d+(?:\.\d+)?)\s*(ml|мл|l\b|л\b|литр|g\b|г\b|гр|kg|кг)', s)
    if not m: return None
    v, u = float(m.group(1)), m.group(2)
    if u in ('l', 'л', 'литр'): return ('ml', round(v * 1000))
    if u in ('ml', 'мл'): return ('ml', round(v))
    if u in ('kg', 'кг'): return ('g', round(v * 1000))
    return ('g', round(v))

def brand(n):
    w = [x for x in re.split(r'[\s,."«»()/]+', n.lower()) if x and not re.fullmatch(GENERIC, x)]
    return w[0] if w else ''

def same_size(a, b):
    return a and b and a[0] == b[0] and abs(a[1] - b[1]) <= max(2, a[1] * 0.02)

_mcache = {}
def mag(b):
    if b not in _mcache:
        try: _mcache[b] = ms(b, 300)
        except Exception: _mcache[b] = []
    return _mcache[b]

def match(z, n):
    b = brand(n); sz = size(n); out = []
    if not b or len(b) < 3: return out
    try: zr = zs(n if len(n) < 60 else ' '.join(n.split()[:6]), 10)
    except Exception: zr = []
    for t, u, i in zr: out.append(('zakaz', t, u, i.replace('s350x350', 's1350x1350')))
    for t, u, i in mag(b): out.append(('magnit', t, u, i))
    good = []
    for src, t, u, i in out:
        tl = t.lower()
        if b not in tl: continue
        if sz and not same_size(sz, size(t)): continue
        # nomdagi muhim so'zlar (ta'm/tur) qanchasi mos
        words = [w for w in re.findall(r'[a-zа-яёўқғҳ]{4,}', n.lower()) if w != b and not re.fullmatch(GENERIC, w)]
        score = sum(1 for w in words if w[:5] in tl)
        good.append(dict(src=src, title=t, url=u, img=i, score=score))
    good.sort(key=lambda x: -x['score'])
    return good[:3]

if __name__ == '__main__':
    items = json.load(open(sys.argv[1])); outp = sys.argv[2]
    res = json.load(open(outp)) if os.path.exists(outp) else {}
    for z, n, c in items:
        if z in res: continue
        res[z] = dict(name=n, cat=c, cands=match(z, n))
        if res[z]['cands']: print(z, n, '=>', res[z]['cands'][0]['title'], flush=True)
        json.dump(res, open(outp, 'w'), ensure_ascii=False)
