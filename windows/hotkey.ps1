# PDF 작업대 — 전역 단축키 듣기 (server.js --background 가 숨겨서 실행해요)
# 탐색기나 바탕화면에서 파일을 고르고 단축키를 누르면, 고른 파일 경로와 마우스 자리를 한 줄로 내보내요:
#   QUICK<TAB>x<TAB>y<TAB>경로1<TAB>경로2 ...
param([string]$Hotkey = 'Ctrl+Alt+Q', [int]$ParentPid = 0)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class PdfWbHotkey {
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
  [StructLayout(LayoutKind.Sequential)] public struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam; public IntPtr lParam; public uint time; public POINT pt; }
  [DllImport("user32.dll", SetLastError = true)] public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
  [DllImport("user32.dll")] public static extern int GetMessage(out MSG lpMsg, IntPtr hWnd, uint wMsgFilterMin, uint wMsgFilterMax);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr hWnd, StringBuilder lpClassName, int nMaxCount);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT lpPoint);
  // 서버(node)가 꺼지면 이 창도 같이 끝나요 (단축키를 붙잡고 남지 않게)
  public static void ExitWith(int pid) {
    try {
      var p = System.Diagnostics.Process.GetProcessById(pid);
      var t = new System.Threading.Thread(() => { try { p.WaitForExit(); } catch { } Environment.Exit(0); });
      t.IsBackground = true; t.Start();
    } catch { Environment.Exit(0); }
  }
  public static bool Wait() { MSG m; while (GetMessage(out m, IntPtr.Zero, 0, 0) > 0) { if (m.message == 0x0312) return true; } return false; }
  public static string ForegroundClass() { var sb = new StringBuilder(256); GetClassName(GetForegroundWindow(), sb, 256); return sb.ToString(); }
  public static long Foreground() { return GetForegroundWindow().ToInt64(); }
  public static string Cursor() { POINT p; GetCursorPos(out p); return p.X + "\t" + p.Y; }
}
'@

# "Ctrl+Alt+Q" → 조합키와 가상 키 코드
$mods = 0; $vk = 0
foreach ($part in ($Hotkey -split '\+')) {
  switch -Regex ($part.Trim()) {
    '^(Ctrl|Control)$' { $mods = $mods -bor 2; continue }
    '^Alt$' { $mods = $mods -bor 1; continue }
    '^Shift$' { $mods = $mods -bor 4; continue }
    '^Win$' { $mods = $mods -bor 8; continue }
    '^F([1-9]|1[0-2])$' { $vk = 0x6F + [int]$Matches[1]; continue }
    '^[A-Za-z0-9]$' { $vk = [int][char]($_.ToUpper()); continue }
    default { [Console]::Error.WriteLine("알 수 없는 키: $part"); exit 3 }
  }
}
if (-not $vk) { [Console]::Error.WriteLine("단축키에 글자 키가 없어요: $Hotkey"); exit 3 }
if (-not [PdfWbHotkey]::RegisterHotKey([IntPtr]::Zero, 1, ($mods -bor 0x4000), $vk)) {
  [Console]::Error.WriteLine("$Hotkey 를 다른 프로그램이 쓰고 있어요. server.js --hotkey Ctrl+Alt+W 처럼 바꿔 보세요")
  exit 2
}
if ($ParentPid -gt 0) { [PdfWbHotkey]::ExitWith($ParentPid) }
"READY`t$Hotkey"
$shell = New-Object -ComObject Shell.Application

function Get-Selection($fg, $cls) {
  # 맨 앞 탐색기 창(또는 바탕화면)에서 고른 파일. 못 찾으면 이유를 $diag에 남겨요
  $paths = @(); $diag = @()
  if ($cls -eq 'CabinetWClass' -or $cls -eq 'ExploreWClass') {
    $wins = @()
    foreach ($w in @($shell.Windows())) {
      try {
        $h = [int64]$w.HWND; $sel = @($w.Document.SelectedItems() | ForEach-Object { $_.Path })
        $wins += [pscustomobject]@{ H = $h; Sel = $sel }; $diag += "$($h):$($sel.Count)"
      } catch { $diag += "err:$($_.Exception.Message)" }
    }
    $hit = @($wins | Where-Object { $_.H -eq $fg })
    if ($hit.Count) { foreach ($x in $hit) { $paths += $x.Sel } }
    else {
      # 창 번호가 안 맞으면(탭이 있는 새 탐색기 등) 고른 파일이 있는 창이 하나뿐일 때 그 창을 써요
      $withSel = @($wins | Where-Object { $_.Sel.Count })
      if ($withSel.Count -eq 1) { $paths += $withSel[0].Sel; $diag += 'fallback' }
    }
  } elseif ($cls -eq 'Progman' -or $cls -eq 'WorkerW') {
    # 바탕화면: 셸의 바탕화면 창(SWC_DESKTOP = 8)에서 선택 항목
    $hwnd = 0
    $desk = $shell.Windows().FindWindowSW(0, $null, 8, [ref]$hwnd, 1)
    if ($desk) { $paths += @($desk.Document.SelectedItems() | ForEach-Object { $_.Path }) } else { $diag += 'no-desktop' }
  }
  return @{ Paths = $paths; Diag = ($diag -join ',') }
}

while ([PdfWbHotkey]::Wait()) {
  try {
    $cls = [PdfWbHotkey]::ForegroundClass()
    $fg = [PdfWbHotkey]::Foreground()
    $r = Get-Selection $fg $cls
    $paths = @($r.Paths | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -Unique)
    if ($paths.Count) { "QUICK`t" + [PdfWbHotkey]::Cursor() + "`t" + ($paths -join "`t") }
    else { "NONE`t$cls`tfg=$fg`twins=$($r.Diag)" }
  } catch { [Console]::Error.WriteLine($_.Exception.Message) }
}
