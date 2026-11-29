#!/usr/bin/env node
/*
  PDF 작업대 — 로컬 실행 서버 (Node 18+, 설치할 패키지 없음)

  node server.js                 서버를 켜고 브라우저로 열어요 (http://127.0.0.1:4173)
  node server.js --no-open       브라우저는 열지 않고 서버만 켜요
  node server.js --background    로그인할 때 숨어서 켜는 용도 (+ 윈도우 단축키 듣기)
  node server.js quick <파일...> 탐색기·바탕화면의 '빠른 변환'에서 불러요. 마우스 자리에 둥근 메뉴 창을 띄워요

  모든 변환은 브라우저 안에서 해요. 이 서버는 파일을 건네고, 결과를 원본 옆에 저장하고, 작은 창을 띄우고 닫는 일만 해요.
*/
'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');
const crypto = require('crypto');
const { spawn, execFile } = require('child_process');

const ROOT = __dirname;
const argv = process.argv.slice(2);
const flag = n => argv.includes(n);
const opt = (n, d) => { const i = argv.indexOf(n); return i >= 0 && argv[i + 1] ? argv[i + 1] : d; };
const PORT = +(opt('--port', process.env.PDFWB_PORT || 4173));
const HOST = '127.0.0.1';
const BASE = `http://${HOST}:${PORT}`;
const DATA = process.env.PDFWB_HOME || path.join(os.homedir(), '.pdf-workbench');
const TOKEN_FILE = path.join(DATA, 'token');
const IS_WIN = process.platform === 'win32';
const NO_LAUNCH = !!process.env.PDFWB_NO_LAUNCH; // 테스트용: 창을 띄우지 않고 주소만 돌려줘요

const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8', '.json': 'application/json; charset=utf-8', '.css': 'text/css; charset=utf-8', '.jpg': 'image/jpeg', '.png': 'image/png', '.gif': 'image/gif', '.svg': 'image/svg+xml', '.ico': 'image/x-icon', '.ttf': 'font/ttf', '.woff2': 'font/woff2', '.wasm': 'application/wasm', '.mp4': 'video/mp4', '.bcmap': 'application/octet-stream', '.pfb': 'application/octet-stream' };
const STATIC_OK = /^\/(index\.html|lib\/.+|guide\/.+|docs\/.+|favicon\.ico)$/;

function token() {
  try { return fs.readFileSync(TOKEN_FILE, 'utf8').trim(); } catch {}
  fs.mkdirSync(DATA, { recursive: true });
  const t = crypto.randomBytes(24).toString('hex');
  fs.writeFileSync(TOKEN_FILE, t, { mode: 0o600 });
  return t;
}

