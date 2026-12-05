#Requires -Version 5.1
<#
.SYNOPSIS
    首次推送：自动尝试浏览器登录，失败则改用 Token 推送。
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
$remote = 'https://github.com/Qreipan/qreipan.github.io.git'

Write-Host '=== 环境检查 ===' -ForegroundColor Cyan
Write-Host ("用户: {0}  主机: {1}" -f $env:USERNAME, $env:COMPUTERNAME)
Write-Host ("TEMP: {0}" -f $env:TEMP)
$tmp = Join-Path $root '.tmp'
if (-not (Test-Path $tmp)) { New-Item -ItemType Directory -Path $tmp -Force | Out-Null }

# 仓库是否可写（相当于判断 .git 能否更新）
$probe = Join-Path $tmp 'write-probe.txt'
try {
    Set-Content $probe 'ok' -ErrorAction Stop
    Remove-Item $probe -Force -ErrorAction SilentlyContinue
    Write-Host '仓库目录可写: 是' -ForegroundColor Green
} catch {
    Write-Host '仓库目录可写: 否（这会导致推送失败）' -ForegroundColor Red
}

# 身份只写入本仓库，不碰 C:\Users\<你>\.gitconfig
& $git config --local user.name 'Pkazusa' 2>$null
& $git config --local user.email 'qreipan@users.noreply.github.com' 2>$null

# 让 GCM 的临时文件写到仓库内，绕开 Temp 被拒的问题
$env:TMP = $tmp
$env:TEMP = $tmp

Write-Host ''
Write-Host '=== 尝试一：浏览器登录 ===' -ForegroundColor Cyan
Write-Host '如果弹出 GitHub 登录窗口，请登录并授权；没有弹窗就等它报错。'
& $git -c http.sslBackend=openssl -c credential.helper=manager push -u origin main
$pushOk = ($LASTEXITCODE -eq 0)

if (-not $pushOk) {
    Write-Host ''
    Write-Host '=== 尝试二：粘贴 Token ===' -ForegroundColor Cyan
    Write-Host '浏览器打开 https://github.com/settings/personal-access-tokens/new'
    Write-Host '  1. Repository access 选 Only select repositories → qreipan.github.io'
    Write-Host '  2. Permissions → Contents 设为 Read and write'
    Write-Host '  3. 生成后复制 github_pat_ 开头的字符串'
    Write-Host ''
    $sec = Read-Host '把 Token 粘贴到这里（屏幕上不显示），回车确认' -AsSecureString
    if (-not $sec) {
        Write-Host '没有输入 Token，已取消。' -ForegroundColor Yellow
        exit 1
    }
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    $token = $token.Trim()
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

    $askpass = Join-Path $tmp 'askpass.cmd'
    Set-Content -Path $askpass -Value '@echo off' -Encoding ASCII
    Add-Content -Path $askpass -Value 'echo %BLOG_PAT%' -Encoding ASCII

    $env:BLOG_PAT = $token
    $env:GIT_ASKPASS = $askpass
    $env:GIT_TERMINAL_PROMPT = '0'

    & $git -c http.sslBackend=openssl -c credential.helper= push "https://Qreipan@github.com/Qreipan/qreipan.github.io.git" 'main:main'
    $pushOk = ($LASTEXITCODE -eq 0)

    $env:BLOG_PAT = ''
    $env:GIT_ASKPASS = ''
    $token = ''
    Remove-Item $askpass -Force -ErrorAction SilentlyContinue

    if ($pushOk) {
        # 记录上游分支，之后直接 git push 即可
        & $git config --local branch.main.remote 'origin'
        & $git config --local branch.main.merge 'refs/heads/main'
    }
}

Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ''
if ($pushOk) {
    Write-Host '=== 推送成功 ===' -ForegroundColor Green
    Write-Host '下一步：打开 https://github.com/Qreipan/qreipan.github.io'
    Write-Host '  Settings → Pages → Build and deployment → Source 选 GitHub Actions'
    Write-Host '然后用 tools\3-发布上线.cmd 发文章即可。'
} else {
    Write-Host '=== 推送失败 ===' -ForegroundColor Red
    Write-Host '把上面的报错整段截图发给我，我按报错改脚本。'
    exit 1
}
