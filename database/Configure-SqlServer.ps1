# Run once in PowerShell as Administrator. SQL Server restarts to apply TCP/auth settings.
$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open PowerShell as Administrator, then run this script again.'
}
$projectPath = Split-Path $PSScriptRoot
$sqlcmdPath = 'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE'
$instanceId = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL').MSSQLSERVER
$serverPath = "HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\$instanceId\MSSQLServer"
$tcpPath = "$serverPath\SuperSocketNetLib\Tcp"
$backupPath = Join-Path $PSScriptRoot 'sqlserver-settings-before.json'
if (!(Test-Path $backupPath)) {
    [ordered]@{
        InstanceId = $instanceId
        LoginMode = (Get-ItemProperty $serverPath).LoginMode
        TcpEnabled = (Get-ItemProperty $tcpPath).Enabled
        TcpPort = (Get-ItemProperty "$tcpPath\IPAll").TcpPort
        TcpDynamicPorts = (Get-ItemProperty "$tcpPath\IPAll").TcpDynamicPorts
    } | ConvertTo-Json | Set-Content $backupPath
}
Set-ItemProperty $tcpPath -Name Enabled -Value 1
Set-ItemProperty "$tcpPath\IPAll" -Name TcpPort -Value '1433'
Set-ItemProperty "$tcpPath\IPAll" -Name TcpDynamicPorts -Value ''
Set-ItemProperty $serverPath -Name LoginMode -Value 2
Restart-Service MSSQLSERVER -Force
& $sqlcmdPath -S localhost -E -C -b -f 65001 -i "$PSScriptRoot\CookManager_Full.sql"
if ($LASTEXITCODE -ne 0) { throw 'Database initialization failed.' }
$databasePassword = 'Prj!' + [Guid]::NewGuid().ToString('N') + 'a9'
$sql = @"
USE master;
IF SUSER_ID(N'prj_topic4_app') IS NULL
    CREATE LOGIN prj_topic4_app WITH PASSWORD=N'$databasePassword', CHECK_POLICY=ON;
ELSE
    ALTER LOGIN prj_topic4_app WITH PASSWORD=N'$databasePassword';
USE Project_PRJ301_Topic4;
IF USER_ID(N'prj_topic4_app') IS NULL CREATE USER prj_topic4_app FOR LOGIN prj_topic4_app;
ALTER ROLE db_datareader ADD MEMBER prj_topic4_app;
ALTER ROLE db_datawriter ADD MEMBER prj_topic4_app;
"@
$sql | & $sqlcmdPath -S localhost -E -C -b
if ($LASTEXITCODE -ne 0) { throw 'Application login initialization failed.' }
$propertiesPath = Join-Path $projectPath 'web\WEB-INF\ConnectDB.properties'
if (!(Test-Path "$propertiesPath.backup")) { Copy-Item $propertiesPath "$propertiesPath.backup" }
@"
url=jdbc:sqlserver://localhost:1433;databaseName=Project_PRJ301_Topic4;trustServerCertificate=true;loginTimeout=5
userID=prj_topic4_app
password=$databasePassword
"@ | Set-Content $propertiesPath -Encoding ascii
$antPath = 'C:\Users\he181\AppData\Local\Programs\Apache NetBeans 32\netbeans\extide\ant\bin\ant.bat'
Push-Location $projectPath
try {
    & $antPath clean dist
    if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
    $deployPath = Join-Path $env:LOCALAPPDATA 'BaiTapServlets\tomcat\webapps'
    if (!(Test-Path $deployPath)) { throw 'Tomcat deployment folder is missing.' }
    Copy-Item 'dist\ProjectPRJTopic4.war' $deployPath -Force
} finally { Pop-Location }
Write-Host 'SQL Server configured. Open http://localhost:8080/ProjectPRJTopic4/homepage after Tomcat reloads the WAR.'
