"""
Tungi rasm qidiruvi (2026-12-15) — runs in GitHub Actions, which has internet.

Started by prepare.py when scripts/product-photos/tungi_job.py exists. The job
file says what to do:

  JOB = {"mode": "search", "batch": "b001", "start": 0, "end": 120}
      Search pictures for queue.json[start:end] (Yandex, then Bing), download up
      to 6 candidates per product and draw review sheets:
        tungi/batches/<batch>/cands.json   candidate URLs per product
        tungi/batches/<batch>/sheet_NN.jpg 8 products per sheet, numbered
  JOB = {"mode": "process", "batch": "b001"}
      Cut out the candidates chosen in tungi/batches/<batch>/picks.txt
      ("<id> <n>" or "<id> <n> x0,y0,x1,y1" crop in fractions), put each on a
      400x400 white square like the photos already in the app:
        tungi/out/<id>.webp, tungi/batches/<batch>/done_NN.jpg (check sheet)

Nothing here touches the database or apps/miniapp/public.
"""
import hashlib
import html
import io
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

from PIL import Image, ImageDraw, ImageFilter, ImageFont

Image.MAX_IMAGE_PIXELS = 40_000_000   # huge pictures starve the small runner

HERE = os.path.dirname(os.path.abspath(__file__))
UA = ('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0 Safari/537.36')
SKIP_HOSTS = ('pinterest', 'instagram', 'facebook', 'tiktok', 'vk.com', 'userapi.com', 'youtube', 'ytimg')
PER_ITEM = 6
FONT_PATHS = ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
              '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf']


def font(size):
    for p in FONT_PATHS:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def fetch(url, binary=False, timeout=20, headers=None):
    h = {'User-Agent': UA, 'Accept-Language': 'ru,uz;q=0.9,en;q=0.8'}
    if headers:
        h.update(headers)
    req = urllib.request.Request(url, headers=h)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        data = r.read(8_000_000)
    return data if binary else data.decode('utf8', 'ignore')


STATS = {'yandex': 0, 'yandex_captcha': 0, 'bing': 0, 'errors': 0}
T0 = time.time()
BUDGET = 25 * 60          # stop starting new products after this many seconds


def yandex(q, n=12):
    # Yandex usually shows a captcha to cloud machines: stop asking after 3
    if STATS['yandex_captcha'] >= 3 and STATS['yandex'] == 0:
        return []
    try:
        h = fetch('https://yandex.ru/images/search?family=yes&text=' + urllib.parse.quote(q), timeout=10)
    except Exception:
        STATS['errors'] += 1
        return []
    if 'showcaptcha' in h or 'captcha' in h[:3000].lower():
        STATS['yandex_captcha'] += 1
        return []
    out = []
    for m in re.finditer(r'data-bem=\'(\{"serp-item".*?)\'', h):
        try:
            d = json.loads(html.unescape(m.group(1)))['serp-item']
            out.append((d['img_href'], d.get('snippet', {}).get('url', ''), d.get('snippet', {}).get('title', '')))
        except Exception:
            continue
    if not out:
        for m in re.finditer(r'"origUrl":"(.*?)"', h):
            out.append((m.group(1).encode().decode('unicode_escape', 'ignore'), '', ''))
    if not out:
        for m in re.finditer(r'img_url=([^&"]+)', h):
            out.append((urllib.parse.unquote(m.group(1)), '', ''))
    if out:
        STATS['yandex'] += 1
    return out[:n]


def bing(q, n=12):
    url = ('https://www.bing.com/images/async?q=' + urllib.parse.quote(q) +
           '&first=0&count=35&mmasync=1&setlang=ru&adlt=strict')
    try:
        h = fetch(url, timeout=12)
    except Exception:
        STATS['errors'] += 1
        return []
    out = []
    for m in re.finditer(r'\sm="(\{.*?\})"', h):
        try:
            d = json.loads(html.unescape(m.group(1)))
            out.append((d['murl'], d.get('purl', ''), d.get('t', '')))
        except Exception:
            continue
    if out:
        STATS['bing'] += 1
    return out[:n]


def host(u):
    try:
        return urllib.parse.urlparse(u).hostname or ''
    except Exception:
        return ''


def norm_words(s):
    return [w for w in re.findall(r'[a-zа-яёўқғҳ0-9]+', (s or '').lower()) if len(w) > 1]


