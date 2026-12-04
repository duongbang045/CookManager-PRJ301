import sys
from html.parser import HTMLParser
sys.path.insert(0,'tests')
from test_app import Client
class Forms(HTMLParser):
 def __init__(self):super().__init__();self.depth=0;self.bad=False;self.posts=0;self.csrf=0
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if tag=='form':
   self.bad|=self.depth>0;self.depth+=1
   if a.get('method','').lower()=='post':self.posts+=1
  if tag=='input' and a.get('name')=='csrf':self.csrf+=1
 def handle_endtag(self,tag):
  if tag=='form':self.depth-=1
c=Client();s,b,u,_=c.login('admin@example.com');assert s==200 and u.endswith('/manage'),(s,u)
p=Forms();p.feed(b);assert not p.bad and p.depth==0 and p.posts==p.csrf,(p.bad,p.depth,p.posts,p.csrf)
assert 'admin-sidebar' in b and 'admin.js?v=4' in b
print('Admin HTTP 200; balanced forms; all POST forms include CSRF:',p.posts)
for asset in ['/assets/admin.css?v=3','/assets/admin.js?v=4']:
 assert c.request(asset)[0]==200
print('Admin assets HTTP 200')
for status in ['PENDING','APPROVED','HIDDEN','REJECTED']:
 s,b,_,_=c.request('/manage?status='+status);assert s==200 and 'post-row' in b
print('All four status filters HTTP 200')
user=Client();user.login('minh@example.com');assert user.request('/manage')[0]==403
print('Non-admin access HTTP 403')
