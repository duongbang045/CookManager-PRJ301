"""Read-only regression checks for admin totals, status options and pagination."""
import math
import re
import sys
import urllib.parse
from html.parser import HTMLParser
import test_app

if len(sys.argv)>1:
    test_app.BASE=sys.argv[1].rstrip('/')

class AdminList(HTMLParser):
    def __init__(self,html):
        super().__init__()
        self.post_ids=[]
        self.options=[]
        self.in_filter=False
        self.tiles=[]
        self.tile=None
        self.feed(html)
    def handle_starttag(self,tag,attributes):
        attrs=dict(attributes)
        if tag=='select' and attrs.get('name')=='status' and not self.options:
            self.in_filter=True
        if tag=='option' and self.in_filter:
            self.options.append(attrs.get('value'))
        if tag=='input' and attrs.get('name')=='id' and attrs.get('value','').isdigit():
            # Only post IDs follow the moderate action; inspect actual rendered rows below instead.
            pass
        if tag=='a' and attrs.get('class')=='tile':
            self.tile=[attrs.get('href'), '']
    def handle_data(self,text):
        if self.tile is not None:self.tile[1]+=text
    def handle_endtag(self,tag):
        if tag=='select':self.in_filter=False
        if tag=='a' and self.tile is not None:
            self.tiles.append(self.tile);self.tile=None

client=test_app.Client()
status,html,url,_=client.login('admin@example.com')
assert status==200 and url.endswith('/manage'), (status,url)
records=test_app.rows('SELECT recipeId FROM Recipes ORDER BY createdAt DESC,recipeId DESC')
expected=[r['recipeId'] for r in records]
seen=[]
for page in range(1,max(1,math.ceil(len(expected)/12))+1):
    code,html,_,_=client.request('/manage?page='+str(page))
    assert code==200
    actual=[int(value) for value in re.findall(r'name="action" value="moderate"><input type="hidden" name="id" value="(\d+)"',html)]
    assert actual==expected[(page-1)*12:page*12],(page,actual,expected)
    seen+=actual
assert seen==expected and len(seen)==len(set(seen))
print('PASS: all recipes appear once across pages; counts match SQL Server')
code,html,_,_=client.request('/manage?status=PENDING')
parsed=AdminList(html)
assert parsed.options==['','PENDING','APPROVED','REJECTED','HIDDEN'],parsed.options
total_link=next(link for link,label in parsed.tiles if 'Tổng công thức' in label)
assert total_link=='/ProjectPRJTopic4/manage#posts',total_link
code,html,_,_=client.request(total_link.removeprefix('/ProjectPRJTopic4'))
assert code==200 and f'{len(expected)} công thức' in html
print('PASS: total tile clears previous filters; pending option is valid')
for status in ['PENDING','APPROVED','REJECTED','HIDDEN']:
    code,html,_,_=client.request('/manage?status='+status)
    actual=[int(value) for value in re.findall(r'name="action" value="moderate"><input type="hidden" name="id" value="(\d+)"',html)]
    correct=test_app.rows("SELECT recipeId FROM Recipes WHERE moderationStatus='"+status+"' ORDER BY createdAt DESC,recipeId DESC")
    assert code==200 and actual==[r['recipeId'] for r in correct[:12]]
print('PASS: each status filter matches the database')
for query in ['status=UNKNOWN','page=-5','page=999999999']:
    assert client.request('/manage?'+query)[0]==200
code,html,_,_=client.request('/manage?q=NoSuchRecipeRegression987654321')
assert code==200 and 'Hiển thị 0–0 / 0 công thức' in html
print('PASS: empty results and out-of-range pages handled correctly')
