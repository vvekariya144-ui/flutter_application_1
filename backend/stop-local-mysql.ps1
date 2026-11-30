$ErrorActionPreference = 'Stop'

$mysqlRoot = Join-Path $env:LOCALAPPDATA 'MySQL'
$admin = Join-Path $mysqlRoot 'mysql-8.4.11-winx64\bin\mysqladmin.exe'
$credentials = Join-Path $mysqlRoot 'local-credentials.txt'

if (-not (Test-Path $admin)) {
  throw "mysqladmin was not found at $admin."
}
if (-not (Test-Path $credentials)) {
  throw "Local MySQL credentials were not found at $credentials."
}

$rootPassword = (Get-Content $credentials | Where-Object { $_ -like 'MYSQL_ROOT_PASSWORD=*' } |
  Select-Object -First 1) -replace '^MYSQL_ROOT_PASSWORD=', ''
if (-not $rootPassword) {
  throw "MYSQL_ROOT_PASSWORD is missing from $credentials."
}

$env:MYSQL_PWD = $rootPassword
try {
  & $admin --protocol=TCP --host=127.0.0.1 --port=3306 --user=root shutdown
  if ($LASTEXITCODE -ne 0) {
    throw 'MySQL did not shut down successfully.'
  }
  Write-Output 'MySQL has stopped.'
} finally {
  Remove-Item Env:\MYSQL_PWD -ErrorAction SilentlyContinue
}
