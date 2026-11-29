# PDF 작업대 — 윈도우에서 떼기 (install.ps1 이 만든 것만 지워요)
$ErrorActionPreference = 'SilentlyContinue'
$root = Split-Path -Parent $PSScriptRoot
$cu = [Microsoft.Win32.Registry]::CurrentUser
$cu.DeleteSubKeyTree('Software\Classes\*\shell\PdfWorkbenchQuick', $false)
$run = $cu.OpenSubKey('Software\Microsoft\Windows\CurrentVersion\Run', $true)
if ($run) { $run.DeleteValue('PdfWorkbench', $false); $run.Close() }
Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('Programs')) 'PDF 작업대.lnk') -Force
# 숨어서 돌고 있는 서버 끄기
Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object { $_.CommandLine -like '*--background*' -and $_.CommandLine -like "*$(Join-Path $root 'server.js')*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Where-Object { $_.CommandLine -like "*$(Join-Path $root 'windows\hotkey.ps1')*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Remove-Item -LiteralPath (Join-Path $env:LOCALAPPDATA 'PdfWorkbench') -Recurse -Force
Write-Host '우클릭 메뉴, 자동 실행, 시작 메뉴 바로 가기를 지웠어요. 받은 파일과 설정은 그대로예요.' -ForegroundColor Green
