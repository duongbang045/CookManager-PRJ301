$ErrorActionPreference='Stop'
$sqlcmd='C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE'
$name='CookManager-'+(Get-Date -Format yyyyMMdd-HHmmss)+'.bak'
$query=@"
DECLARE @folder nvarchar(4000)=CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS nvarchar(4000));
IF @folder IS NULL THROW 50000,'Default SQL Server backup directory is unavailable.',1;
DECLARE @file nvarchar(4000)=@folder+N'\$name';
BACKUP DATABASE Project_PRJ301_Topic4 TO DISK=@file WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;
SELECT @file AS BackupFile;
"@
& $sqlcmd -S localhost -E -C -b -Q $query
if($LASTEXITCODE -ne 0){throw 'Database backup failed.'}
