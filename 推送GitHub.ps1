# 一键推送（双击即可，默认推到固定仓库）
# 说明：本机有个代理会拦 github.com（返回 502），脚本里已自动绕过。

param([string]$Repo = "https://github.com/zzx2921285332-star/AI-liushuixian.git")

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$git = 'C:\zzx软件\浏览器下载\git\Git\cmd\git.exe'
if (-not (Test-Path $git)) { $git = 'git' }

# 关键：清掉代理，否则 github.com 会 502
$env:HTTPS_PROXY = $null
$env:HTTP_PROXY  = $null
$env:https_proxy = $null
$env:http_proxy  = $null
$env:ALL_PROXY   = $null

$branch = (& $git branch --show-current).Trim()
if (-not $branch) { $branch = 'main' }

Write-Host "[1/3] 待提交的改动：" -ForegroundColor Cyan
& $git status --short

Write-Host "`n[2/3] 提交..." -ForegroundColor Cyan
& $git add -A
& $git commit -m ("保存进度 " + (Get-Date -Format "yyyy-MM-dd HH:mm"))

Write-Host "`n[3/3] 推送到 $Repo" -ForegroundColor Cyan
$existing = (& $git remote) 2>$null
if ($existing -contains 'origin') {
    & $git remote set-url origin $Repo
} else {
    & $git remote add origin $Repo
}
& $git push -u origin $branch

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n推送完成" -ForegroundColor Green
} else {
    Write-Host "`n推送失败：检查网络或仓库地址" -ForegroundColor Red
}
Write-Host "`n按任意键关闭..."
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
