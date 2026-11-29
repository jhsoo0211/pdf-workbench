# CI 전용 — GitHub 윈도우 서버에서 설치·우클릭 메뉴·빠른 변환·단축키·제거를 실제로 해 보고 결과를 표로 남겨요.
# 사람 손이 필요한 것(탐색기에서 메뉴를 눈으로 보기, 진짜 키보드)은 셸 API와 가짜 키 입력으로 최대한 가깝게 확인해요.
# 실행: powershell -NoProfile -ExecutionPolicy Bypass -File windows\ci-check.ps1
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$root = Split-Path -Parent $PSScriptRoot
$base = 'http://127.0.0.1:4173'
$verb = '빠른 변환 (PDF 작업대)'
$results = New-Object System.Collections.ArrayList
function Check([string]$name, [scriptblock]$body, [switch]$Soft) {
  try {
    $msg = ((& $body) | Out-String).Trim() -replace '[\x00-\x1f]+', ' '
    [void]$results.Add([pscustomobject]@{ Name = $name; Ok = $true; Soft = [bool]$Soft; Msg = $msg })
    Write-Host "PASS  $name  $msg"
  } catch {
    $em = $_.Exception.Message -replace '[\x00-\x1f]+', ' '
    [void]$results.Add([pscustomobject]@{ Name = $name; Ok = $false; Soft = [bool]$Soft; Msg = $em })
    Write-Host ("{0}  {1}  — {2}" -f $(if ($Soft) { 'WARN' } else { 'FAIL' }), $name, $em)
  }
}
function Wait-Until([scriptblock]$cond, [int]$sec = 20) {
  $t = [DateTime]::Now.AddSeconds($sec)
  while ([DateTime]::Now -lt $t) { try { $r = & $cond; if ($r) { return $r } } catch {} ; Start-Sleep -Milliseconds 400 }
  return $null
}
function Quick-Sessions { @(Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match 'index\.html\?quick=([0-9a-f]{32})' } | ForEach-Object { if ($_.CommandLine -match 'quick=([0-9a-f]{32})') { [pscustomobject]@{ Id = $Matches[1]; Pid = $_.ProcessId; Name = $_.Name } } }) }

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class CiKeys {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindow(string c, string n);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, uint d, UIntPtr e);
  public static void Click(int x, int y) { SetCursorPos(x, y); mouse_event(2, 0, 0, 0, UIntPtr.Zero); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
  public static void Combo(byte[] mods, byte key) {
    foreach (var m in mods) keybd_event(m, 0, 0, UIntPtr.Zero);
    keybd_event(key, 0, 0, UIntPtr.Zero); keybd_event(key, 0, 2, UIntPtr.Zero);
    for (int i = mods.Length - 1; i >= 0; i--) keybd_event(mods[i], 0, 2, UIntPtr.Zero);
  }
  public static string FgClass() { var sb = new System.Text.StringBuilder(256); GetClassName(GetForegroundWindow(), sb, 256); return sb.ToString(); }
}
'@
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

