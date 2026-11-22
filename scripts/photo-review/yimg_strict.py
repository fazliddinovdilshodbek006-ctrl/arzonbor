# Yandex rasm qidiruvi: mahalliy brendlar uchun (Chortoq, Hydrolife va h.k.).
# yimg(query, n) -> [(image_url, page_url, title), ...]
# Korzinka/Uzum rasmlari qoida bo'yicha chiqarib tashlanadi.
import re, subprocess, urllib.parse, html, json
UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124 Safari/537.36'
BAN = ('korzinka', 'uzum', 'olcha', '.uz/', 'get-eda', 'wolt', 'express24', 'yandex.uz', 'wildberries', 'ozon.ru', 'avito', 'pinterest', 'instagram', 'facebook', 'tiktok')

def yimg(q, n=12):
    url = 'https://yandex.ru/images/search?text=' + urllib.parse.quote(q)
    h = subprocess.run(['curl', '-sSL', '--max-time', '25', '-A', UA, '-H', 'Accept-Language: ru,uz;q=0.9', url],
                       capture_output=True).stdout.decode('utf8', 'ignore')
    out, seen = [], set()
    # serp-item data (origUrl, snippet title, page url)
    for m in re.finditer(r'data-bem=\'(\{"serp-item".*?)\'', h):
        try:
            d = json.loads(html.unescape(m.group(1)))['serp-item']
            img = d['img_href']; pg = d.get('snippet', {}).get('url', ''); t = d.get('snippet', {}).get('title', '')
        except Exception:
            continue
        if img in seen or any(b in (img + pg).lower() for b in BAN): continue
        seen.add(img); out.append((img, pg, t))
    if not out:
        for m in re.finditer(r'img_url=([^&"]+)', h):
            img = urllib.parse.unquote(m.group(1))
            if img in seen or any(b in img.lower() for b in BAN): continue
            seen.add(img); out.append((img, '', ''))
    return out[:n]

if __name__ == '__main__':
    import sys
    for r in yimg(' '.join(sys.argv[1:])): print(r)
