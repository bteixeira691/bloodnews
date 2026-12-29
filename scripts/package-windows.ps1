$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$match = Select-String -Path 'model.blood' -Pattern '^pub const APP_VERSION: str = "([^"]+)"' | Select-Object -First 1
if (-not $match) {
  throw 'package-windows: could not read APP_VERSION from model.blood'
}
$Version = $match.Matches.Groups[1].Value

$Dist = Join-Path $Root 'dist'
$Stage = Join-Path $Dist "bloodnews-${Version}-windows-x86_64"
$Zip = Join-Path $Dist "bloodnews-${Version}-windows-x86_64.zip"

Remove-Item $Stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path (Join-Path $Stage 'assets') -Force | Out-Null

Write-Host "==> Building bloodnews ${Version} (windows-x86_64)"
blood build bloodnews.main -o (Join-Path $Stage 'bloodnews.exe')
if ($LASTEXITCODE -ne 0) {
  throw 'package-windows: blood build failed'
}

& (Join-Path $Stage 'bloodnews.exe') --version
if ($LASTEXITCODE -ne 0) {
  throw 'package-windows: bloodnews.exe --version failed'
}

Copy-Item LICENSE, README.md $Stage
Copy-Item 'assets/icon-256.png' (Join-Path $Stage 'assets/icon-256.png')

Remove-Item $Zip -Force -ErrorAction SilentlyContinue
Compress-Archive -Path (Join-Path $Stage '*') -DestinationPath $Zip
Write-Host "==> Built $Stage"
Write-Host "==> Wrote $Zip"
