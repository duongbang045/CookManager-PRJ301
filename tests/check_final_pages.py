import urllib.request,urllib.error,re,json
from pathlib import Path
from html.parser import HTMLParser
base='http://localhost:8080/ProjectPRJTopic4'
class Check(HTMLParser):
 def __init__(self):super().__init__();self.depth=0;self.nested=False;self.images=[]
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if tag=='form':
   if self.depth:self.nested=True
   self.depth+=1
  if tag=='img':self.images.append(a.get('src',''))
 def handle_endtag(self,tag):
  if tag=='form':self.depth=max(0,self.depth-1)
for path in ['/homepage','/discover','/guide','/listRecipe','/recipedetail?id=1']:
 r=urllib.request.urlopen(base+path,timeout=30);body=r.read().decode();p=Check();p.feed(body)
 assert r.status==200 and not p.nested,(path,r.status,p.nested)
 if path=='/homepage':assert '1.2K+' not in body and '1 tỉ' not in body and 'name="search"' in body
 print(path,'HTTP 200, forms valid')
print('Homepage and guide final checks: PASS')
