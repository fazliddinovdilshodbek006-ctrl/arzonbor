import sys,re,subprocess,html,json
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124 Safari/537.36'
def get(url):
    r=subprocess.run(['curl','-sSL','--max-time','25','-A',UA,'-H','Accept-Language: ru,en;q=0.8',url],capture_output=True)
    return r.stdout.decode('utf8','ignore')
for url in sys.argv[1:]:
    h=get(url)
    imgs=[]
    for m in re.finditer(r'<meta[^>]+(?:property|name)=["\'](?:og:image|twitter:image)(?::src)?["\'][^>]*>',h):
        c=re.search(r'content=["\']([^"\']+)',m.group(0))
        if c: imgs.append(html.unescape(c.group(1)))
    for m in re.finditer(r'"image"\s*:\s*(\[[^\]]*\]|"[^"]+")',h):
        try:
            v=json.loads(m.group(1)); imgs += v if isinstance(v,list) else [v]
        except Exception: pass
    print('==',url,len(h)); 
    seen=set()
    for i in imgs:
        if isinstance(i,str) and i not in seen: seen.add(i); print('  ',i)
