# 把整个知识库拼成一个文件 all.md，方便手机上的 AI 一次读完
# 用法：右键「使用 PowerShell 运行」，或在本目录执行 .\生成全库文件.ps1

$root = Split-Path -Parent $PSScriptRoot
$out  = Join-Path $root 'all.md'

$files = Get-ChildItem -Path $root -Recurse -Filter *.md -File |
    Where-Object {
        $_.FullName -notmatch '\\私人\\' -and
        $_.FullName -notmatch '\\工具\\' -and
        $_.Name -ne 'all.md'
    } | Sort-Object FullName

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine('# 我的知识库（全量导出）')
[void]$sb.AppendLine('')
[void]$sb.AppendLine("更新时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm')")
[void]$sb.AppendLine("共 $($files.Count) 篇")

foreach ($f in $files) {
    $rel = $f.FullName.Substring($root.Length + 1)
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("## 文件：$rel")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine((Get-Content $f.FullName -Raw))
}

Set-Content -Path $out -Value $sb.ToString() -Encoding UTF8
$kb = [math]::Round((Get-Item $out).Length / 1KB, 1)
Write-Host "已生成 all.md（$($files.Count) 篇，$kb KB）" -ForegroundColor Green
