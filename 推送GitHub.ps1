# 一键推送到 GitHub
# 用法：右键「使用 PowerShell 运行」，或在本文件夹里执行 .\推送GitHub.ps1 https://github.com/你的账号/ai-pipeline.git

param([string]$Repo)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$git = 'C:\zzx软件\浏览器下载\git\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }

if (-not $Repo) {
    $Repo = Read-Host "请输入 GitHub 仓库地址（形如 https://github.com/你的账号/ai-pipeline.git）"
}
if (-not $Repo) { Write-Host "没填地址，退出。" -ForegroundColor Yellow; exit 1 }

Write-Host "`n[1/3] 检查本地仓库..." -ForegroundColor Cyan
& $git rev-parse --is-inside-work-tree | Out-Null
$branch = (& $git branch --show-current).Trim()
if (-not $branch) { $branch = 'main' }

Write-Host "[2/3] 设置远程地址..." -ForegroundColor Cyan
$existing = (& $git remote) 2>$null
if ($existing -contains 'origin') {
    & $git remote set-url origin $Repo
} else {
    & $git remote add origin $Repo
}
& $git remote -v

Write-Host "[3/3] 推送中（第一次会弹出浏览器让你登录 GitHub，登录完自动继续）..." -ForegroundColor Cyan
& $git push -u origin $branch

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✅ 推送成功：$Repo" -ForegroundColor Green
    Write-Host "接下来三个工具都连这一个仓库就行。" -ForegroundColor Green
} else {
    Write-Host "`n❌ 推送失败。常见原因：仓库还没在 GitHub 上创建 / 地址填错 / 没登录。" -ForegroundColor Red
}
