# Nova Mono 主题安装脚本：把 mono-dark.yaml / mono-light.yaml 放进 Nova 的用户主题目录。
#
#   install.ps1            只复制主题文件
#   install.ps1 -Apply     复制，并把「跟随系统」的深/浅色指向 Mono
#   install.ps1 -Revert    删掉 Mono 主题，注册表改回内置的 dark / light
#
# 主题目录：%APPDATA%\Nova\nova_themes；若设过 HKCU\Software\Nova\RimeUserDir，
# 则用 <RimeUserDir>\nova_themes（和 weasel.dll 里的 NovaTheme.h 保持一致）。

param(
  [switch]$Apply,
  [switch]$Revert
)

$ErrorActionPreference = 'Stop'
$RegKey = 'HKCU:\Software\Nova'
$Here   = Split-Path -Parent $MyInvocation.MyCommand.Path

function Get-ThemeDir {
  $userDir = $null
  if (Test-Path $RegKey) {
    $userDir = (Get-ItemProperty -Path $RegKey -Name 'RimeUserDir' -ErrorAction SilentlyContinue).RimeUserDir
  }
  if ([string]::IsNullOrWhiteSpace($userDir)) {
    $userDir = Join-Path $env:APPDATA 'Nova'
  }
  return Join-Path $userDir 'nova_themes'
}

$dir = Get-ThemeDir
Write-Host "主题目录：$dir"

if ($Revert) {
  foreach ($f in 'mono-dark.yaml','mono-light.yaml') {
    $p = Join-Path $dir $f
    if (Test-Path $p) { Remove-Item $p -Force; Write-Host "已删除 $f" }
  }
  if (-not (Test-Path $RegKey)) { New-Item -Path $RegKey -Force | Out-Null }
  Set-ItemProperty -Path $RegKey -Name 'NovaThemeDark'  -Value 'dark'
  Set-ItemProperty -Path $RegKey -Name 'NovaThemeLight' -Value 'light'
  Write-Host '已改回内置 dark / light。'
  return
}

New-Item -ItemType Directory -Path $dir -Force | Out-Null

foreach ($f in 'mono-dark.yaml','mono-light.yaml') {
  $src = Join-Path $Here $f
  if (-not (Test-Path $src)) { throw "缺少 $f（脚本要和 yaml 放在同一目录）" }
  Copy-Item $src (Join-Path $dir $f) -Force
  Write-Host "已安装 $f"
}

if ($Apply) {
  if (-not (Test-Path $RegKey)) { New-Item -Path $RegKey -Force | Out-Null }
  Set-ItemProperty -Path $RegKey -Name 'NovaThemeDark'  -Value 'mono-dark'
  Set-ItemProperty -Path $RegKey -Name 'NovaThemeLight' -Value 'mono-light'
  Write-Host '「跟随系统」已指向 Mono 深色 / Mono 浅色。'
}

Write-Host ''
Write-Host '下一步：Nova 设置 → 外观 / 主题，选「Mono 深色」或「Mono 浅色」（或直接「跟随系统」）。'
Write-Host '改名/改色不用重启，候选面板一秒内自己重读。'
