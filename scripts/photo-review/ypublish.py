# Tanlanganlarni tayyorlaydi: 400x400 webp (pubimg/<id>.webp) + ixcham karta HTML (bo'lim bo'yicha).
# python3 ypublish.py order.json picks.json outdir   picks = {"i": [fill, note, other_i|null], ...}
# Natija: outdir/files.json (publish_files uchun), outdir/cards_<CAT>.html
import json, sys, os, html, re
sys.path.insert(0, os.path.dirname(__file__))
from relabel import fit
from PIL import Image

def card(z, name, img, note, src):
    dom = re.sub(r'^https?://(www\.)?', '', src).split('/')[0] if src else 'yandex'
    a = f'<a class="source" href="{html.escape(src)}" target="_blank" rel="noreferrer">{dom} &rarr;</a>' if src else ''
    return (f'\n    <article class="card status-check"><div class="thumb"><img src="{img}" alt="" loading="lazy" /></div>'
            f'<div class="card-body"><div class="card-top"><span class="pill status-check">Tekshirib ko\'ring</span>'
            f'<span class="id-tag">{z}</span></div>'
            f'<h3 class="name">{html.escape(name)}</h3>' + (f'<p class="note">{html.escape(note)}</p>' if note else '') + f'{a}</div></article>')

if __name__ == '__main__':
    order = {str(x['i']): x for x in json.load(open(sys.argv[1]))}
    picks = json.load(open(sys.argv[2])); out = sys.argv[3]; os.makedirs(out, exist_ok=True)
    files, cards = [], {}
    for i, (fl, note, oth) in picks.items():
        v = order[i]; src = order[str(oth)] if oth is not None else v
        p = os.path.abspath(os.path.join(out, v['z'] + '.webp'))
        im = fit(Image.open(src['file']).convert('RGB'), None, fl)
        im.save(p, 'WEBP', quality=86)
        files.append({'as': f"img/{v['z']}.webp", 'path': p})
        cards.setdefault(v['cat'], '')
        cards[v['cat']] += card(v['z'], v['name'], f"img/{v['z']}.webp", note, src.get('img', '') if False else '')
    json.dump(files, open(os.path.join(out, 'files.json'), 'w'))
    for c, t in cards.items(): open(os.path.join(out, f'cards_{c}.html'), 'w').write(t)
    print(len(files), {c: len(t) for c, t in cards.items()})
