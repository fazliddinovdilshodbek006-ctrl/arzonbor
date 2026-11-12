"""
Finds openly licensed photos on Wikimedia Commons for each item in
items.json. For review it saves one numbered contact sheet per item
(candidates2/sheets/<item>.jpg) plus candidates2/meta.json with each
candidate's source page, author, licence and download URL. Originals are
not committed; prepare.py downloads the chosen ones again.

Runs in GitHub Actions (internet access).
"""
import io
import json
import os
import re
import time
import urllib.parse
import urllib.request

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'candidates2')
API = 'https://commons.wikimedia.org/w/api.php'
UA = 'ArzonBorImageBot/1.0 (https://github.com/fazliddinovdilshodbek006-ctrl/arzonbor)'
PER_ITEM = 12
OK_LICENSE = re.compile(r'^(public domain|pd|cc0|cc by(-sa)? [0-9.]+)', re.I)


def get(url, binary=False):
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    last = None
    for attempt in range(4):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
                return data if binary else json.loads(data)
        except Exception as e:  # rate limits / transient errors
            last = e
            time.sleep(3 * (attempt + 1))
    raise last


def strip_html(s):
    return re.sub(r'<[^>]+>', '', s or '').strip()


def search(query):
    params = {
        'action': 'query', 'format': 'json', 'generator': 'search', 'gsrsearch': f'{query} filetype:bitmap',
        'gsrnamespace': 6, 'gsrlimit': 40, 'prop': 'imageinfo',
        'iiprop': 'url|size|mime|extmetadata', 'iiurlwidth': 1400,
    }
    data = get(API + '?' + urllib.parse.urlencode(params))
    pages = sorted(data.get('query', {}).get('pages', {}).values(), key=lambda p: p.get('index', 0))
    out = []
    for p in pages:
        ii = (p.get('imageinfo') or [{}])[0]
        meta = ii.get('extmetadata', {})
        lic = meta.get('LicenseShortName', {}).get('value', '')
        if ii.get('mime') not in ('image/jpeg', 'image/png'):
            continue
        if not OK_LICENSE.match(lic.strip()):
            continue
        if min(ii.get('width', 0), ii.get('height', 0)) < 700:
            continue
        out.append({
            'title': p['title'], 'page': ii.get('descriptionurl'), 'thumb': ii.get('thumburl'),
            'license': lic, 'artist': strip_html(meta.get('Artist', {}).get('value', '')),
        })
    return out


def contact_sheet(images, path):
    cell = 220
    cols = 6
    rows = (len(images) + cols - 1) // cols
    sheet = Image.new('RGB', (cols * cell, max(1, rows) * cell), (200, 200, 200))
    d = ImageDraw.Draw(sheet)
    for i, im in enumerate(images):
        im = im.convert('RGB')
        im.thumbnail((cell - 6, cell - 6))
        x, y = (i % cols) * cell, (i // cols) * cell
        sheet.paste(im, (x + (cell - im.width) // 2, y + (cell - im.height) // 2))
        d.rectangle([x + 2, y + 2, x + 30, y + 26], fill=(255, 255, 255))
        d.text((x + 8, y + 6), str(i), fill=(0, 0, 0))
    sheet.save(path, quality=80)


def main():
    items = json.load(open(os.path.join(HERE, 'items.json')))
    os.makedirs(os.path.join(OUT, 'sheets'), exist_ok=True)
    meta_path = os.path.join(OUT, 'meta.json')
    meta = json.load(open(meta_path)) if os.path.exists(meta_path) else {}
    for key, queries in items.items():
        if key in meta:
            continue
        seen, picks = set(), []
        for q in queries:
            for c in search(q):
                if c['title'] not in seen:
                    seen.add(c['title'])
                    picks.append(c)
            time.sleep(1)
        picks = picks[:PER_ITEM]
        images = []
        for c in picks:
            try:
                images.append(Image.open(io.BytesIO(get(c['thumb'], binary=True))))
            except Exception:
                images.append(Image.new('RGB', (10, 10), (255, 0, 0)))
            time.sleep(0.3)
        contact_sheet(images, os.path.join(OUT, 'sheets', f'{key}.jpg'))
        meta[key] = picks
        json.dump(meta, open(meta_path, 'w'), ensure_ascii=False, indent=1)
        print(key, len(picks), flush=True)


if __name__ == '__main__':
    main()
