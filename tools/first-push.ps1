#Requires -Version 5.1
<#
.SYNOPSIS
    首次推送：配置身份与凭据管理器，然后把 main 分支推上 GitHub。
.NOTES
    只需要运行一次。之后用 tools/publish.ps1 即可。
#>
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
Write-Host "[setup] git: $git" -ForegroundColor DarkGray

$hasName = & $git config --get user.name
if (-not $hasName) {
    & $git config --global user.name 'Pkazusa'
}
$hasEmail = & $git config --get user.email
if (-not $hasEmail) {
    & $git config --global user.email 'qreipan@users.noreply.github.com'
}

$helper = & $git config --get credential.helper
if (-not $helper) {
    & $git config --global credential.helper manager
    Write-Host '[setup] 已设置凭据管理器（首次推送会弹窗登录）' -ForegroundColor DarkGray
}

& $git remote get-url origin *> $null
if ($LASTEXITCODE -ne 0) {
    & $git remote add origin 'https://github.com/Qreipan/qreipan.github.io.git'
    Write-Host '[setup] 已添加远程仓库 origin' -ForegroundColor DarkGray
}

Write-Host ''
Write-Host '[setup] 开始推送。若弹出 GitHub 登录窗口，按提示登录并授权。' -ForegroundColor Cyan
Write-Host ''
& $git push -u origin main
if ($LASTEXITCODE -ne 0) {
    Write-Host ''
    Write-Host '[setup] 推送失败。可选排查：' -ForegroundColor Yellow
    Write-Host '  1. 检查网络能否打开 https://github.com'
    Write-Host '  2. 若提示需要密码，改用 Personal Access Token：'
    Write-Host '     GitHub → Settings → Developer settings → Personal access tokens'
    Write-Host '     生成后用户名填 Qreipan，密码位置粘贴 token'
    exit 1
}

Write-Host ''
Write-Host '[setup] 推送成功。' -ForegroundColor Green
Write-Host '[setup] 接下来去 GitHub 仓库 → Settings → Pages → Source 选 GitHub Actions' -ForegroundColor Cyan
