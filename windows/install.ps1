# PDF 작업대 — 윈도우에 붙이기 (관리자 권한 필요 없음, 내 계정에만 설치)
#  · 탐색기·바탕화면 파일 우클릭 메뉴에 "빠른 변환 (PDF 작업대)" 추가
#  · 로그인하면 숨어서 켜지고, 파일을 고른 뒤 Ctrl+Alt+Q 를 누르면 마우스 자리에 둥근 메뉴
#  · 시작 메뉴에 "PDF 작업대" 바로 가기
# 실행: powershell -ExecutionPolicy Bypass -File windows\install.ps1 [-Hotkey Ctrl+Alt+Q] [-NoStartup]
param([string]$Hotkey = 'Ctrl+Alt+Q', [switch]$NoStartup)
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$server = Join-Path $root 'server.js'
$icon = Join-Path $PSScriptRoot 'icon.ico'
$node = (Get-Command node -ErrorAction SilentlyContinue).Source
if (-not $node) { Write-Host 'Node.js가 필요해요. https://nodejs.org 에서 LTS를 설치한 뒤 다시 실행하세요.' -ForegroundColor Red; exit 1 }
$major = [int](((& $node --version) -replace '^v', '') -split '\.')[0]
if ($major -lt 18) { Write-Host "Node.js 18 이상이 필요해요 (지금 $major)." -ForegroundColor Red; exit 1 }

# 1) 숨겨서 실행하는 작은 스크립트 (명령 창이 번쩍이지 않게)
$dir = Join-Path $env:LOCALAPPDATA 'PdfWorkbench'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
# 아이콘은 설치 폴더로 복사해서 써요 (앱 폴더 경로에 한글이 있어도 바로 가기가 깨지지 않게)
Copy-Item -LiteralPath $icon -Destination (Join-Path $dir 'icon.ico') -Force
$icon = Join-Path $dir 'icon.ico'
function Write-Vbs($name, $extra) {
  $body = @"
Set sh = CreateObject("WScript.Shell")
cmd = """$node"" ""$server""$extra"
For Each a In WScript.Arguments
  cmd = cmd & " """ & a & """"
Next
sh.Run cmd, 0, False
"@
  Set-Content -LiteralPath (Join-Path $dir $name) -Value $body -Encoding Unicode
}
Write-Vbs 'quick.vbs' ' quick'
Write-Vbs 'server.vbs' " --background --hotkey $Hotkey"
Write-Vbs 'open.vbs' ''

# 2) 우클릭 메뉴 (내 계정만: HKCU\Software\Classes\*\shell)
$exts = 'pdf','png','jpg','jpeg','jfif','webp','gif','bmp','tif','tiff','heic','heif','avif','svg','ico',
        'cr2','cr3','crw','nef','nrw','arw','srf','sr2','dng','raf','orf','rw2','rwl','pef','srw','erf','3fr','fff','iiq','mos','mef','mrw','x3f','kdc','dcr','raw','gpr',
        'csv','tsv','xlsx','xls','ods','json','txt','md','markdown','log','html','htm','xhtml',
        'docx','doc','odt','rtf','hwp','hwpx','pptx','ppt','odp','epub'
$applies = ($exts | ForEach-Object { "System.FileExtension:=`".$_`"" }) -join ' OR '
$cu = [Microsoft.Win32.Registry]::CurrentUser
$k = $cu.CreateSubKey('Software\Classes\*\shell\PdfWorkbenchQuick')
$k.SetValue('MUIVerb', '빠른 변환 (PDF 작업대)')
$k.SetValue('Icon', $icon)
$k.SetValue('AppliesTo', $applies)
$k.SetValue('MultiSelectModel', 'Player')
$c = $k.CreateSubKey('command')
$c.SetValue('', "wscript.exe `"$(Join-Path $dir 'quick.vbs')`" `"%1`"")
$c.Close(); $k.Close()

# 3) 로그인할 때 숨어서 켜기 (단축키 듣기 포함)
$run = $cu.CreateSubKey('Software\Microsoft\Windows\CurrentVersion\Run')
if ($NoStartup) { $run.DeleteValue('PdfWorkbench', $false) }
else { $run.SetValue('PdfWorkbench', "wscript.exe `"$(Join-Path $dir 'server.vbs')`"") }
$run.Close()

# 4) 시작 메뉴 바로 가기
$lnk = Join-Path ([Environment]::GetFolderPath('Programs')) 'PDF 작업대.lnk'
$sh = New-Object -ComObject WScript.Shell
# WSH 바로 가기는 한글 파일 이름을 못 쓰는 PC가 있어서, 영문 이름으로 저장한 뒤 옮겨요
$tmpLnk = Join-Path $dir 'pdfwb-shortcut.lnk'
$s = $sh.CreateShortcut($tmpLnk)
$s.TargetPath = 'wscript.exe'
$s.Arguments = "`"$(Join-Path $dir 'open.vbs')`""
$s.IconLocation = $icon
$s.Description = 'PDF 작업대 (로컬)'
$s.Save()
Move-Item -LiteralPath $tmpLnk -Destination $lnk -Force

# 5) 지금 바로 켜기
Start-Process wscript.exe -ArgumentList "`"$(Join-Path $dir 'server.vbs')`""

Write-Host ''
Write-Host '설치했어요.' -ForegroundColor Green
Write-Host " · 파일 우클릭 → 빠른 변환 (PDF 작업대)   (윈도우 11은 '더 많은 옵션 표시' 안에 있어요. Shift+우클릭이면 바로 보여요)"
Write-Host " · 탐색기·바탕화면에서 파일을 고르고 $Hotkey"
Write-Host " · 시작 메뉴 → PDF 작업대   (또는 http://127.0.0.1:4173)"
Write-Host ' · 지우려면: powershell -ExecutionPolicy Bypass -File windows\uninstall.ps1'