def download(u, dst):
    if os.path.exists(dst):
        try:
            return Image.open(dst).size
        except Exception:
            pass
    try:
        b = fetch(u, binary=True, timeout=8)
        im = Image.open(io.BytesIO(b))
        if min(im.size) < 250 or im.size[0] * im.size[1] > 40_000_000:
            return None
        im.draft('RGB', (1400, 1400))
        im.load()
        orig = im.size
        if max(im.size) > 1400:
            im.thumbnail((1400, 1400), Image.LANCZOS)
        if im.mode in ('RGBA', 'LA', 'P'):
            im = im.convert('RGBA')
            bg = Image.new('RGBA', im.size, 'white')
            bg.alpha_composite(im)
            im = bg
        im = im.convert('RGB')
        im.save(dst, 'JPEG', quality=90)
        return orig
    except Exception:
        return None


# Open Food Facts: free product base looked up by barcode (data ODbL, photos
# CC-BY-SA, credit "Open Food Facts contributors"). Used first for items with a real barcode.
OFF_INFO = {}


def off_lookup(bc):
    url = ('https://world.openfoodfacts.org/api/v2/product/%s.json?fields='
           'product_name,product_name_ru,brands,quantity,image_front_url,image_url,selected_images' % bc)
    d = None
    for wait in (0, 3, 10, 30):
        if wait:
            time.sleep(wait)
        try:
            d = json.loads(fetch(url, timeout=15, headers={'User-Agent': 'ArzonBor-photo-helper/1.0'}))
            break
        except urllib.error.HTTPError as e:
            if e.code == 404:
                STATS['off_none'] = STATS.get('off_none', 0) + 1
                return []
            STATS['off_retry'] = STATS.get('off_retry', 0) + 1
        except Exception:
            STATS['off_retry'] = STATS.get('off_retry', 0) + 1
    if d is None:
        STATS['off_miss'] = STATS.get('off_miss', 0) + 1
        return []
    if d.get('status') != 1:
        return []
    pr = d.get('product') or {}
    STATS['off'] = STATS.get('off', 0) + 1
    OFF_INFO[bc] = {k: pr.get(k) for k in ('product_name', 'product_name_ru', 'brands', 'quantity')}
    urls = []
    front = ((pr.get('selected_images') or {}).get('front') or {}).get('display') or {}
    for u in [pr.get('image_front_url'), pr.get('image_url')] + list(front.values()):
        if u and u not in urls:
            urls.append(u.replace('.400.jpg', '.full.jpg').replace('.200.jpg', '.full.jpg'))
    page = 'https://world.openfoodfacts.org/product/%s' % bc
    return [{'img': u, 'page': page, 'title': 'Open Food Facts ' + (pr.get('product_name') or ''), 'score': 99,
             'license': 'CC-BY-SA, Open Food Facts contributors'} for u in urls[:3]]


def search_one(item, cdir):
    z = item['id']
    if time.time() - T0 > BUDGET:
        return z, None
    queries = item['queries']
    keys = norm_words(item.get('brand') or '')
    found, seen = [], set()
    if item.get('bc'):
        for c in off_lookup(item['bc']):
            if c['img'] not in seen:
                seen.add(c['img'])
                found.append(c)
    name_keys = [w for w in norm_words(item.get('name') or '') if not w.isdigit() and len(w) > 2]
    skip = set(item.get('skip') or [])
    first, second = (bing, yandex) if item.get('engine') == 'bing' else (yandex, bing)
    for q in queries:
        res = first(q)
        if not res:
            res = second(q)
        res = [r for r in res if r[0] not in skip]
        by_code = bool(item.get('bc')) and q == item['bc']
        for img, pg, t in res:
            if not img.startswith('http') or img in seen:
                continue
            if any(s in host(img) or s in host(pg) for s in SKIP_HOSTS):
                continue
            txt = (img + ' ' + pg + ' ' + t).lower()
            score = sum(k in txt for k in keys)
            if by_code:
                # A web search for the bare number returns any product that shares
                # digits; keep a result only when its page also names this product.
                hits = sum(k in txt for k in name_keys)
                if not (score or hits >= 2):
                    continue
                score += 2
            seen.add(img)
            found.append({'img': img, 'page': pg, 'title': t[:120], 'score': score})
        if len(found) >= 16 and not (item.get('bc') and q == item['bc']):
            break
        time.sleep(0.5)
    found.sort(key=lambda c: -c['score'])
    picks = []
    top = found[:12]
    files = [os.path.join(cdir, hashlib.md5(c['img'].encode()).hexdigest()[:12] + '.jpg') for c in top]
    with ThreadPoolExecutor(3) as ex:
        sizes = list(ex.map(download, [c['img'] for c in top], files))
    for c, f, size in zip(top, files, sizes):
        if not size:
            continue
        c['file'] = os.path.basename(f)
        c['size'] = list(size)
        picks.append(c)
        if len(picks) >= PER_ITEM:
            break
    return z, picks