# ---- 0) 준비: 한글·띄어쓰기 폴더에 샘플 파일
$work = Join-Path ([IO.Path]::GetTempPath()) '샘플 파일'
Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $work | Out-Null
$pdf = Join-Path $work '보고서 a.pdf'
$pdfText = "%PDF-1.4`n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj`n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj`n3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]>>endobj`ntrailer<</Root 1 0 R>>`n%%EOF`n"
[IO.File]::WriteAllText($pdf, $pdfText, (New-Object System.Text.UTF8Encoding($false)))
$png = Join-Path $work '사진 b.png'
$bmp = New-Object System.Drawing.Bitmap 64, 48; $g = [System.Drawing.Graphics]::FromImage($bmp); $g.Clear([System.Drawing.Color]::Tomato); $g.Dispose(); $bmp.Save($png, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
$exe = Join-Path $work 'x.exe'; [IO.File]::WriteAllBytes($exe, [byte[]](0x4D, 0x5A))
Write-Host "앱 폴더: $root"
Write-Host "샘플 폴더: $work"

# ---- 1) 스크립트 문법·BOM (사용자 PC의 Windows PowerShell 5.1 기준)
Check '스크립트 문법 (Windows PowerShell 5.1)' {
  $bad = @(); $n = 0
  foreach ($f in Get-ChildItem -LiteralPath (Join-Path $root 'windows') -Filter *.ps1) {
    $n++
    $errs = $null; [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$errs)
    if ($errs) { $bad += "$($f.Name): $($errs[0].Message)" }
    $b = [IO.File]::ReadAllBytes($f.FullName)
    if (-not ($b.Length -gt 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)) { $bad += "$($f.Name): UTF-8 BOM 없음(한글이 깨져요)" }
  }
  if ($bad) { throw ($bad -join ' / ') }
  "${n}개 파일"
}

# ---- 2) 단축키 스크립트만 따로: C# 컴파일 + RegisterHotKey → READY
Check '단축키 스크립트 단독 실행 (READY)' {
  $out = Join-Path $work 'hk.out'; $err = Join-Path $work 'hk.err'
  $p = Start-Process powershell.exe -ArgumentList @('-NoProfile', '-NonInteractive', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $root 'windows\hotkey.ps1')`"", '-Hotkey', 'Ctrl+Alt+F11') -RedirectStandardOutput $out -RedirectStandardError $err -WindowStyle Hidden -PassThru
  $ok = Wait-Until { (Test-Path $out) -and ((Get-Content -LiteralPath $out -Raw -ErrorAction SilentlyContinue) -match 'READY') } 15
  try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {}
  if (-not $ok) { throw ("READY가 안 나왔어요: " + (Get-Content -LiteralPath $err -Raw -ErrorAction SilentlyContinue)) }
  'READY'
}

# ---- 3) 설치 (windows-setup.bat 그대로, pause는 빈 입력으로 넘김)
Check '설치 (windows-setup.bat)' {
  Push-Location -LiteralPath $root
  try { $o = cmd /c 'windows-setup.bat < nul' 2>&1 | Out-String } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { throw "종료 코드 $LASTEXITCODE`n$o" }
  "종료 코드 0"
}
Check '우클릭 메뉴 레지스트리' {
  $k = Get-Item -LiteralPath 'HKCU:\Software\Classes\*\shell\PdfWorkbenchQuick'
  if ($k.GetValue('MUIVerb') -ne $verb) { throw "MUIVerb = $($k.GetValue('MUIVerb'))" }
  if ($k.GetValue('AppliesTo') -notmatch 'System\.FileExtension:="\.arw"') { throw 'AppliesTo에 .arw가 없어요' }
  $cmd = (Get-Item -LiteralPath 'HKCU:\Software\Classes\*\shell\PdfWorkbenchQuick\command').GetValue('')
  if ($cmd -notmatch 'quick\.vbs" "%1"$') { throw "명령: $cmd" }
  $cmd
}
Check '로그인할 때 켜기 (Run)' { $v = (Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').PdfWorkbench; if ($v -notmatch 'server\.vbs') { throw "값: $v" }; $v }
Check '시작 메뉴 바로 가기' { $l = Join-Path ([Environment]::GetFolderPath('Programs')) 'PDF 작업대.lnk'; if (-not (Test-Path -LiteralPath $l)) { throw '없어요' }; $l }
Check '숨은 서버가 켜짐 (wscript → node --background)' {
  $r = Wait-Until { Invoke-RestMethod "$base/api/ping" -TimeoutSec 2 } 30
  if (-not $r -or $r.app -ne 'pdf-workbench') { throw '4173에서 응답이 없어요' }
  "pid $($r.pid)"
}
Check '단축키 듣기 프로세스 살아 있음' {
  $h = Wait-Until { @(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Where-Object { $_.CommandLine -like '*hotkey.ps1*Ctrl+Alt+Q*' }) } 15
  if (-not $h) { throw 'hotkey.ps1이 떠 있지 않아요 (등록 실패로 끝났을 수 있어요)' }
  "powershell pid $($h[0].ProcessId)"
}

# ---- 4) 탐색기 우클릭 메뉴에 실제로 보이는지 (셸 API = 클래식 메뉴 / Shift+우클릭)
Check '우클릭 메뉴에 보임 (PDF·PNG)' {
  $sh = New-Object -ComObject Shell.Application
  $ns = $sh.Namespace($work)
  $names = @{}
  foreach ($f in @('보고서 a.pdf', '사진 b.png', 'x.exe')) { $names[$f] = @($ns.ParseName($f).Verbs() | ForEach-Object { ($_.Name -replace '&', '').Trim() }) }
  if ($names['보고서 a.pdf'] -notcontains $verb) { throw "PDF 메뉴: $($names['보고서 a.pdf'] -join ', ')" }
  if ($names['사진 b.png'] -notcontains $verb) { throw "PNG 메뉴: $($names['사진 b.png'] -join ', ')" }
  if ($names['x.exe'] -contains $verb) { throw 'EXE에도 보여요 (AppliesTo가 안 먹음)' }
  'PDF·PNG에 보이고 EXE에는 안 보여요'
}

# ---- 5) 우클릭 메뉴 명령 그대로 실행 → 둥근 메뉴 창 → 결과 저장 → 창 닫힘
$sessionId = $null
Check '우클릭 → 빠른 변환 창이 뜸' {
  $cmd = (Get-Item -LiteralPath 'HKCU:\Software\Classes\*\shell\PdfWorkbenchQuick\command').GetValue('')
  $before = @(Quick-Sessions | ForEach-Object Id)
  $line = $cmd.Replace('%1', $pdf)
  $exe0, $rest = $line -split ' ', 2
  Start-Process -FilePath $exe0 -ArgumentList $rest
  $s = Wait-Until { @(Quick-Sessions | Where-Object { $before -notcontains $_.Id }) } 30
  if (-not $s) { throw '빠른 변환 창(엣지/크롬 --app)이 뜨지 않았어요' }
  $script:sessionId = $s[0].Id
  "$($s[0].Name) 세션 $($s[0].Id)"
}
Check '창이 고른 파일을 받음' {
  if (-not $sessionId) { throw '세션 없음' }
  $r = Invoke-RestMethod "$base/api/quick/$sessionId"
  if (@($r.files | ForEach-Object name) -notcontains '보고서 a.pdf') { throw "파일: $($r.files | ConvertTo-Json -Compress)" }
  "$($r.files[0].name) $($r.files[0].size)B"
}
Check '결과를 원본 옆에 저장 (한글 폴더)' {
  if (-not $sessionId) { throw '세션 없음' }
  $name = [uri]::EscapeDataString('보고서 a.docx')
  $r = Invoke-RestMethod -Method Post -Uri "$base/api/quick/$sessionId/save?name=$name" -Body ([Text.Encoding]::UTF8.GetBytes('hello')) -ContentType 'application/octet-stream'
  $f = Join-Path $work $r.name
  if (-not (Test-Path -LiteralPath $f)) { throw "저장 파일이 없어요: $f" }
  $r.name
}
Check '다 하면 창이 저절로 닫힘' {
  if (-not $sessionId) { throw '세션 없음' }
  Invoke-RestMethod -Method Post -Uri "$base/api/quick/$sessionId/done" | Out-Null
  $gone = Wait-Until { -not (@(Quick-Sessions | Where-Object { $_.Id -eq $sessionId })).Count } 10
  if (-not $gone) { throw '창이 남아 있어요' }
  '닫혔어요'
}
Check '명령줄 빠른 변환 (node server.js quick --print)' {
  $o = & node (Join-Path $root 'server.js') quick $png --print 2>&1 | Out-String
  if ($o -notmatch '"id"') { throw $o }
  Start-Sleep -Seconds 2
  foreach ($s in Quick-Sessions) { try { Invoke-RestMethod -Method Post -Uri "$base/api/quick/$($s.Id)/done" | Out-Null } catch {} }
  ($o.Trim() -split "`n")[0]
}

# ---- 6) 탐색기에서 파일을 고르고 Ctrl+Alt+Q (가짜 키 입력이라 서버 환경에 따라 안 될 수 있어요)
Check '탐색기 선택 + Ctrl+Alt+Q → 빠른 변환 창' -Soft {
  $before = @(Quick-Sessions | ForEach-Object Id)
  Start-Process explorer.exe "/select,`"$png`""
  Start-Sleep -Seconds 4
  # 사람이 클릭해서 고르는 것처럼: 그 탐색기 창에서 파일을 골라 둬요 (select·다른 것 해제·보이게·포커스)
  $sa = New-Object -ComObject Shell.Application
  $win = $null
  foreach ($w in @($sa.Windows())) { try { if ($w.Document.Folder.Self.Path -eq $work) { $win = $w } } catch {} }
  if ($win) { $win.Document.SelectItem($win.Document.Folder.ParseName('사진 b.png'), 29) }
  $ws = New-Object -ComObject WScript.Shell
  [void]$ws.AppActivate('샘플 파일')
  Start-Sleep -Milliseconds 800
  if ($win) { [void][CiKeys]::SetForegroundWindow([IntPtr]([int64]$win.HWND)) ; Start-Sleep -Milliseconds 400 }
  $fg = [CiKeys]::FgClass()
  [CiKeys]::Combo([byte[]](0x11, 0x12), 0x51)
  $s = Wait-Until { @(Quick-Sessions | Where-Object { $before -notcontains $_.Id }) } 15
  if (-not $s) {
    $log = Join-Path $env:USERPROFILE '.pdf-workbench\hotkey.log'
    $tail = if (Test-Path -LiteralPath $log) { ((Get-Content -LiteralPath $log -Encoding UTF8 -Tail 6) -join ' ¶ ') } else { '기록 없음' }
    throw "창이 뜨지 않았어요 (맨 앞 창: $fg) · 단축키 기록: $tail"
  }
  $r = Invoke-RestMethod "$base/api/quick/$($s[0].Id)"
  try { Invoke-RestMethod -Method Post -Uri "$base/api/quick/$($s[0].Id)/done" | Out-Null } catch {}
  "맨 앞 창 $fg → $(@($r.files | ForEach-Object name) -join ', ')"
}

# ---- 6-2) 바탕화면 아이콘을 고르고 Ctrl+Alt+Q (처음 요청한 쓰임)
Check '바탕화면 아이콘 선택 + Ctrl+Alt+Q → 빠른 변환 창' -Soft {
  $deskDir = [Environment]::GetFolderPath('Desktop')
  $df = Join-Path $deskDir 'QA 바탕화면.png'
  Copy-Item -LiteralPath $png -Destination $df -Force
  try {
    $sa = New-Object -ComObject Shell.Application
    # 열린 탐색기 창을 닫고 Win+D로 바탕화면을 맨 앞으로, 빈 곳을 한 번 눌러 바탕화면에 포커스
    foreach ($w in @($sa.Windows())) { try { $w.Quit() } catch {} }
    Start-Sleep -Seconds 1
    [CiKeys]::Combo([byte[]](0x5B), 0x44); Start-Sleep -Seconds 1
    $scr = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    [CiKeys]::Click($scr.Right - 60, [int]($scr.Height / 2)); Start-Sleep -Milliseconds 600
    $hw = 0
    $dw = $sa.Windows().FindWindowSW(0, $null, 8, [ref]$hw, 1)
    if (-not $dw) { throw '셸에서 바탕화면 창(SWC_DESKTOP)을 찾지 못했어요' }
    $it = $null; for ($k = 0; $k -lt 10 -and -not $it; $k++) { $it = $dw.Document.Folder.ParseName('QA 바탕화면.png'); if (-not $it) { Start-Sleep -Milliseconds 500 } }
    if (-not $it) { throw '바탕화면에 파일이 안 보여요' }
    $dw.Document.SelectItem($it, 29); Start-Sleep -Milliseconds 400
    $fg = [CiKeys]::FgClass()
    if ($fg -ne 'Progman' -and $fg -ne 'WorkerW') { throw "바탕화면을 맨 앞으로 못 가져왔어요 (맨 앞 창: $fg)" }
    $before = @(Quick-Sessions | ForEach-Object Id)
    [CiKeys]::Combo([byte[]](0x11, 0x12), 0x51)
    $s = Wait-Until { @(Quick-Sessions | Where-Object { $before -notcontains $_.Id }) } 15
    if (-not $s) {
      $log = Join-Path $env:USERPROFILE '.pdf-workbench\hotkey.log'
      $tail = if (Test-Path -LiteralPath $log) { ((Get-Content -LiteralPath $log -Encoding UTF8 -Tail 3) -join ' / ') } else { '기록 없음' }
      throw "창이 뜨지 않았어요 (맨 앞 창: $fg) · 단축키 기록: $tail"
    }
    $r = Invoke-RestMethod "$base/api/quick/$($s[0].Id)"
    try { Invoke-RestMethod -Method Post -Uri "$base/api/quick/$($s[0].Id)/done" | Out-Null } catch {}
    $names = @($r.files | ForEach-Object name)
    if ($names -notcontains 'QA 바탕화면.png') { throw "바탕화면 파일이 아닌 다른 파일이 갔어요: $($names -join ', ')" }
    "맨 앞 창 $fg → $($names -join ', ')"
  } finally { Remove-Item -LiteralPath $df -Force -ErrorAction SilentlyContinue }
}

# ---- 7) 서버를 끄면 단축키 듣기도 같이 끝나요 (단축키를 붙잡고 남지 않게)
Check '서버를 끄면 단축키 듣기도 끝남' {
  $n = @(Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object { $_.CommandLine -like '*--background*' })
  if (-not $n.Count) { throw '숨은 서버가 없어요' }
  $n | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
  $gone = Wait-Until { -not @(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Where-Object { $_.CommandLine -like '*hotkey.ps1*Ctrl+Alt+Q*' }).Count } 10
  if (-not $gone) { throw 'hotkey.ps1이 남아서 Ctrl+Alt+Q를 붙잡고 있어요' }
  '같이 끝났어요'
}

# ---- 8) 제거
Check '제거 (uninstall.ps1)' {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'windows\uninstall.ps1') | Out-Null
  if (Test-Path -LiteralPath 'HKCU:\Software\Classes\*\shell\PdfWorkbenchQuick') { throw '우클릭 메뉴가 남았어요' }
  if ((Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').PdfWorkbench) { throw '자동 실행이 남았어요' }
  if (Test-Path -LiteralPath (Join-Path ([Environment]::GetFolderPath('Programs')) 'PDF 작업대.lnk')) { throw '바로 가기가 남았어요' }
  $left = Wait-Until { -not @(Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object { $_.CommandLine -like '*--background*' }).Count } 10
  if (-not $left) { throw '숨은 서버가 남았어요' }
  if (@(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Where-Object { $_.CommandLine -like '*hotkey.ps1*' }).Count) { throw '단축키 듣기가 남았어요' }
  '깨끗해요'
}

# ---- 결과
$hard = @($results | Where-Object { -not $_.Ok -and -not $_.Soft })
$md = "### PDF 작업대 — 윈도우 검사`n`n| | 항목 | 결과 |`n|---|---|---|`n"
foreach ($r in $results) { $md += "| $(if ($r.Ok) { '✅' } elseif ($r.Soft) { '⚠️' } else { '❌' }) | $($r.Name) | $(($r.Msg -replace '\|', '/' -replace "`r?`n", ' ')) |`n" }
$md += "`n$([Environment]::OSVersion.VersionString) · PowerShell $($PSVersionTable.PSVersion) · node $(& node --version)`n"
if ($env:GITHUB_STEP_SUMMARY) { [IO.File]::AppendAllText($env:GITHUB_STEP_SUMMARY, $md, (New-Object System.Text.UTF8Encoding($false))) }
Write-Host $md
if ($hard.Count) { exit 1 }
