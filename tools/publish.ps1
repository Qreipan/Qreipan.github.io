#Requires -Version 5.1
<#
.SYNOPSIS
    Build, commit and push. GitHub Actions deploys the result.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/publish.ps1 -Message "post: hello"
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/publish.ps1
#>
param(
    [Parameter(Position = 0)]
    [string]$Message = ''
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
    throw 'git not found. Install Git for Windows, or set $env:GIT_EXE to git.exe.'
}

$git = Resolve-Git

& $git remote get-url origin *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[publish] no git remote "origin" yet.' -ForegroundColor Yellow
    Write-Host '  1. create an empty repo on GitHub'
    Write-Host '  2. run: git remote add origin https://github.com/<user>/<repo>.git'
    Write-Host '  3. run this script again'
    exit 1
}

$hexo = Join-Path $root 'node_modules/hexo/bin/hexo'
if (-not (Test-Path $hexo)) {
    throw 'node_modules is missing. Run: npm install --ignore-scripts'
}

Write-Host '[publish] build' -ForegroundColor DarkGray
node $hexo clean
if ($LASTEXITCODE -ne 0) { throw 'hexo clean failed' }

node $hexo generate
if ($LASTEXITCODE -ne 0) { throw 'hexo generate failed' }

& $git add -A
if ($LASTEXITCODE -ne 0) { throw 'git add failed' }

$staged = & $git diff --cached --name-only
if ($LASTEXITCODE -ne 0) { throw 'git diff failed' }
if (-not $staged) {
    Write-Host '[publish] nothing to commit, working tree clean.' -ForegroundColor Yellow
    exit 0
}

if ([string]::IsNullOrWhiteSpace($Message)) {
    $Message = 'post: update content'
}

& $git commit -m $Message
if ($LASTEXITCODE -ne 0) { throw 'git commit failed' }

Write-Host '[publish] push' -ForegroundColor DarkGray
& $git push
if ($LASTEXITCODE -ne 0) { throw 'git push failed (check credentials and remote)' }

Write-Host '[publish] pushed. GitHub Actions is deploying...' -ForegroundColor Green
Write-Host '[publish] watch the Actions tab of your repository' -ForegroundColor DarkGray
