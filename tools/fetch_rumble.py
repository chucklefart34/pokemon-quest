import pathlib, re, time, urllib.request, urllib.parse, zipfile, sys
from html.parser import HTMLParser
BASE="https://models.spriters-resource.com/3ds/pokemonrumbleworld/"
out=pathlib.Path(sys.argv[1]); out.mkdir(parents=True,exist_ok=True)
class Links(HTMLParser):
    def __init__(self,html):
        super().__init__(); self.links=[]; self.feed(html)
    def handle_starttag(self,tag,attrs):
        if tag=="a":
            a=dict(attrs)
            if a.get("href"): self.links.append(a["href"])
def fetch(url):
    req=urllib.request.Request(url,headers={"User-Agent":"QuestUltimate personal asset importer","Referer":BASE})
    with urllib.request.urlopen(req,timeout=45) as r: return r.read()
pages=set()
for href in Links(fetch(BASE).decode("utf-8","replace")).links:
    url=urllib.parse.urljoin(BASE,href)
    if re.search(r"/pokemonrumbleworld/asset/\d+/?$",url): pages.add(url)
if not pages: raise RuntimeError("No asset links discovered")
for page in sorted(pages):
    try:
        html=fetch(page).decode("utf-8","replace")
        match=re.search(r"<title>\s*#(\d{1,4})\b",html,re.I)
        if not match: continue
        dest=out/("%04d.zip"%int(match.group(1)))
        if dest.exists() and zipfile.is_zipfile(dest): continue
        links=[urllib.parse.urljoin(page,h) for h in Links(html).links]
        candidates=[u for u in links if re.search(r"download|\.zip(?:\?|$)",u,re.I)]
        for url in candidates:
            data=fetch(url)
            if data.startswith(b"PK"):
                dest.write_bytes(data); print("Downloaded",dest,flush=True); break
        else: print("No ZIP found",page,flush=True)
    except Exception as e:
        print("Skipped",page,e,flush=True)
    time.sleep(2)
if not list(out.glob("*.zip")): raise RuntimeError("No archives retrieved")
