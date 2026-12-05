#Requires -Version 5.1
<#
.SYNOPSIS
    新建一篇文章，并自动用编辑器打开。
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/new-post.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/new-post.ps1 -Title "我的第一篇"
#>
param(
    [Parameter(Position = 0)]
    [string]$Title = ''
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if ([string]::IsNullOrWhiteSpace($Title)) {
    $Title = Read-Host '请输入文章标题（回车确认）'
}
if ([string]::IsNullOrWhiteSpace($Title)) {
    Write-Host '[new] 标题不能为空，已取消。' -ForegroundColor Yellow
    exit 1
}

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    throw 'node_modules 不存在，请先运行 npm install --ignore-scripts'
}

$postsDir = Join-Path $root 'source/_posts'
$before = @{}
Get-ChildItem $postsDir -Filter *.md -File -ErrorAction SilentlyContinue | ForEach-Object { $before[$_.FullName] = $true }

node $hexo new post $Title
if ($LASTEXITCODE -ne 0) {
    throw 'hexo new 失败'
}

$created = Get-ChildItem $postsDir -Filter *.md -File |
    Where-Object { -not $before.ContainsKey($_.FullName) } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $created) {
    Write-Host '[new] 文章已创建，请到 source/_posts/ 查看。' -ForegroundColor Yellow
    exit 0
}

Write-Host ("[new] 已创建: {0}" -f $created.FullName) -ForegroundColor Green

# 优先用 VSCode 打开，没有就用记事本
$code = Get-Command code -ErrorAction SilentlyContinue
if ($code) {
    Start-Process $code.Source -ArgumentList "`"$($created.FullName)`""
} else {
    Start-Process notepad.exe -ArgumentList "`"$($created.FullName)`""
}
