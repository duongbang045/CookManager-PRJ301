param([switch]$Run)
$ErrorActionPreference='Stop'
$javaBin=Split-Path (Get-Command javac.exe -ErrorAction Stop).Source
$env:JAVA_HOME=Split-Path $javaBin
$ant=Join-Path $env:LOCALAPPDATA 'Programs\Apache NetBeans 32\netbeans\extide\ant\bin\ant.bat'
if(!(Test-Path $ant)){$ant=Join-Path $env:LOCALAPPDATA 'Programs\Apache NetBeans 17\netbeans\extide\ant\bin\ant.bat'}
$tomcat=Join-Path $env:LOCALAPPDATA 'Programs\Apache Tomcat\apache-tomcat-10.1.62'
$base=Join-Path $env:LOCALAPPDATA 'BaiTapServlets\tomcat'
Push-Location $PSScriptRoot
try {
    & $ant clean dist
    if($LASTEXITCODE -ne 0){throw 'Build failed.'}
    New-Item -ItemType Directory -Force "$base\webapps","$base\conf","$base\logs","$base\temp","$base\work" | Out-Null
    if(!(Test-Path "$base\conf\server.xml")) {
        Copy-Item "$tomcat\conf\*" "$base\conf" -Recurse -Force
        $config=Get-Content "$base\conf\server.xml" -Raw
        $config=$config -replace '<Server port="[^"]+"','<Server port="-1"'
        $config=$config.Replace('port="9999"','port="8080"')
        Set-Content "$base\conf\server.xml" $config -Encoding UTF8
    }
    Copy-Item 'dist\ProjectPRJTopic4.war' "$base\webapps\ProjectPRJTopic4.war" -Force
    if($Run -and !(Get-NetTCPConnection -State Listen -LocalPort 8080 -ErrorAction SilentlyContinue)) {
        Start-Process -FilePath "$javaBin\java.exe" -ArgumentList @('-Dcatalina.home="'+$tomcat+'"','-Dcatalina.base="'+$base+'"','-Djava.io.tmpdir="'+"$base\temp"+'"','-cp',('"'+"$tomcat\bin\bootstrap.jar;$tomcat\bin\tomcat-juli.jar"+'"'),'org.apache.catalina.startup.Bootstrap','start') -WindowStyle Hidden -RedirectStandardOutput "$base\logs\console.log" -RedirectStandardError "$base\logs\error.log"
    }
}finally{Pop-Location}
Write-Host 'Built and deployed. Open http://localhost:8080/ProjectPRJTopic4/homepage after Tomcat reloads the application.'
