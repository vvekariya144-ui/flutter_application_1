this$ErrorActionPreference = 'Stop'

$mysqlRoot = Join-Path $env:LOCALAPPDATA 'MySQL'
$baseDir = Join-Path $mysqlRoot 'mysql-8.4.11-winx64'
$dataDir = Join-Path $mysqlRoot 'data'
$server = Join-Path $baseDir 'bin\mysqld.exe'
$errorLog = Join-Path $mysqlRoot 'mysql-error.log'

if (-not (Test-Path $server)) {
  throw "MySQL server was not found at $server. Complete the portable MySQL setup first."
}

$listener = Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue
if ($listener) {
  Write-Output 'A service is already listening on port 3306.'
  return
}

$process = Start-Process -FilePath $server -PassThru -WindowStyle Hidden -ArgumentList @(
  "--basedir=$baseDir",
  "--datadir=$dataDir",
  '--port=3306',
  '--bind-address=127.0.0.1',
  '--mysqlx=0',
  "--log-error=$errorLog"
)

$deadline = (Get-Date).AddSeconds(90)
while ((Get-Date) -lt $deadline) {
  if ($process.HasExited) {
    $details = if (Test-Path $errorLog) { Get-Content $errorLog -Tail 30 } else { 'No MySQL error log was created.' }
    throw "MySQL exited during startup. $details"
  }
  if (Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue) {
    Write-Output "MySQL is running on 127.0.0.1:3306 (PID $($process.Id))."
    return
  }
  Start-Sleep -Seconds 1
}

throw "MySQL did not open port 3306 within 90 seconds. See $errorLog."
