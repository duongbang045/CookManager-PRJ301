"""End-to-end checks against running Tomcat and SQL Server. Temporary test data is removed."""
import base64
import http.cookiejar
import json
from pathlib import Path
import re
import subprocess
import unittest
import urllib.error
import urllib.parse
import urllib.request
import uuid

ROOT = Path(__file__).resolve().parents[1]
BASE = 'http://localhost:8080/ProjectPRJTopic4'
SQLCMD = r'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE'
OPTIONS = 'SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON; SET ANSI_WARNINGS ON; SET ANSI_PADDING ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF; SET NOCOUNT ON; '

def sql(statement):
    result = subprocess.run([SQLCMD, '-S', 'localhost', '-E', '-C', '-b', '-f', '65001', '-d', 'Project_PRJ301_Topic4', '-h', '-1', '-w', '65535', '-y', '4000', '-Q', OPTIONS + statement], capture_output=True)
    if result.returncode:
        raise RuntimeError(result.stderr.decode(errors='replace') + result.stdout.decode(errors='replace'))
    return result.stdout.decode('utf-8', errors='replace').strip()

def rows(statement):
    return json.loads(sql(statement + ' FOR JSON PATH') or '[]')

class Client:
    def __init__(self):
        self.jar = http.cookiejar.CookieJar()
        self.opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar))
        self.csrf = None
    def request(self, path, fields=None, photo=None, use_csrf=True):
        headers = {}
        data = None
        if fields is not None:
            fields = dict(fields)
            if use_csrf and self.csrf:
                fields['csrf'] = self.csrf
            if photo is None:
                data = urllib.parse.urlencode(fields).encode()
            else:
                boundary = 'CookManager' + uuid.uuid4().hex
                parts = []
                for k, v in fields.items():
                    parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
                parts += [f'--{boundary}\r\nContent-Disposition: form-data; name="photo"; filename="photo.jpg"\r\nContent-Type: image/jpeg\r\n\r\n'.encode(), photo, f'\r\n--{boundary}--\r\n'.encode()]
                data = b''.join(parts)
                headers['Content-Type'] = 'multipart/form-data; boundary=' + boundary
        req = urllib.request.Request(BASE + path, data, headers)
        try:
            response = self.opener.open(req, timeout=30)
        except urllib.error.HTTPError as error:
            response = error
        raw = response.read()
        body = raw.decode('utf-8', errors='replace')
        token = re.search(r'name="csrf"\s+value="([^"]+)"', body)
        if token:
            self.csrf = token.group(1)
        return response.status, body, response.url, raw
    def login(self, email, password='Demo@12345'):
        self.request('/login')
        return self.request('/login', {'email': email, 'password': password})

class AppTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.suffix = uuid.uuid4().hex[:10]
        cls.email = 'qa-' + cls.suffix + '@example.com'
        cls.title = 'QA recipe ' + cls.suffix
        cls.category = 'QA category ' + cls.suffix
        cls.actor = None
        cls.recipe = None
        cls.media = None
        cls.report_id = None
        cls.temporary_category_id = None
        cls.admin = Client()
        status, _, url, _ = cls.admin.login('admin@example.com')
        if status != 200 or not url.endswith('/manage'):
            raise RuntimeError('Admin login failed')
        cls.user = Client()
        cls.user.request('/register')
        status, _, url, _ = cls.user.request('/register', {'username': 'QA ' + cls.suffix, 'email': cls.email, 'password': 'Demo@12345'})
        if status != 200 or not url.endswith('/login'):
            raise RuntimeError('Register failed')
        cls.user.login(cls.email)
        cls.actor = rows(f"SELECT accountId FROM Accounts WHERE email='{cls.email}'")[0]['accountId']
        cls.category_id = rows('SELECT TOP 1 categoryId FROM Categories ORDER BY categoryId')[0]['categoryId']
        cls.values = dict(title=cls.title, description='Complete QA recipe description', ingredients='200 g rice$400 ml water', steps='Wash rice$Cook until done', difficulty='Dễ', cookingTime='25', servings='2', categoryId=str(cls.category_id), image='recipes/53167.jpg', videoUrl='')
    @classmethod
    def tearDownClass(cls):
        if cls.actor:
            actor=cls.actor
            sql(f"DELETE Reports WHERE accountId='{actor}' OR recipeId IN(SELECT recipeId FROM Recipes WHERE accountId='{actor}') OR commentId IN(SELECT commentId FROM Comments WHERE accountId='{actor}'); UPDATE Comments SET parentCommentId=NULL WHERE recipeId IN(SELECT recipeId FROM Recipes WHERE accountId='{actor}'); DELETE Likes WHERE accountId='{actor}'; DELETE Favorites WHERE accountId='{actor}'; DELETE Comments WHERE accountId='{actor}'; DELETE Recipes WHERE accountId='{actor}'; DELETE UserProfiles WHERE accountId='{actor}'; DELETE Accounts WHERE accountId='{actor}'; DELETE Categories WHERE categoryName LIKE N'QA category {cls.suffix}%'; DELETE AuditLogs WHERE actorId='{actor}' OR target='account:{actor}' OR target LIKE N'category:QA category {cls.suffix}%'" + (f" OR target='recipe:{cls.recipe}'" if cls.recipe else '') + ';')
        if cls.media:
            path = Path.home() / 'AppData/Local/CookManager/uploads' / cls.media.rsplit('/', 1)[-1]
            path.unlink(missing_ok=True)
        if cls.report_id:
            sql(f"DELETE AuditLogs WHERE target='report:{cls.report_id}' AND detail=N'QA handled'")
        if cls.temporary_category_id:
            sql(f"DELETE AuditLogs WHERE target='category:{cls.temporary_category_id}' AND action='categoryDelete'")
    def test_01_public_pages_and_admin_permissions(self):
        guest=Client()
        for path in ['/homepage','/discover','/listRecipe','/login','/register','/recipedetail?id=1']:
            with self.subTest(path=path): self.assertEqual(200,guest.request(path)[0])
        self.assertEqual(403,guest.request('/manage')[0])
        self.assertEqual(403,self.user.request('/manage')[0])
        self.assertEqual(404,guest.request('/views/Admin/AdminPage.jsp')[0])
        self.assertEqual(200,self.admin.request('/manage')[0])
        self.assertNotIn('pbkdf2$',self.admin.request('/manage')[1])
    def test_02_csrf_and_password_storage(self):
        self.assertEqual(403,self.user.request('/my-recipes',{'id':'1','action':'hide'},use_csrf=False)[0])
        self.assertTrue(rows(f"SELECT password FROM Accounts WHERE accountId='{self.actor}'")[0]['password'].startswith('pbkdf2$210000$'))
        self.assertEqual(0,rows("SELECT COUNT(*) n FROM Accounts WHERE password NOT LIKE 'pbkdf2$%'")[0]['n'])
    def test_03_ownership_and_invalid_input(self):
        self.assertEqual(403,self.user.request('/recipe-form?id=1')[0])
        self.assertEqual(403,self.user.request('/my-recipes',{'id':'1','action':'hide'})[0])
        self.assertEqual(403,self.user.request('/recipe-form',dict(self.values,recipeId='1'))[0])
        self.assertEqual(400,self.user.request('/recipe-form',dict(self.values,cookingTime='-1'))[0])
        self.assertEqual(400,self.user.request('/recipe-form',dict(self.values,title='<script>alert(1)</script>'))[0])
        self.assertEqual(400,self.user.request('/recipe-form',self.values,photo=b'not an image')[0])
    def test_04_publication_upload_and_moderation(self):
        photo=(ROOT/'web/images/recipes/53167.jpg').read_bytes()
        self.assertEqual(200,self.user.request('/recipe-form',self.values,photo=photo)[0])
        record=rows(f"SELECT recipeId,moderationStatus,image FROM Recipes WHERE accountId='{self.actor}' AND title=N'{self.title}'")[0]
        type(self).recipe=record['recipeId'];type(self).media=record['image']
        self.assertEqual('PENDING',record['moderationStatus'])
        self.assertEqual(404,Client().request('/recipedetail?id='+str(self.recipe))[0])
        self.assertEqual(200,self.user.request('/recipedetail?id='+str(self.recipe))[0])
        media=Client().request(self.media.removeprefix('/ProjectPRJTopic4'))
        self.assertEqual(200,media[0]);self.assertTrue(media[3].startswith(b'\x89PNG'))
        for status in ['REJECTED','APPROVED','HIDDEN','APPROVED']:
            self.admin.request('/manage',{'action':'moderate','id':self.recipe,'status':status,'note':'QA moderation'})
            expected=200 if status=='APPROVED' else 404
            self.assertEqual(expected,Client().request('/recipedetail?id='+str(self.recipe))[0])
        self.assertEqual('APPROVED',rows(f'SELECT moderationStatus FROM Recipes WHERE recipeId={self.recipe}')[0]['moderationStatus'])
    def test_05_ratings_favorites_reports(self):
        self.assertIsNotNone(self.recipe)
        for _ in range(2):self.user.request('/comments',{'id':self.recipe,'content':'QA rating','rating':'5','action':'add'})
        self.assertEqual(1,rows(f"SELECT COUNT(*) n FROM Comments WHERE accountId='{self.actor}' AND recipeId={self.recipe} AND rating IS NOT NULL")[0]['n'])
        self.user.request('/recipedetail',{'id':self.recipe,'op':'favorite'})
        self.assertEqual(1,rows(f"SELECT COUNT(*) n FROM Favorites WHERE accountId='{self.actor}' AND recipeId={self.recipe}")[0]['n'])
        self.user.request('/recipedetail',{'id':self.recipe,'op':'like'})
        self.assertEqual(1,rows(f'SELECT likeCount FROM Recipes WHERE recipeId={self.recipe}')[0]['likeCount'])
        for _ in range(2):self.user.request('/report',{'recipeId':self.recipe,'reason':'QA report for moderation'})
        reports=rows(f"SELECT reportId FROM Reports WHERE accountId='{self.actor}' AND recipeId={self.recipe}")
        self.assertEqual(1,len(reports))
        type(self).report_id=reports[0]['reportId']
        self.admin.request('/manage',{'action':'resolveReport','id':reports[0]['reportId'],'status':'RESOLVED','note':'QA handled'})
        self.assertEqual('RESOLVED',rows(f"SELECT status FROM Reports WHERE reportId={reports[0]['reportId']}")[0]['status'])
    def test_06_categories_and_admin_self_protection(self):
        self.admin.request('/manage',{'action':'categorySave','name':self.category})
        self.admin.request('/manage',{'action':'categorySave','name':self.category})
        records=rows(f"SELECT categoryId FROM Categories WHERE categoryName=N'{self.category}'")
        self.assertEqual(1,len(records))
        type(self).temporary_category_id=records[0]['categoryId']
        self.admin.request('/manage',{'action':'categorySave','id':records[0]['categoryId'],'name':self.category+' renamed'})
        self.admin.request('/manage',{'action':'categoryDelete','id':records[0]['categoryId']})
        self.assertEqual(0,rows(f"SELECT COUNT(*) n FROM Categories WHERE categoryId={records[0]['categoryId']}")[0]['n'])
        self.admin.request('/manage',{'action':'categoryDelete','id':self.category_id})
        self.assertEqual(1,rows(f'SELECT COUNT(*) n FROM Categories WHERE categoryId={self.category_id}')[0]['n'])
        self.admin.request('/manage',{'action':'accountSave','id':'ADMIN001','username':'admin','email':'admin@example.com','roleId':'2','enabled':'0','password':''})
        admin=rows("SELECT roleId,isEnabled FROM Accounts WHERE accountId='ADMIN001'")[0]
        self.assertEqual(1,admin['roleId']);self.assertTrue(admin['isEnabled'])
    def test_07_profile_and_password_change(self):
        self.assertEqual(200,self.user.request('/profile',{'username':'QA '+self.suffix,'displayName':'QA Display','email':self.email,'bio':'Profile test','currentPassword':'Demo@12345','newPassword':'NewDemo@12345'})[0])
        check=Client();self.assertTrue(check.login(self.email,'NewDemo@12345')[2].endswith('/homepage'))
        self.assertTrue(Client().login(self.email,'Demo@12345')[2].endswith('/login'))
        self.assertIn('QA Display',self.user.request('/profile')[1])
    def test_08_search_and_locked_account(self):
        status,body,_,_=Client().request('/discover?ingredients='+urllib.parse.quote('gà,cà chua')+'&maxTime=60')
        self.assertEqual(200,status);self.assertIn('Cà ri gà Handi',body)
        self.assertEqual(400,Client().request('/discover?maxTime=-5')[0])
        self.assertTrue(Client().login('locked@example.com')[2].endswith('/login'))
        self.assertEqual(1,rows(f"SELECT COUNT(*) n FROM AuditLogs WHERE actorId='{self.actor}'")[0]['n'])
    def test_09_session_lock_and_logout(self):
        self.admin.request('/manage',{'action':'accountSave','id':self.actor,'username':'QA '+self.suffix,'email':self.email,'roleId':'2','enabled':'0','password':''})
        self.assertTrue(self.user.request('/profile')[2].endswith('/login'))
        client=Client();client.login('minh@example.com')
        self.assertTrue(client.request('/logout',{})[2].endswith('/login'))
        self.assertTrue(client.request('/profile')[2].endswith('/login'))

if __name__=='__main__':
    unittest.main(verbosity=2)
