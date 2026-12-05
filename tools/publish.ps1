#Requires -Version 5.1
<#
.SYNOPSIS
    构建并推送到 GitHub，触发自动部署。
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/publish.ps1 -Interactive
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/publish.ps1 -Message "post: 第一篇"
#>
param(
    [Parameter(Position = 0)]
    [string]$Message = '',
    [switch]$Interactive
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Resolve-Git {
    if ($env:GIT_EXE -and (Test-Path $env:GIT_EXE)) { return $env:GIT_EXE }
    $cmd = Get-Command git -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Programs/Git/cmd/git.exe'),
        "$env:ProgramFiles\Git\cmd\git.exe",
        "${env:ProgramFiles(x86)}\Git\cmd\git.exe",
        "$env:USERPROFILE\Desktop\.tools\mingit\cmd\git.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) { return $candidate }
    }
    throw '找不到 git。请安装 Git for Windows，或设置 $env:GIT_EXE 指向 git.exe。'
}

$git = Resolve-Git

& $git remote get-url origin *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[publish] 还没有配置远程仓库 origin。' -ForegroundColor Yellow
    Write-Host '  1. 在 GitHub 上创建空仓库'
    Write-Host '  2. 执行: git remote add origin https://github.com/<用户名>/<仓库名>.git'
    Write-Host '  3. 再运行本脚本'
    exit 1
}

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    throw 'node_modules 不存在，请先运行 npm install --ignore-scripts'
}

Write-Host '[publish] 1/4 生成网站' -ForegroundColor DarkGray
node $hexo clean
if ($LASTEXITCODE -ne 0) { throw 'hexo clean 失败' }
node $hexo generate
if ($LASTEXITCODE -ne 0) { throw 'hexo generate 失败' }

Write-Host '[publish] 2/4 检查改动' -ForegroundColor DarkGray
& $git add -A
if ($LASTEXITCODE -ne 0) { throw 'git add 失败' }

$staged = & $git diff --cached --name-only
if (-not $staged) {
    Write-Host '[publish] 没有新改动，无需发布。' -ForegroundColor Yellow
    exit 0
}
Write-Host ('  将提交 ' + (@($staged).Count) + ' 个文件') -ForegroundColor DarkGray

if ([string]::IsNullOrWhiteSpace($Message)) {
    $default = 'post: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm')
    if ($Interactive) {
        $input = Read-Host "提交说明（回车用默认值: $default）"
        if (-not [string]::IsNullOrWhiteSpace($input)) { $default = $input }
    }
    $Message = $default
}

Write-Host '[publish] 3/4 提交' -ForegroundColor DarkGray
& $git commit -m $Message
if ($LASTEXITCODE -ne 0) { throw 'git commit 失败' }

Write-Host '[publish] 4/4 推送' -ForegroundColor DarkGray
& $git push
if ($LASTEXITCODE -ne 0) {
    Write-Host '[publish] 推送失败。常见原因：未登录、token 失效、网络不通。' -ForegroundColor Red
    throw 'git push 失败'
}

Write-Host ''
Write-Host '[publish] 已推送。GitHub Actions 正在部署，约 1-2 分钟后生效。' -ForegroundColor Green
Write-Host '[publish] 查看进度：仓库页面 → Actions 标签' -ForegroundColor DarkGray
