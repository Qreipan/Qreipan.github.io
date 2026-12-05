#Requires -Version 5.1
<#
.SYNOPSIS
    Create a new post and print its path.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/new-post.ps1 "hello"
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Title
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    throw 'node_modules is missing. Run: npm install --ignore-scripts'
}

$postsDir = Join-Path $root 'source/_posts'
$before = @{}
Get-ChildItem $postsDir -Filter *.md -File -ErrorAction SilentlyContinue | ForEach-Object { $before[$_.FullName] = $true }

node $hexo new post $Title
if ($LASTEXITCODE -ne 0) {
    throw 'hexo new failed'
}

$created = Get-ChildItem $postsDir -Filter *.md -File |
    Where-Object { -not $before.ContainsKey($_.FullName) } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($created) {
    Write-Host ("[new] {0}" -f $created.FullName) -ForegroundColor Green
    Write-Host '[new] edit the file, then run tools/publish.ps1' -ForegroundColor DarkGray
} else {
    Write-Host '[new] post created, check source/_posts/' -ForegroundColor Yellow
}
