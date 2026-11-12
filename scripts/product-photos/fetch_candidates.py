"""
Finds openly licensed photos on Wikimedia Commons for each item in
items.json and downloads a few candidates so a person can pick the best one.

Runs in GitHub Actions (internet access). Output:
  scripts/product-photos/candidates/<item>/<n>.jpg
  scripts/product-photos/candidates/meta.json   (source page, author, license)
"""
import json
import os
import re
import time
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'candidates')
API = 'https://commons.wikimedia.org/w/api.php'
UA = 'ArzonBorImageBot/1.0 (https://github.com/fazliddinovdilshodbek006-ctrl/arzonbor)'
PER_ITEM = 12
OK_LICENSE = re.compile(r'^(public domain|pd|cc0|cc by(-sa)? [0-9.]+)', re.I)


def get(url, binary=False):
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
                return data if binary else json.loads(data)
        except Exception as e:  # rate limits / transient errors
            time.sleep(3 * (attempt + 1))
            last = e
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
        if min(ii.get('width', 0), ii.get('height', 0)) < 500:
            continue
        out.append({
            'title': p['title'],
            'page': ii.get('descriptionurl'),
            'thumb': ii.get('thumburl'),
            'license': lic,
            'artist': strip_html(meta.get('Artist', {}).get('value', '')),
        })
    return out


def main():
    items = json.load(open(os.path.join(HERE, 'items.json')))
    meta_path = os.path.join(OUT, 'meta.json')
    meta = json.load(open(meta_path)) if os.path.exists(meta_path) else {}
    for key, queries in items.items():
        if key in meta:
            continue
        seen, picks = set(), []
        for q in queries:
            for c in search(q):
                if c['title'] in seen:
                    continue
                seen.add(c['title'])
                picks.append(c)
            if len(picks) >= PER_ITEM:
                break
            time.sleep(1)
        picks = picks[:PER_ITEM]
        os.makedirs(os.path.join(OUT, key), exist_ok=True)
        for n, c in enumerate(picks):
            path = os.path.join(OUT, key, f'{n}.jpg')
            with open(path, 'wb') as f:
                f.write(get(c['thumb'], binary=True))
            time.sleep(0.5)
        meta[key] = picks
        print(key, len(picks), flush=True)
        json.dump(meta, open(meta_path, 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
