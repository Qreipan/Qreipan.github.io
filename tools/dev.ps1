#Requires -Version 5.1
<#
.SYNOPSIS
    Start the local Hexo preview server and open the browser.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/dev.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/dev.ps1 -Port 4100 -NoBrowser
#>
param(
    [int]$Port = 4000,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    Write-Host '[dev] node_modules 不存在，正在安装依赖...' -ForegroundColor Yellow
    npm install --ignore-scripts --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) {
        throw 'npm install 失败'
    }
}

# 站点根路径由 _config.yml 的 url 决定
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

$url = "http://localhost:$Port$basePath"
Write-Host "[dev] 预览地址: $url" -ForegroundColor Green
Write-Host '[dev] 关闭这个窗口或按 Ctrl+C 停止预览' -ForegroundColor DarkGray

if (-not $NoBrowser) {
    Start-Process $url
}

node $hexo server -p $Port