def thumb(path, box):
    im = Image.open(path).convert('RGB')
    im.thumbnail((box, box), Image.LANCZOS)
    return im


def draw_sheets(items, cands, cdir, bdir, prefix='sheet'):
    T, PAD, LABEL = 190, 8, 34
    rows_per = 8
    f_big, f_small = font(17), font(13)
    W = PAD + PER_ITEM * (T + PAD)
    n_sheets = 0
    for s in range(0, len(items), rows_per):
        chunk = items[s:s + rows_per]
        H = PAD + len(chunk) * (LABEL + T + PAD)
        sheet = Image.new('RGB', (W, H), (205, 205, 205))
        d = ImageDraw.Draw(sheet)
        y = PAD
        for it in chunk:
            name = (it.get('name') or '')[:90]
            d.text((PAD, y + 4), f"{it['id']}  {name}", fill=(0, 0, 0), font=f_big)
            y += LABEL
            for j, c in enumerate(cands.get(it['id'], [])[:PER_ITEM]):
                x = PAD + j * (T + PAD)
                try:
                    t = thumb(os.path.join(cdir, c['file']), T)
                    sheet.paste(t, (x + (T - t.width) // 2, y + (T - t.height) // 2))
                except Exception:
                    pass
                d.rectangle((x, y, x + 26, y + 20), fill=(220, 0, 0))
                d.text((x + 7, y + 2), str(j), fill=(255, 255, 255), font=f_big)
                d.text((x + 2, y + T - 15), f"{c['size'][0]}x{c['size'][1]} {host(c['page'] or c['img'])[:22]}",
                       fill=(0, 0, 160), font=f_small)
            y += T + PAD
        n_sheets += 1
        sheet.save(os.path.join(bdir, f'{prefix}_{n_sheets:02d}.jpg'), quality=80)
    return n_sheets


def run_search(job):
    queue = json.load(open(os.path.join(HERE, job.get('queue', 'queue.json'))))
    items = queue[job.get('start', 0):job.get('end', len(queue))]
    bdir = os.path.join(HERE, 'batches', job['batch'])
    cdir = os.path.join('/tmp', 'tungi_cands')
    os.makedirs(bdir, exist_ok=True)
    os.makedirs(cdir, exist_ok=True)
    cands, not_reached = {}, []
    with ThreadPoolExecutor(5) as ex:
        for z, picks in ex.map(lambda it: search_one(it, cdir), items):
            if picks is None:
                not_reached.append(z)
            else:
                cands[z] = picks
    shown = [it for it in items if cands.get(it['id'])]
    n = draw_sheets(shown, cands, cdir, bdir)
    json.dump({'job': job, 'stats': STATS, 'cands': cands, 'off_info': OFF_INFO,
               'no_candidates': [it['id'] for it in items if it['id'] in cands and not cands[it['id']]],
               'not_reached': not_reached},
              open(os.path.join(bdir, 'cands.json'), 'w'), ensure_ascii=False, indent=0)
    print('search done', job['batch'], len(items), 'with candidates', len(shown), 'sheets', n, STATS, flush=True)


def run_off(job):
    """Open Food Facts only: look every item up by its barcode (at most ~90 a minute,
    the API's limit) and keep the photos of the ones it knows."""
    queue = json.load(open(os.path.join(HERE, job.get('queue', 'queue.json'))))
    items = queue[job.get('start', 0):job.get('end', len(queue))]
    bdir = os.path.join(HERE, 'batches', job['batch'])
    cdir = os.path.join('/tmp', 'tungi_cands')
    os.makedirs(bdir, exist_ok=True)
    os.makedirs(cdir, exist_ok=True)
    cands, not_reached = {}, []
    budget = job.get('budget', 50 * 60)
    for it in items:
        if time.time() - T0 > budget:
            not_reached.append(it['id'])
            continue
        t = time.time()
        found = off_lookup(it['bc']) if it.get('bc') else []
        if found:
            files = [os.path.join(cdir, hashlib.md5(c['img'].encode()).hexdigest()[:12] + '.jpg') for c in found]
            picks = []
            for c, f in zip(found, files):
                size = download(c['img'], f)
                if size:
                    c['file'] = os.path.basename(f)
                    c['size'] = list(size)
                    picks.append(c)
            if picks:
                cands[it['id']] = picks
        time.sleep(max(0, job.get('gap', 1.0) - (time.time() - t)))
    shown = [it for it in items if cands.get(it['id'])]
    n = draw_sheets(shown, cands, cdir, bdir)
    json.dump({'job': job, 'stats': STATS, 'cands': cands, 'off_info': OFF_INFO,
               'no_candidates': [], 'not_reached': not_reached},
              open(os.path.join(bdir, 'cands.json'), 'w'), ensure_ascii=False, indent=0)
    print('off done', job['batch'], len(items), 'found', len(shown), 'sheets', n, STATS, flush=True)


# ── cutting out ──────────────────────────────────────────────────────────────
_SESSION = None


def rembg_cut(im):
    global _SESSION
    from rembg import new_session, remove
    if _SESSION is None:
        _SESSION = new_session('isnet-general-use')
    big = im.resize((im.width * 2, im.height * 2), Image.LANCZOS) if max(im.size) < 900 else im
    rgba = remove(big, session=_SESSION, post_process_mask=True)
    a = rgba.getchannel('A')
    a = a.point(lambda v: 255 if v > 140 else (0 if v < 60 else int((v - 60) * 255 / 80)))
    a = a.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    return big, a


def white_cut(im, thr=242):
    """Photo already on white: remove only the white that touches the border,
    so white parts of the pack itself stay."""
    from PIL import ImageDraw as _D
    g = im.convert('L')
    m = g.point(lambda v: 255 if v >= thr else 0)
    W, H = m.size
    px = m.load()
    pts = [(x, 0) for x in range(0, W, 7)] + [(x, H - 1) for x in range(0, W, 7)] + \
          [(0, y) for y in range(0, H, 7)] + [(W - 1, y) for y in range(0, H, 7)]
    for pt in pts:
        if px[pt] == 255:
            _D.floodfill(m, pt, 128)
    a = m.point(lambda v: 0 if v == 128 else 255)
    a = a.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    return im, a


def keep_cut(im, thr=245):
    """White pack on white photo: keep the whole picture, only trim the
    white margins, so nothing of the pack is erased."""
    g = im.convert('L').point(lambda v: 255 if v < thr else 0)
    bb = g.getbbox() or (0, 0, im.width, im.height)
    a = Image.new('L', im.size, 0)
    a.paste(255, bb)
    return im, a


def on_white(rgb, a, fill=0.83):
    bb = a.point(lambda v: 255 if v > 30 else 0).getbbox()
    if not bb:
        return None
    rgb, a = rgb.crop(bb), a.crop(bb)
    s = 400 * fill / max(rgb.size)
    size = (max(1, round(rgb.width * s)), max(1, round(rgb.height * s)))
    rgb, a = rgb.resize(size, Image.LANCZOS), a.resize(size, Image.LANCZOS)
    c = Image.new('RGB', (400, 400), 'white')
    c.paste(rgb, ((400 - rgb.width) // 2, (400 - rgb.height) // 2), a)
    return c


def border_white(im):
    g = im.convert('L').resize((100, 100))
    px = g.load()
    b = [px[i, 0] for i in range(100)] + [px[i, 99] for i in range(100)] + \
        [px[0, i] for i in range(100)] + [px[99, i] for i in range(100)]
    return sum(v > 240 for v in b) / len(b)


def run_process(job):
    bdir = os.path.join(HERE, 'batches', job['batch'])
    out = os.path.join(HERE, 'out')
    os.makedirs(out, exist_ok=True)
    data = json.load(open(os.path.join(bdir, 'cands.json')))
    cands = data['cands']
    picks = []
    pname = job.get('picks', 'picks.txt')
    tag = '' if pname == 'picks.txt' else '_' + pname.split('.')[0]
    for line in open(os.path.join(bdir, pname), encoding='utf8'):
        line = line.split('#')[0].strip()
        if not line:
            continue
        p = line.split()
        rest = p[2:]
        crop = next((t for t in rest if ',' in t), None)
        picks.append((p[0], int(p[1]), crop, 'keep' if 'keep' in rest else ('cut' in rest)))
    done, failed = [], []
    for z, j, crop, force_cut in picks:
        try:
            c = cands[z][j]
            b = fetch(c['img'], binary=True, timeout=25)
            im = Image.open(io.BytesIO(b))
            if im.mode in ('RGBA', 'LA', 'P'):
                im = im.convert('RGBA')
                bg = Image.new('RGBA', im.size, 'white')
                bg.alpha_composite(im)
                im = bg
            im = im.convert('RGB')
            if crop:
                x0, y0, x1, y1 = map(float, crop.split(','))
                W, H = im.size
                im = im.crop((int(x0 * W), int(y0 * H), int(x1 * W), int(y1 * H)))
            if force_cut == 'keep':
                rgb, a = keep_cut(im)
            elif border_white(im) > 0.96 and not force_cut:
                rgb, a = white_cut(im)
            else:
                rgb, a = rembg_cut(im)
            res = on_white(rgb, a)
            if res is None:
                failed.append(z)
                continue
            res.save(os.path.join(out, f'{z}.webp'), 'WEBP', quality=88, method=6)
            done.append({'id': z, 'source': c['page'] or c['img'], 'img': c['img']})
            print('ok', z, flush=True)
        except Exception as e:
            print('ERR', z, e, flush=True)
            failed.append(z)
    # check sheets of the finished photos, 24 per sheet
    f = font(13)
    for s in range(0, len(done), 24):
        chunk = done[s:s + 24]
        sheet = Image.new('RGB', (6 * 210, ((len(chunk) + 5) // 6) * 230), (205, 205, 205))
        d = ImageDraw.Draw(sheet)
        for k, it in enumerate(chunk):
            x, y = (k % 6) * 210, (k // 6) * 230
            sheet.paste(Image.open(os.path.join(out, it['id'] + '.webp')).resize((200, 200)), (x + 5, y + 5))
            d.text((x + 6, y + 208), it['id'], fill=(0, 0, 0), font=f)
        sheet.save(os.path.join(bdir, f'done{tag}_{s // 24 + 1:02d}.jpg'), quality=82)
    json.dump({'done': done, 'failed': failed}, open(os.path.join(bdir, f'done{tag}.json'), 'w'),
              ensure_ascii=False, indent=0)
    print('process done', len(done), 'failed', failed, flush=True)


def run_regrade(job):
    """Redo photos made by the old prepare.py polish step (it boosted colour
    18%, contrast 10%) from the untouched source, with no colour change."""
    items = json.load(open(os.path.join(HERE, job.get('list', 'regrade.json'))))
    out = os.path.join(HERE, 'out', 'regrade')
    bdir = os.path.join(HERE, 'batches', job['batch'])
    os.makedirs(out, exist_ok=True)
    os.makedirs(bdir, exist_ok=True)
    done, failed = [], []
    for it in items:
        z = it['key']
        try:
            url = it.get('img')
            if not url:
                h = fetch(it['page'], timeout=20)
                m = re.search(r'property="og:image"\s+content="([^"]+)"', h) or \
                    re.search(r'content="([^"]+)"\s+property="og:image"', h) or \
                    re.search(r'(https://img\d*\.zakaz\.ua/[^"\s]+?\.(?:jpg|jpeg|png|webp))', h)
                if not m:
                    raise ValueError('no image on page')
                url = html.unescape(m.group(1))
            time.sleep(4)
            b = fetch(url, binary=True, timeout=25, headers={'User-Agent': 'ArzonBor-photo-helper/1.0 (https://github.com/fazliddinovdilshodbek006-ctrl/arzonbor)'})
            im = Image.open(io.BytesIO(b))
            if im.mode in ('RGBA', 'LA', 'P'):
                im = im.convert('RGBA')
                bg = Image.new('RGBA', im.size, 'white')
                bg.alpha_composite(im)
                im = bg
            im = im.convert('RGB')
            rgb, a = white_cut(im) if border_white(im) > 0.96 else rembg_cut(im)
            res = on_white(rgb, a)
            if res is None:
                raise ValueError('empty cut')
            res.save(os.path.join(out, f'{z}.webp'), 'WEBP', quality=90, method=6)
            done.append({'id': z, 'source': it['page'], 'img': url})
            print('ok', z, flush=True)
        except Exception as e:
            print('ERR', z, e, flush=True)
            failed.append(z)
    json.dump({'done': done, 'failed': failed}, open(os.path.join(bdir, 'done.json'), 'w'),
              ensure_ascii=False, indent=0)
    print('regrade done', len(done), 'failed', failed, flush=True)


OFF_DUMP = 'https://static.openfoodfacts.org/data/en.openfoodfacts.org.products.csv.gz'


def run_offdump(job):
    """Open Food Facts from its full data export: one download, then every barcode
    of the queue is looked up locally (no per-product API calls, no rate limit)."""
    import csv
    import subprocess
    queue = json.load(open(os.path.join(HERE, job.get('queue', 'queue.json'))))
    items = queue[job.get('start', 0):job.get('end', len(queue))]
    bdir = os.path.join(HERE, 'batches', job['batch'])
    cdir = os.path.join('/tmp', 'tungi_cands')
    os.makedirs(bdir, exist_ok=True)
    os.makedirs(cdir, exist_ok=True)
    want = {}
    for it in items:
        bc = str(it.get('bc') or '').strip()
        if not bc.isdigit():
            continue
        for v in {bc, bc.lstrip('0'), bc.zfill(13), bc.lstrip('0').zfill(13)}:
            want.setdefault(v, []).append(it)
    codes = '/tmp/off_codes.txt'
    open(codes, 'w').write('\n'.join(want) + '\n')
    hits = '/tmp/off_hits.tsv'
    cmd = ("curl -sL --retry 3 '%s' | gzip -dc | "
           "awk -F'\\t' 'NR==FNR{a[$1];next} FNR==1||($1 in a)' %s - > %s") % (OFF_DUMP, codes, hits)
    t = time.time()
    subprocess.run(['bash', '-o', 'pipefail', '-c', cmd], check=False)
    print('dump filtered in', int(time.time() - t), 's', flush=True)
    csv.field_size_limit(10 ** 8)
    rows = list(csv.reader(open(hits, encoding='utf8', errors='ignore'), delimiter='\t', quoting=csv.QUOTE_NONE))
    if not rows:
        print('no dump rows', flush=True)
        return
    head = rows[0]
    col = {k: i for i, k in enumerate(head)}
    def g(r, k):
        i = col.get(k)
        return r[i] if i is not None and i < len(r) else ''
    found = {}
    for r in rows[1:]:
        code = g(r, 'code')
        for it in want.get(code, []):
            img = g(r, 'image_url') or g(r, 'image_front_url')
            OFF_INFO[it['bc']] = {'product_name': g(r, 'product_name'), 'product_name_ru': None,
                                  'brands': g(r, 'brands'), 'quantity': g(r, 'quantity')}
            STATS['off'] = STATS.get('off', 0) + 1
            if img:
                found[it['id']] = img.replace('.400.jpg', '.full.jpg').replace('.200.jpg', '.full.jpg')
    print('dump hits', len(OFF_INFO), 'with image', len(found), flush=True)
    cands = {}
    def dl(z):
        u = found[z]
        f = os.path.join(cdir, hashlib.md5(u.encode()).hexdigest()[:12] + '.jpg')
        size = download(u, f)
        bc = next(it['bc'] for it in items if it['id'] == z)
        if size:
            return z, [{'img': u, 'page': 'https://world.openfoodfacts.org/product/%s' % bc,
                        'title': 'Open Food Facts', 'score': 99,
                        'license': 'CC-BY-SA, Open Food Facts contributors',
                        'file': os.path.basename(f), 'size': list(size)}]
        return z, None
    with ThreadPoolExecutor(4) as ex:
        for z, c in ex.map(dl, list(found)):
            if c:
                cands[z] = c
    shown = [it for it in items if cands.get(it['id'])]
    n = draw_sheets(shown, cands, cdir, bdir)
    json.dump({'job': job, 'stats': STATS, 'cands': cands, 'off_info': OFF_INFO,
               'no_candidates': [], 'not_reached': []},
              open(os.path.join(bdir, 'cands.json'), 'w'), ensure_ascii=False, indent=0)
    print('offdump done', job['batch'], len(items), 'with photos', len(shown), 'sheets', n, flush=True)


def main(job):
    if job['mode'] == 'search':
        run_search(job)
    elif job['mode'] == 'off':
        run_off(job)
    elif job['mode'] == 'offdump':
        run_offdump(job)
    elif job['mode'] == 'process':
        run_process(job)
    elif job['mode'] == 'regrade':
        run_regrade(job)
    elif job['mode'] == 'both':
        for j in job['jobs']:
            main(j)


if __name__ == '__main__':
    sys.path.insert(0, os.path.dirname(HERE))
    from tungi_job import JOB
    main(JOB)
