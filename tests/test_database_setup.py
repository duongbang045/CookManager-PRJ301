from pathlib import Path
import subprocess,uuid
name='CookManager_QA_'+uuid.uuid4().hex[:10]
p=Path('database/CookManager_Full.sql');source=p.read_text(encoding='utf-8-sig').replace('Project_PRJ301_Topic4',name)
qa=Path('database/.qa_setup.sql');qa.write_text(source,encoding='utf-8-sig')
exe=r'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE'
try:
 r=subprocess.run([exe,'-S','localhost','-E','-C','-b','-f','65001','-i',str(qa)],capture_output=True)
 if r.returncode:raise RuntimeError(r.stdout.decode(errors='replace')+r.stderr.decode(errors='replace'))
 print('Fresh database setup: PASS')
 r=subprocess.run([exe,'-S','localhost','-E','-C','-b','-f','65001','-i',str(qa)],capture_output=True)
 if r.returncode:raise RuntimeError(r.stdout.decode(errors='replace')+r.stderr.decode(errors='replace'))
 print('Second setup run: PASS')
 query=f"SET NOCOUNT ON; USE [{name}]; SELECT COUNT(*) accounts FROM Accounts; SELECT COUNT(*) recipes FROM Recipes; SELECT COUNT(*) AS unhashedPasswords FROM Accounts WHERE password NOT LIKE 'pbkdf2$%'; SELECT COUNT(*) incompleteRecipes FROM Recipes WHERE description IS NULL OR ingredients IS NULL OR steps IS NULL OR image IS NULL; DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;"
 r=subprocess.run([exe,'-S','localhost','-E','-C','-b','-W','-Q',query],capture_output=True)
 print(r.stdout.decode(errors='replace'))
finally:
 # Only the exact temporary database created above is removed.
 assert name.startswith('CookManager_QA_') and name[15:].isalnum()
 subprocess.run([exe,'-S','localhost','-E','-C','-b','-Q',f"IF DB_ID('{name}') IS NOT NULL BEGIN ALTER DATABASE [{name}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [{name}]; END"],capture_output=True)
 qa.unlink(missing_ok=True)
