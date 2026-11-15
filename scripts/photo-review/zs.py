import re,subprocess,urllib.parse,sys,json,html
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/124'
def zs(q,n=6):
    url='https://zakaz.ua/ru/search/?q='+urllib.parse.quote(q)
    h=subprocess.run(['curl','-sSL','--max-time','30','-A',UA,url],capture_output=True).stdout.decode('utf8','ignore')
    out=[]
    for m in re.finditer(r'<a title="([^"]+)" href="(/ru/products/[^"]+)">.*?src="(https://img\d\.zakaz\.ua/[^"]+)"',h,re.S):
        out.append((html.unescape(m.group(1)),'https://zakaz.ua'+m.group(2),m.group(3)))
        if len(out)>=n: break
    return out
if __name__=='__main__':
    qs=json.load(open(sys.argv[1])); res={}
    for k,q in qs.items():
        res[k]=zs(q); print(k,q,len(res[k]))
        for r in res[k]: print('   ',r[0])
    json.dump(res,open(sys.argv[2],'w'),ensure_ascii=False)
