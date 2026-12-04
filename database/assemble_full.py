from pathlib import Path
import hashlib,base64,secrets
p=Path('database/Project_PRJ301_Topic4.sql');t=p.read_text(encoding='utf-8-sig')
if "N'Demo@12345'" in t:
 cases=[]
 for actor in ['ADMIN001','USER0001','USER0002']:
  salt=secrets.token_bytes(16);key=hashlib.pbkdf2_hmac('sha256',b'Demo@12345',salt,210000)
  h='pbkdf2$210000$'+base64.b64encode(salt).decode()+'$'+base64.b64encode(key).decode()
  cases.append("WHEN '"+actor+"' THEN N'"+h+"'")
 t=t.replace("N'Demo@12345'",'CASE v.id '+' '.join(cases)+' END')
 p.write_text(t,encoding='utf-8-sig')
# A single SSMS/sqlcmd entry point includes schema, migration, demo recipes and fixtures.
parts=['Project_PRJ301_Topic4.sql','Upgrade_Full.sql','Test_Data.sql']
Path('database/CookManager_Full.sql').write_text('-- CookManager full SQL Server setup. Additive and rerunnable; does not drop the database.\n'+'\n\n'.join(Path('database',name).read_text(encoding='utf-8-sig') for name in parts),encoding='utf-8-sig')
p=Path('database/Configure-SqlServer.ps1');t=p.read_text(encoding='utf-8-sig');t=t.replace('-i "$PSScriptRoot\\Project_PRJ301_Topic4.sql"','-i "$PSScriptRoot\\CookManager_Full.sql"');p.write_text(t,encoding='utf-8-sig')
# Keep the source photo generator consistent with actual category assignment.
p=Path('database/prepare_demo_data.py');t=p.read_text(encoding='utf-8-sig')
t=t.replace("'Phở bò','Gà kho gừng','Món chính'", "'Phở bò','Gà kho gừng','Món nước'").replace("'Súp đậu gà Leblebi','Sữa chua trái cây','Món chay'", "'Súp đậu gà Leblebi','Sữa chua trái cây','Món nước'").replace("'Bún cá hồi','Sinh tố xoài','Món chính'", "'Bún cá hồi','Sinh tố xoài','Món nước'")
t=t.replace('description={quote(description)},ingredients=', 'categoryId=(SELECT categoryId FROM Categories WHERE categoryName={quote(category)}),description={quote(description)},ingredients=')
p.write_text(t,encoding='utf-8')
