#Requires -Version 5.1
<#
.SYNOPSIS
    文章分类管理：查看、修改、统计、重命名、清空。
.DESCRIPTION
    直接读写 source/_posts 下文章的 front-matter，不需要启动 Hexo。
    不带参数运行时进入菜单。
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/categories.ps1 -List
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/categories.ps1 -Stats
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools/categories.ps1 -Set "2026-12-05-hello.md" -Categories "技术,随笔"
#>
param(
    [switch]$List,
    [switch]$Stats,
    [string]$Set = '',
    [switch]$Clear,
    [string[]]$Categories = @(),
    [string]$RenameFrom = '',
    [string]$RenameTo = ''
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path (Join-Path $root 'source/_posts'))) {
    throw "找不到 source/_posts，请在博客项目目录内运行。"
}
$postsDir = Join-Path $root 'source/_posts'
$utf8Bom = New-Object System.Text.UTF8Encoding($true)

function Get-PostList {
    $result = @()
    $files = Get-ChildItem $postsDir -Filter *.md -File -ErrorAction SilentlyContinue | Sort-Object Name
    foreach ($file in $files) {
        $lines = ([IO.File]::ReadAllText($file.FullName)) -split "`r?`n"
        $title = ''
        $date = ''
        $cats = New-Object System.Collections.ArrayList

        if ($lines.Count -gt 2 -and $lines[0].Trim() -eq '---') {
            $end = 1
            while ($end -lt $lines.Count -and $lines[$end].Trim() -ne '---') { $end++ }

            for ($i = 1; $i -lt $end; $i++) {
                $line = $lines[$i]
                if ($line -match '^title:\s*(.*)$') {
                    $title = $Matches[1].Trim().Trim("'", '"')
                } elseif ($line -match '^date:\s*(.*)$') {
                    $date = $Matches[1].Trim()
                } elseif ($line -match '^categories:\s*(.*)$') {
                    $inline = $Matches[1].Trim()
                    if ($inline -ne '' -and $inline -ne '[]') {
                        if ($inline.StartsWith('[')) {
                            $inline = $inline.Trim('[', ']')
                            foreach ($part in ($inline -split ',')) {
                                $v = $part.Trim().Trim("'", '"')
                                if ($v) { [void]$cats.Add($v) }
                            }
                        } else {
                            [void]$cats.Add($inline.Trim("'", '"'))
                        }
                    } else {
                        $j = $i + 1
                        while ($j -lt $end -and $lines[$j] -match '^\s+-\s*(.+)$') {
                            $v = $Matches[1].Trim().Trim("'", '"')
                            if ($v) { [void]$cats.Add($v) }
                            $j++
                        }
                    }
                }
            }
        }

        $result += [pscustomobject]@{
            File       = $file.Name
            Title      = if ($title) { $title } else { $file.BaseName }
            Date       = $date
            Categories = $cats
        }
    }
    return $result
}

function Set-PostCategories {
    param([string]$FileName, [string[]]$Names)

    $path = Join-Path $postsDir $FileName
    if (-not (Test-Path $path)) { throw "找不到文件: $FileName" }

    $raw = [IO.File]::ReadAllText($path)
    $newline = if ($raw -match "`r`n") { "`r`n" } else { "`n" }
    $lines = New-Object System.Collections.ArrayList
    foreach ($l in ($raw -split "`r?`n")) { [void]$lines.Add($l) }

    if ($lines.Count -lt 3 -or $lines[0].Trim() -ne '---') {
        throw "$FileName 没有合法的 front-matter（开头必须是 ---）"
    }

    $end = 1
    while ($end -lt $lines.Count -and $lines[$end].Trim() -ne '---') { $end++ }
    if ($end -ge $lines.Count) { throw "$FileName 的 front-matter 没有结束标记 ---" }

    $clean = @()
    foreach ($n in $Names) {
        foreach ($part in ("$n" -split ',')) {
            $v = $part.Trim()
            if ($v) { $clean += $v }
        }
    }

    $block = New-Object System.Collections.ArrayList
    if ($clean.Count -eq 0) {
        [void]$block.Add('categories: []')
    } else {
        [void]$block.Add('categories:')
        foreach ($c in $clean) { [void]$block.Add("  - $c") }
    }

    $catIndex = -1
    for ($i = 1; $i -lt $end; $i++) {
        if ($lines[$i] -match '^categories:') { $catIndex = $i; break }
    }

    if ($catIndex -ge 0) {
        $removeTo = $catIndex
        if ($lines[$catIndex] -match '^categories:\s*$') {
            $j = $catIndex + 1
            while ($j -lt $end -and $lines[$j] -match '^\s+-\s*.+$') { $j++ }
            $removeTo = $j - 1
        }
        $lines.RemoveRange($catIndex, $removeTo - $catIndex + 1)
        $lines.InsertRange($catIndex, $block)
    } else {
        $lines.InsertRange($end, $block)
    }

    $text = ($lines -join $newline)
    [IO.File]::WriteAllText($path, $text, $utf8Bom)
}

