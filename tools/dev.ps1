#Requires -Version 5.1
<#
.SYNOPSIS
    Start the local Hexo preview server.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/dev.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/dev.ps1 -Port 4100
#>
param(
    [int]$Port = 4000
)

# Native commands write warnings to stderr; 'Stop' would abort the script on them.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    Write-Host '[dev] node_modules missing, installing dependencies...' -ForegroundColor Yellow
    npm install --ignore-scripts --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) {
        throw 'npm install failed'
    }
}

# The site is served from the path of `url` in _config.yml.
$basePath = '/'
$config = Get-Content (Join-Path $root '_config.yml') -Raw -Encoding utf8
if ($config -match '(?m)^url:\s*(\S+)') {
    try {
        $basePath = ([uri]$Matches[1]).AbsolutePath
    } catch {
        $basePath = '/'
    }
}
if (-not $basePath.EndsWith('/')) {
    $basePath += '/'
}

Write-Host ("[dev] preview: http://localhost:{0}{1}" -f $Port, $basePath) -ForegroundColor Green
Write-Host '[dev] press Ctrl+C to stop' -ForegroundColor DarkGray

node $hexo server -p $Port
