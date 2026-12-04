"""Verify graceful DB failure in a separate temporary Tomcat context; leaves SQL running."""
import os
from pathlib import Path
import shutil
import time
import urllib.request
import urllib.error
import uuid
import zipfile

root=Path(__file__).resolve().parents[1]
name='CookManagerFailureQA'+uuid.uuid4().hex[:8]
webapps=Path(os.environ['LOCALAPPDATA'])/'BaiTapServlets/tomcat/webapps'
war=webapps/(name+'.war')
expanded=webapps/name
try:
    with zipfile.ZipFile(root/'dist/ProjectPRJTopic4.war') as source,zipfile.ZipFile(war,'w',zipfile.ZIP_DEFLATED) as target:
        for entry in source.infolist():
            if entry.filename=='META-INF/context.xml':continue
            payload=source.read(entry.filename)
            if entry.filename=='WEB-INF/ConnectDB.properties':
                payload=b'url=jdbc:sqlserver://localhost:1;databaseName=MissingQA;trustServerCertificate=true;loginTimeout=1\nuserID=unused\npassword=unused\n'
            target.writestr(entry,payload)
    deadline=time.monotonic()+45
    while True:
        try:
            response=urllib.request.urlopen('http://localhost:8080/'+name+'/homepage',timeout=10)
        except urllib.error.HTTPError as e:response=e
        if response.status==503:
            body=response.read().decode('utf-8')
            assert 'Không thể hoàn tất yêu cầu' in body
            assert 'java.sql' not in body and 'Stacktrace' not in body and 'password=' not in body
            print('Database outage: HTTP 503 with friendly page, no stack trace or credentials. PASS')
            break
        if time.monotonic()>deadline:raise RuntimeError('Failure test context did not reach expected HTTP 503')
        time.sleep(1)
finally:
    war.unlink(missing_ok=True)
    deadline=time.monotonic()+20
    while expanded.exists() and time.monotonic()<deadline:time.sleep(1)
    if expanded.exists():
        # Verify the exact temporary directory remains inside the intended webapps root.
        assert expanded.resolve().parent==webapps.resolve() and expanded.name.startswith('CookManagerFailureQA')
        shutil.rmtree(expanded)
