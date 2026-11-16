# Ommaviy: har mahsulot uchun Yandex rasm qidiruvi -> 6 tagacha yuklab, eng "toza" (oq fon, yetarli o'lcham) ni tanlaydi.
# python3 ybatch.py items.json out.json imgdir [workers]
import json, sys, os, subprocess, hashlib, re
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from yimg import yimg

def clean_q(n):
    n = re.sub(r'\b(ПЭТ|пэт|бутилка|шиша|алюмин(ий)?|банка|қути|пакет|пл|dona|фл|туба)\b', ' ', n, flags=re.I)
    return (re.sub(r'\s+', ' ', n).strip() + ' ' + os.environ.get('QSUF', '')).strip()

def dl(u, d):
    f = os.path.join(d, hashlib.md5(u.encode()).hexdigest()[:16] + '.img')
    if not os.path.exists(f):
        subprocess.run(['curl', '-sSL', '--max-time', '20', '-A', 'Mozilla/5.0', '-o', f, u], capture_output=True)
    return f

def score(f):
    try:
        im = Image.open(f).convert('RGB')
    except Exception:
        return -1, None
    w, h = im.size
    if min(w, h) < 250: return -1, None
    a = np.asarray(im.convert('L').resize((200, 200))).astype(int)
    border = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1], a[3], a[-4], a[:, 3], a[:, -4]])
    white = (border > 235).mean()
    fill = (a < 235).mean()          # mahsulot egallagan joy
    s = white * 2 + (0.3 if 0.08 < fill < 0.75 else -0.5) + min(w, h) / 2000
    return s, (w, h, round(white, 2), round(fill, 2))

def one(item, d):
    z, n, c = item
    try:
        res = yimg(clean_q(n), 8)
    except Exception:
        res = []
    best = []
    for img, pg, t in res[:int(os.environ.get("NDL","6"))]:
        f = dl(img, d); s, meta = score(f)
        if s > 0: best.append(dict(img=img, file=f, s=round(s, 3), meta=meta))
    best.sort(key=lambda x: -x['s'])
    return z, dict(name=n, cat=c, cands=best[:int(os.environ.get("NK","3"))])

if __name__ == '__main__':
    items = json.load(open(sys.argv[1])); outp = sys.argv[2]; d = sys.argv[3]; os.makedirs(d, exist_ok=True)
    W = int(sys.argv[4]) if len(sys.argv) > 4 else 6
    res = json.load(open(outp)) if os.path.exists(outp) else {}
    todo = [x for x in items if x[0] not in res]
    with ThreadPoolExecutor(W) as ex:
        for i, (z, v) in enumerate(ex.map(lambda it: one(it, d), todo)):
            res[z] = v
            if i % 10 == 0:
                tmp = outp + '.tmp'; json.dump(res, open(tmp, 'w'), ensure_ascii=False); os.replace(tmp, outp)
                print(i, len(todo), flush=True)
    tmp = outp + '.tmp'; json.dump(res, open(tmp, 'w'), ensure_ascii=False); os.replace(tmp, outp); print('done')
