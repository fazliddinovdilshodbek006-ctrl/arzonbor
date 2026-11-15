import re,subprocess,urllib.parse,html
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124 Safari/537.36'
def ms(q,n=10):
    h=subprocess.run(['curl','-sSL','--max-time','30','-A',UA,'https://magnit.tj/search?q='+urllib.parse.quote(q)],capture_output=True).stdout.decode('utf8','ignore')
    out=[]
    for m in re.finditer(r'<a href="(https://magnit\.tj/product/show/\d+)">\s*<div class="productItemTitle">(.*?)</div>.*?<img[^>]+src="([^"]+)"',h,re.S):
        out.append((html.unescape(m.group(2)).strip(),m.group(1),re.sub(r'-\d+x\d+(\.\w+)$',r'-1024x1024\1',m.group(3))))
        if len(out)>=n: break
    return out
if __name__=='__main__':
    import sys
    for r in ms(sys.argv[1]): print(r)
