import re,base64,io
from PIL import Image
def b64(p):
    b=io.BytesIO(); Image.open(p).convert('RGB').save(b,'WEBP',quality=90); return 'data:image/webp;base64,'+base64.b64encode(b.getvalue()).decode()
def edit(h,idx,img=None,note=None,src=None,status=None):
    arts=list(re.finditer(r'<article.*?</article>',h,re.S)); a=arts[idx]; t=a.group(0)
    if img:
        u=re.findall(r'data:image/[a-z+]+;base64,[A-Za-z0-9+/=]+',t)[-1]; t=t.replace(u,b64(img))
    if note:
        if '<p class="note">' in t: t=re.sub(r'<p class="note">.*?</p>',f'<p class="note">{note}</p>',t,flags=re.S)
        else: t=t.replace('</h3>',f'</h3>\n        <p class="note">{note}</p>',1)
    if src:
        dom=re.sub(r'^https?://(www\.)?','',src).split('/')[0]
        if '<a class="source"' in t: t=re.sub(r'<a class="source" href="[^"]*"([^>]*)>.*?</a>',f'<a class="source" href="{src}"\\1>{dom} &rarr;</a>',t,flags=re.S)
    if status=='check':
        t=re.sub(r'class="card status-[a-z-]+"','class="card status-check"',t,count=1)
        t=re.sub(r'<span class="pill status-[a-z-]+">.*?</span>','<span class="pill status-check">Tekshirib ko\'ring</span>',t,count=1)
    return h[:a.start()]+t+h[a.end():]

import html as _H
SECMAP={'Sut-tuxum mahsulotlari':'cat-SUT_TUXUM','Ichimliklar':'cat-ICHIMLIK','Shirinlik va gazak':'cat-SHIRINLIK_GAZAK','Yorma-don mahsulotlari':'cat-YORMA_DON','Maishiy kimyo':'cat-MAISHIY_KIMYO',"Go'sht va kolbasa":'cat-GOSHT_KOLBASA','Non va pishiriqlar':'cat-NON'}
def card(zid,name,img,note,src,badge='Yangi topildi'):
    dom=re.sub(r'^https?://(www\.)?','',src).split('/')[0]
    return f'''
    <article class="card status-check">
      <div class="thumb"><img src="{b64(img)}" alt="{name}" loading="lazy" /></div>
      <div class="card-body">
        <div class="card-top">
          <span class="pill status-check">Tekshirib ko'ring</span>
          <span class="id-tag">{zid}</span>
        </div>
        <span class="clean-badge alt">{badge}</span>
        <h3 class="name">{name}</h3>
        <p class="note">{note}</p>
        <a class="source" href="{_H.escape(src)}" target="_blank" rel="noreferrer">{dom} &rarr;</a>
      </div>
    </article>'''
def add_to_section(h,sid,c):
    si=h.find(f'id="{sid}"'); gi=h.find('<div class="grid">',si); end=h.find('</section>',gi); ge=h.rfind('</div>',gi,end)
    return h[:ge]+c+'\n      '+h[ge:]
def move_from_nf(h,zid,img,note,src):
    m=re.search(r'\s*<li class="nf-row">\s*<div class="nf-main"><span class="id-tag">'+zid+r'</span><span class="nf-name">(.*?)</span></div>.*?</li>',h,re.S)
    if not m: print('miss',zid); return h
    name=m.group(1); cat=re.findall(r'<h3 class="nf-cat">(.*?)</h3>',h[:m.start()])[-1]
    h=h[:m.start()]+h[m.end():]
    return add_to_section(h,SECMAP[cat],card(zid,name,img,note,src))
def finalize(h):
    h=re.sub(r'<h3 class="nf-cat">[^<]*</h3><ul class="nf-list">\s*</ul>','',h)
    left=len(re.findall(r'<li class="nf-row">',h))
    h=re.sub(r'Topilmagan \d+ ta mahsulot',f'Topilmagan {left} ta mahsulot',h)
    def fix(mm):
        sec=mm.group(0); n=len(re.findall(r'<article class="card',sec)); c=len(re.findall(r'<article class="card status-check',sec))
        return re.sub(r'<span class="category-count">.*?</span>',f'<span class="category-count">{n} ta &middot; {c} tasi tekshirishni kutadi</span>',sec,count=1)
    h=re.sub(r'<section class="category".*?</section>',fix,h,flags=re.S)
    ok=len(re.findall(r'<article class="card status-ok',h)); ch=len(re.findall(r'<article class="card status-check',h)); tot=h.count('<article class="card')
    h=re.sub(r'<h1>\d+ ta mahsulot &mdash;',f'<h1>{tot} ta mahsulot &mdash;',h,count=1)
    h=re.sub(r'(<div class="stat ok"><span class="num">)\d+',rf'\g<1>{ok}',h,count=1)
    h=re.sub(r'(<div class="stat check"><span class="num">)\d+',rf'\g<1>{ch}',h,count=1)
    h=re.sub(r'(<div class="stat missing"><span class="num">)\d+',rf'\g<1>{left}',h,count=1)
    return h,tot,left

import os as _os
def inject_review_ui(h):
    """Tasdiqlash panelini (review_ui.html) sahifa oxiriga qo'yadi; eskisini almashtiradi."""
    ui=open(_os.path.join(_os.path.dirname(__file__),'review_ui.html')).read()
    h=re.sub(r'<!-- review-ui:.*?</script>\s*','',h,flags=re.S)
    i=h.rfind('</body>')
    return (h[:i]+ui+h[i:]) if i>=0 else h+ui