/* ---------------- 빠른 변환 세션 ---------------- */
const sessions = new Map(); // id -> { files:[{path,name,size}], proc, at }
let pending = null; // 탐색기에서 여러 파일을 고르면 파일마다 따로 불려요 → 0.7초 안에 온 것은 한 창으로
function uniqueName(dir, name) {
  name = path.basename(name).replace(/[\\/:*?"<>|\u0000-\u001f]/g, '_').replace(/^[.\s]+$/, '').slice(0, 180) || 'result';
  const ext = path.extname(name), stem = name.slice(0, name.length - ext.length);
  let n = name, k = 2;
  while (fs.existsSync(path.join(dir, n))) n = `${stem} (${k++})${ext}`;
  return n;
}
function queueQuick(paths, pos) {
  const files = paths.map(p => path.resolve(p)).filter(p => { try { return fs.statSync(p).isFile(); } catch { return false; } });
  if (!files.length) return Promise.resolve(null);
  if (pending) { pending.files.push(...files); return pending.promise; }
  let resolve; const promise = new Promise(r => (resolve = r));
  pending = { files, pos, promise };
  setTimeout(async () => {
    const p = pending; pending = null;
    const id = crypto.randomBytes(16).toString('hex');
    const uniq = [...new Set(p.files)].slice(0, 50);
    sessions.set(id, { files: uniq.map(f => ({ path: f, name: path.basename(f), size: fs.statSync(f).size })), at: Date.now() });
    const url = `${BASE}/index.html?quick=${id}`;
    const proc = await launchWindow(url, p.pos).catch(e => { console.error('창을 띄우지 못했어요:', e.message); return null; });
    const s = sessions.get(id); if (s) s.proc = proc;
    resolve({ id, url });
  }, 700);
  return promise;
}
function browserPath() {
  const cands = IS_WIN ? [
    path.join(process.env['ProgramFiles(x86)'] || 'C:\\Program Files (x86)', 'Microsoft\\Edge\\Application\\msedge.exe'),
    path.join(process.env.ProgramFiles || 'C:\\Program Files', 'Microsoft\\Edge\\Application\\msedge.exe'),
    path.join(process.env.ProgramFiles || 'C:\\Program Files', 'Google\\Chrome\\Application\\chrome.exe'),
    path.join(process.env.LOCALAPPDATA || '', 'Google\\Chrome\\Application\\chrome.exe'),
  ] : process.platform === 'darwin' ? ['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge', '/Applications/Chromium.app/Contents/MacOS/Chromium']
    : ['/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser', '/usr/bin/microsoft-edge'];
  return cands.find(p => { try { return fs.statSync(p).isFile(); } catch { return false; } });
}
function cursorPos() {
  if (!IS_WIN) return Promise.resolve(null);
  return new Promise(res => execFile('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', 'Add-Type -AssemblyName System.Windows.Forms; $p=[System.Windows.Forms.Cursor]::Position; "$($p.X),$($p.Y)"'], { windowsHide: true, timeout: 4000 }, (err, out) => {
    const m = /(-?\d+),(-?\d+)/.exec(out || ''); res(err || !m ? null : { x: +m[1], y: +m[2] });
  }));
}
async function launchWindow(url, pos) {
  if (NO_LAUNCH) return null;
  const exe = browserPath();
  const W = 460, H = 500;
  if (!exe) { openDefault(url); return null; }
  pos = pos || await cursorPos();
  const args = [`--app=${url}`, `--user-data-dir=${path.join(DATA, 'quick-window')}`, `--window-size=${W},${H}`, '--no-first-run', '--no-default-browser-check', '--disable-features=Translate,msEdgeSidebarV2', '--disable-extensions'];
  if (pos) args.push(`--window-position=${Math.max(0, pos.x - W / 2)},${Math.max(0, pos.y - H / 2)}`);
  const proc = spawn(exe, args, { detached: true, stdio: 'ignore', windowsHide: false });
  proc.unref();
  return proc;
}
function closeWindow(s) {
  const p = s && s.proc; if (!p || p.exitCode !== null) return;
  if (IS_WIN) execFile('taskkill', ['/PID', String(p.pid), '/T', '/F'], { windowsHide: true }, () => {});
  else try { process.kill(-p.pid); } catch { try { p.kill(); } catch {} }
}
function openDefault(url) {
  const [cmd, args] = IS_WIN ? ['cmd', ['/c', 'start', '', url]] : process.platform === 'darwin' ? ['open', [url]] : ['xdg-open', [url]];
  try { spawn(cmd, args, { detached: true, stdio: 'ignore', windowsHide: true }).unref(); } catch {}
}
setInterval(() => { const now = Date.now(); for (const [id, s] of sessions) if (now - s.at > 30 * 60e3) { closeWindow(s); sessions.delete(id); } }, 60e3).unref();

/* ---------------- HTTP ---------------- */
function send(res, code, body, type = 'application/json; charset=utf-8') {
  res.writeHead(code, { 'Content-Type': type, 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
  res.end(typeof body === 'string' || Buffer.isBuffer(body) ? body : JSON.stringify(body));
}
function readBody(req, max = 2 * 1024 ** 3) {
  return new Promise((res, rej) => { const chunks = []; let n = 0; req.on('data', c => { n += c.length; if (n > max) { rej(new Error('too big')); req.destroy(); } else chunks.push(c); }); req.on('end', () => res(Buffer.concat(chunks))); req.on('error', rej); });
}
function handler(TOKEN) {
  return async (req, res) => {
    try {
      // 다른 사이트가 이 주소를 흉내 내지 못하게 (DNS 리바인딩 막기)
      const host = (req.headers.host || '').toLowerCase();
      if (host !== `127.0.0.1:${PORT}` && host !== `localhost:${PORT}`) return send(res, 403, { error: 'host' });
      const u = new URL(req.url, BASE);
      let p; try { p = decodeURIComponent(u.pathname); } catch { return send(res, 400, { error: 'bad path' }); }
      // 다른 사이트가 이 PC의 브라우저를 통해 몰래 요청하지 못하게 (CSRF)
      const sfs = req.headers['sec-fetch-site'], origin = req.headers.origin;
      if (p.startsWith('/api/') && p !== '/api/ping' && ((sfs && sfs !== 'same-origin' && sfs !== 'none') || (origin && origin !== `http://${host}`))) return send(res, 403, { error: 'cross-site' });
      if (p === '/api/ping') return send(res, 200, { app: 'pdf-workbench', pid: process.pid });
      if (p === '/api/quick' && req.method === 'POST') {
        if (req.headers['x-pdfwb-token'] !== TOKEN) return send(res, 403, { error: 'token' });
        const b = JSON.parse((await readBody(req, 1e6)).toString() || '{}');
        const r = await queueQuick(Array.isArray(b.paths) ? b.paths : [], b.pos);
        return r ? send(res, 200, r) : send(res, 400, { error: '파일을 찾지 못했어요' });
      }
      let m;
      if ((m = /^\/api\/quick\/([0-9a-f]{32})(\/file|\/save|\/done)?$/.exec(p))) {
        const s = sessions.get(m[1]); if (!s) return send(res, 404, { error: 'session' });
        const act = m[2] || '';
        if (!act && req.method === 'GET') return send(res, 200, { files: s.files.map(f => ({ name: f.name, size: f.size })) });
        if (act === '/file' && req.method === 'GET') { const f = s.files[+u.searchParams.get('i') || 0]; if (!f) return send(res, 404, {}); res.writeHead(200, { 'Content-Type': 'application/octet-stream', 'Cache-Control': 'no-store' }); return fs.createReadStream(f.path).pipe(res); }
        if (act === '/save' && req.method === 'POST') {
          const f = s.files[+u.searchParams.get('src') || 0] || s.files[0];
          const dir = path.dirname(f.path);
          const name = uniqueName(dir, u.searchParams.get('name') || 'result');
          fs.writeFileSync(path.join(dir, name), await readBody(req));
          return send(res, 200, { name, dir });
        }
        if (act === '/done' && req.method === 'POST') { send(res, 200, { ok: true }); setTimeout(() => { closeWindow(s); sessions.delete(m[1]); }, 100); return; }
        return send(res, 405, {});
      }
      const file = p === '/' ? '/index.html' : p;
      if (!STATIC_OK.test(file) || file.includes('..')) return send(res, 404, 'not found', 'text/plain; charset=utf-8');
      const fp = path.join(ROOT, file);
      fs.stat(fp, (err, st) => {
        if (err || !st.isFile()) return send(res, 404, 'not found', 'text/plain; charset=utf-8');
        const type = MIME[path.extname(fp).toLowerCase()] || 'application/octet-stream', cache = file === '/index.html' ? 'no-cache' : 'max-age=3600';
        const rg = /^bytes=(\d*)-(\d*)$/.exec(req.headers.range || '');
        if (rg && (rg[1] || rg[2])) {
          // 동영상은 범위 요청으로 받아요 (사파리는 이게 없으면 재생하지 않아요)
          let a = rg[1] ? +rg[1] : st.size - +rg[2], b = rg[1] && rg[2] ? +rg[2] : st.size - 1;
          if (a < 0) a = 0; if (b >= st.size) b = st.size - 1;
          if (a > b) { res.writeHead(416, { 'Content-Range': `bytes */${st.size}` }); return res.end(); }
          res.writeHead(206, { 'Content-Type': type, 'Content-Length': b - a + 1, 'Content-Range': `bytes ${a}-${b}/${st.size}`, 'Accept-Ranges': 'bytes', 'Cache-Control': cache });
          return fs.createReadStream(fp, { start: a, end: b }).pipe(res);
        }
        res.writeHead(200, { 'Content-Type': type, 'Content-Length': st.size, 'Accept-Ranges': 'bytes', 'Cache-Control': cache });
        fs.createReadStream(fp).pipe(res);
      });
    } catch (e) { console.error(e); send(res, 500, { error: e.message }); }
  };
}

/* ---------------- 윈도우 단축키 (Ctrl+Alt+Q) ---------------- */
// 단축키가 안 될 때 원인을 볼 수 있게 짧은 기록을 남겨요: ~/.pdf-workbench/hotkey.log
function hkLog(line) {
  try {
    const f = path.join(DATA, 'hotkey.log');
    try { if (fs.statSync(f).size > 64 * 1024) fs.writeFileSync(f, ''); } catch {}
    fs.appendFileSync(f, `${new Date().toISOString()} ${line}\n`);
  } catch {}
}
function startHotkey() {
  if (!IS_WIN) return;
  const key = opt('--hotkey', process.env.PDFWB_HOTKEY || 'Ctrl+Alt+Q');
  const ps = spawn('powershell.exe', ['-NoProfile', '-NonInteractive', '-STA', '-ExecutionPolicy', 'Bypass', '-File', path.join(ROOT, 'windows', 'hotkey.ps1'), '-Hotkey', key, '-ParentPid', String(process.pid)], { windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] });
  let buf = '';
  ps.stdout.setEncoding('utf8');
  ps.stdout.on('data', d => {
    buf += d; let i;
    while ((i = buf.indexOf('\n')) >= 0) {
      const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1);
      hkLog(line);
      if (line.startsWith('QUICK\t')) { const [, x, y, ...files] = line.split('\t'); queueQuick(files, { x: +x, y: +y }); }
      else if (line) console.log('[단축키]', line);
    }
  });
  ps.stderr.on('data', d => { hkLog('ERR ' + String(d).trim()); console.error('[단축키]', String(d).trim()); });
  ps.on('exit', c => { hkLog('EXIT ' + c); if (c) console.error('단축키 듣기가 멈췄어요 (코드 ' + c + ')'); });
  process.on('exit', () => { try { ps.kill(); } catch {} });
}

/* ---------------- 시작 ---------------- */
async function ping() {
  return new Promise(res => { const r = http.get({ host: HOST, port: PORT, path: '/api/ping', timeout: 800, headers: { Host: `${HOST}:${PORT}` } }, s => { let d = ''; s.on('data', c => (d += c)); s.on('end', () => { try { res(JSON.parse(d).app === 'pdf-workbench'); } catch { res(false); } }); }); r.on('error', () => res(false)); r.on('timeout', () => { r.destroy(); res(false); }); });
}
function post(pathname, body, TOKEN) {
  return new Promise((res, rej) => {
    const data = Buffer.from(JSON.stringify(body));
    const r = http.request({ host: HOST, port: PORT, path: pathname, method: 'POST', headers: { 'Content-Type': 'application/json', 'Content-Length': data.length, 'X-PDFWB-Token': TOKEN, Host: `${HOST}:${PORT}` } }, s => { let d = ''; s.on('data', c => (d += c)); s.on('end', () => res({ status: s.statusCode, body: d })); });
    r.on('error', rej); r.end(data);
  });
}
async function main() {
  const TOKEN = token();
  if (argv[0] === 'quick') {
    const files = argv.slice(1).filter(a => !a.startsWith('--'));
    if (!(await ping())) {
      const child = spawn(process.execPath, [__filename, '--background'], { detached: true, stdio: 'ignore', windowsHide: true });
      child.unref();
      for (let i = 0; i < 40 && !(await ping()); i++) await new Promise(r => setTimeout(r, 150));
    }
    const pos = await cursorPos();
    const r = await post('/api/quick', { paths: files, pos }, TOKEN);
    if (r.status !== 200) { console.error('빠른 변환을 열지 못했어요:', r.body); process.exit(1); }
    if (flag('--print')) console.log(r.body);
    return;
  }
  if (await ping()) { console.log(`이미 켜져 있어요: ${BASE}`); if (!flag('--no-open') && !flag('--background')) openDefault(BASE + '/'); return; }
  const server = http.createServer(handler(TOKEN));
  server.on('error', e => { console.error(e.code === 'EADDRINUSE' ? `${PORT}번 포트를 다른 프로그램이 쓰고 있어요. --port 4180 처럼 바꿔 보세요` : e.message); process.exit(1); });
  server.listen(PORT, HOST, () => {
    console.log(`PDF 작업대: ${BASE}/   (끄려면 Ctrl+C)`);
    if (flag('--background') || flag('--hotkey')) startHotkey();
    if (!flag('--no-open') && !flag('--background')) openDefault(BASE + '/');
  });
}
if (require.main === module) main();
module.exports = { uniqueName };
