# 一键发布：补索引 → 生成 all.md → 提交 → 推送
# 由 发布.bat 调用，不需要手动执行

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot

# 1. 自动把还没写进索引的笔记补进去
$indexPath = Join-Path $root '索引.md'
$exclude = @('先读我.md', '模板.md', '索引.md', 'all.md')
$notes = Get-ChildItem $root -Filter *.md -File |
    Where-Object { $exclude -notcontains $_.Name -and $_.Name -notlike '示例-*' }
$index = Get-Content $indexPath -Raw -Encoding UTF8
$added = @()
foreach ($n in $notes) {
    if ($index -notmatch [regex]::Escape($n.Name)) {
        $title = (Get-Content $n.FullName -TotalCount 1 -Encoding UTF8) -replace '^#\s*', ''
        $added += "- $title → $($n.Name)"
    }
}
if ($added.Count -gt 0) {
    [IO.File]::WriteAllText($indexPath, ($index.TrimEnd() + "`n" + ($added -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
    Write-Host "已自动补进索引 $($added.Count) 条" -ForegroundColor Cyan
}

# 2. 生成 all.md
& (Join-Path $PSScriptRoot '生成全库文件.ps1')

# 3. 提交并推送
$env:Path = "$env:LOCALAPPDATA\MinGit\cmd;" + $env:Path
Set-Location $root
& git add -A
$changes = & git status --porcelain
if (-not $changes) {
    Write-Host "没有改动，不需要提交" -ForegroundColor Yellow
    exit 0
}
& git commit -q -m "更新知识库 $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
& git push 2>&1 | Out-String | Write-Host
if ($LASTEXITCODE -eq 0) {
    Write-Host "已同步到 GitHub，手机上的 AI 现在能看到最新内容" -ForegroundColor Green
} else {
    Write-Host "推送失败：请确认 Clash 还在运行（代理端口 7897）" -ForegroundColor Red
}
