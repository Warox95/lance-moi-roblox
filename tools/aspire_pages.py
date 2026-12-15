"""Télécharge des pages web en texte brut. Usage : python tools/aspire_pages.py DOSSIER URL [URL...]"""
import sys,re,urllib.request,html
out=sys.argv[1]
for url in sys.argv[2:]:
    try:
        req=urllib.request.Request(url,headers={"User-Agent":"Mozilla/5.0"})
        raw=urllib.request.urlopen(req,timeout=25).read().decode('utf-8','ignore')
        raw=re.sub(r'(?is)<(script|style|nav|header|footer|svg)[^>]*>.*?</\1>',' ',raw)
        t=html.unescape(re.sub(r'<[^>]+>',' ',raw)); t=re.sub(r'\s+',' ',t).strip()
        name=re.sub(r'[^a-z0-9]+','_',url.lower().split('//')[1])[:90]+'.txt'
        open(f"{out}/{name}",'w',encoding='utf-8').write(url+"\n"+t[:40000])
        print(len(t),url)
    except Exception as e: print('ECHEC',url,e)