function Show-List {
    $posts = Get-PostList
    if ($posts.Count -eq 0) {
        Write-Host '还没有文章。' -ForegroundColor Yellow
        return
    }
    $i = 0
    foreach ($p in $posts) {
        $i++
        $cats = if ($p.Categories.Count -gt 0) { $p.Categories -join ' / ' } else { '（未分类）' }
        Write-Host ("[{0}] {1}" -f $i, $p.Title)
        Write-Host ("    文件: {0}" -f $p.File) -ForegroundColor DarkGray
        Write-Host ("    日期: {0}    分类: {1}" -f $p.Date, $cats) -ForegroundColor DarkGray
    }
}

function Show-Stats {
    $posts = Get-PostList
    if ($posts.Count -eq 0) { Write-Host '还没有文章。' -ForegroundColor Yellow; return }
    $map = @{}
    foreach ($p in $posts) {
        if ($p.Categories.Count -eq 0) {
            $map['（未分类）'] = 1 + [int]$map['（未分类）']
        } else {
            foreach ($c in $p.Categories) { $map[$c] = 1 + [int]$map[$c] }
        }
    }
    Write-Host ("共 {0} 篇文章，{1} 个分类" -f $posts.Count, $map.Count) -ForegroundColor Cyan
    $map.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object {
        Write-Host ("  {0,-16} {1} 篇" -f $_.Key, $_.Value)
    }
}

function Invoke-Menu {
    while ($true) {
        Write-Host ''
        Write-Host '===== 文章分类管理 =====' -ForegroundColor Cyan
        Write-Host ' 1  查看文章与分类'
        Write-Host ' 2  修改某篇文章的分类'
        Write-Host ' 3  分类统计'
        Write-Host ' 4  重命名分类（批量）'
        Write-Host ' 5  清空某个分类（从所有文章移除）'
        Write-Host ' 0  退出'
        $choice = Read-Host '选择'
        switch ($choice) {
            '1' { Show-List }
            '2' {
                $posts = @(Get-PostList)
                if ($posts.Count -eq 0) { Write-Host '还没有文章。' -ForegroundColor Yellow; break }
                Show-List
                $pick = Read-Host '输入文章序号'
                $idx = 0
                if (-not [int]::TryParse($pick, [ref]$idx)) { Write-Host '序号无效'; break }
                if ($idx -lt 1 -or $idx -gt $posts.Count) { Write-Host '序号超出范围'; break }
                $p = $posts[$idx - 1]
                Write-Host ("当前分类: {0}" -f (($p.Categories -join ' / '))) -ForegroundColor DarkGray
                $input = Read-Host '输入新分类，多个用逗号分隔；直接回车表示清空'
                $cats = @()
                if ($input.Trim()) { $cats = $input -split ',' }
                Set-PostCategories -FileName $p.File -Names $cats
                Write-Host '已更新。' -ForegroundColor Green
            }
            '3' { Show-Stats }
            '4' {
                $from = Read-Host '要重命名的旧分类'
                $to = Read-Host '新的分类名（留空表示删除该分类）'
                $changed = 0
                foreach ($p in @(Get-PostList)) {
                    if ($p.Categories -contains $from) {
                        $new = @()
                        foreach ($c in $p.Categories) {
                            if ($c -eq $from) { if ($to.Trim()) { $new += $to.Trim() } } else { $new += $c }
                        }
                        Set-PostCategories -FileName $p.File -Names $new
                        $changed++
                    }
                }
                Write-Host ("已更新 {0} 篇文章。" -f $changed) -ForegroundColor Green
            }
            '5' {
                $name = Read-Host '要清空的分类名'
                $changed = 0
                foreach ($p in @(Get-PostList)) {
                    if ($p.Categories -contains $name) {
                        $new = @($p.Categories | Where-Object { $_ -ne $name })
                        Set-PostCategories -FileName $p.File -Names $new
                        $changed++
                    }
                }
                Write-Host ("已从 {0} 篇文章中移除。" -f $changed) -ForegroundColor Green
            }
            '0' { return }
            default { Write-Host '请输入 0-5。' -ForegroundColor Yellow }
        }
    }
}

if ($List) { Show-List; return }
if ($Stats) { Show-Stats; return }
if ($RenameFrom) {
    $changed = 0
    foreach ($p in @(Get-PostList)) {
        if ($p.Categories -contains $RenameFrom) {
            $new = @()
            foreach ($c in $p.Categories) {
                if ($c -eq $RenameFrom) { if ($RenameTo.Trim()) { $new += $RenameTo.Trim() } } else { $new += $c }
            }
            Set-PostCategories -FileName $p.File -Names $new
            $changed++
        }
    }
    Write-Host ("已更新 {0} 篇文章。" -f $changed) -ForegroundColor Green
    return
}
if ($Set) {
    Set-PostCategories -FileName $Set -Names $Categories
    Write-Host ("已更新 {0} 的分类。" -f $Set) -ForegroundColor Green
    return
}

Invoke-Menu
