#Requires -Version 5.1
<#
.SYNOPSIS
    Build static files into public/.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/build.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/build.ps1 -Clean
#>
param(
    [switch]$Clean
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    throw 'node_modules is missing. Run: npm install --ignore-scripts'
}

if ($Clean) {
    Write-Host '[build] hexo clean' -ForegroundColor DarkGray
    node $hexo clean
    if ($LASTEXITCODE -ne 0) {
        throw 'hexo clean failed'
    }
}

Write-Host '[build] hexo generate' -ForegroundColor DarkGray
node $hexo generate
if ($LASTEXITCODE -ne 0) {
    throw 'hexo generate failed'
}

$count = (Get-ChildItem (Join-Path $root 'public') -Recurse -File | Measure-Object).Count
Write-Host ("[build] done, {0} files in public/" -f $count) -ForegroundColor Green
