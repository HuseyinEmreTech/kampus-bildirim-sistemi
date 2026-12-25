// Web testlerini başsız Chrome'da çalıştırır ve web/js/** için LCOV üretir (#299).
// Bağımlılık yok: Node'un kendi http ve WebSocket'i, Chrome'un DevTools kapsam ölçümü.
// Kullanım (depo kökünden): node web/tests/coverage.mjs
import { spawn } from 'node:child_process';
import { mkdir, mkdtemp, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const WEB_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const OUTPUT = path.resolve(WEB_DIR, '..', 'coverage', 'web-lcov.info');
const TIMEOUT_MS = 30_000;
const POLL_MS = 100;
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css' };
const CHROME_CANDIDATES = [
  process.env.CHROME_PATH,
  '/usr/bin/google-chrome',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
];

function serve() {
  const server = createServer(async (request, response) => {
    const file = path.join(WEB_DIR, decodeURIComponent(new URL(request.url, 'https://x').pathname));
    try {
      if (!file.startsWith(WEB_DIR + path.sep)) throw new Error('dışarıda');
      const body = await readFile(file);
      response.writeHead(200, { 'Content-Type': MIME[path.extname(file)] ?? 'application/octet-stream' });
      response.end(body);
    } catch {
      response.writeHead(404).end();
    }
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)));
}

function launchChrome(profile) {
  const executable = CHROME_CANDIDATES.find((candidate) => candidate && existsSync(candidate));
  if (!executable) throw new Error('Chrome bulunamadı; CHROME_PATH ayarla.');
  const chrome = spawn(executable, [
    '--headless=new', '--disable-gpu', '--no-sandbox', '--no-first-run',
    '--remote-debugging-port=0', `--user-data-dir=${profile}`, 'about:blank',
  ]);
  const endpoint = new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('Chrome başlamadı.')), TIMEOUT_MS);
    chrome.stderr.on('data', (chunk) => {
      const match = /DevTools listening on (ws:\S+)/.exec(String(chunk));
      if (!match) return;
      clearTimeout(timer);
      resolve(match[1]);
    });
  });
  return { chrome, endpoint };
}

async function connect(url) {
  const socket = new WebSocket(url);
  await new Promise((resolve, reject) => {
    socket.addEventListener('open', resolve, { once: true });
    socket.addEventListener('error', reject, { once: true });
  });
  const pending = new Map();
  let lastId = 0;
  socket.addEventListener('message', ({ data }) => {
    const message = JSON.parse(data);
    const waiter = pending.get(message.id);
    if (!waiter) return;
    pending.delete(message.id);
    if (message.error) waiter.reject(new Error(message.error.message));
    else waiter.resolve(message.result);
  });
  return (method, params = {}, sessionId) => new Promise((resolve, reject) => {
    lastId += 1;
    pending.set(lastId, { resolve, reject });
    socket.send(JSON.stringify({ id: lastId, method, params, sessionId }));
  });
}

async function runTests(send, pageUrl) {
  const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
  const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
  await send('Profiler.enable', {}, sessionId);
  await send('Profiler.startPreciseCoverage', { callCount: true, detailed: true }, sessionId);
  await send('Page.navigate', { url: pageUrl }, sessionId);
  const evaluate = async (expression) =>
    (await send('Runtime.evaluate', { expression, returnByValue: true }, sessionId)).result.value;
  const deadline = Date.now() + TIMEOUT_MS;
  let result;
  while (!result && Date.now() < deadline) {
    await new Promise((resolve) => setTimeout(resolve, POLL_MS));
    result = await evaluate('document.body?.dataset.result');
  }
  const summary = await evaluate(
    "[...document.querySelectorAll('li.fail'), ...document.querySelectorAll('p')].map((e) => e.textContent).join('\\n')",
  );
  const coverage = await send('Profiler.takePreciseCoverage', {}, sessionId);
  return { result, summary, scripts: coverage.result };
}

/** Her karakterin kaç kez çalıştığı: iç aralıklar dıştakilerin üzerine yazar. */
function characterCounts(length, functions) {
  const counts = new Array(length).fill(0);
  const ranges = functions.flatMap((fn) => fn.ranges);
  ranges.sort((a, b) => a.startOffset - b.startOffset || b.endOffset - a.endOffset);
  for (const { startOffset, endOffset, count } of ranges) counts.fill(count, startOffset, endOffset);
  return counts;
}

/** Kod içeren satırlar için [satır no, çalıştı mı]; boş ve yorum satırları sayılmaz. */
function lineHits(source, counts) {
  const hits = [];
  let offset = 0;
  source.split('\n').forEach((line, index) => {
    const text = line.trim();
    const isCode = text !== '' && !/^(\/\/|\/\*|\*)/.test(text);
    if (isCode) {
      const start = offset + line.indexOf(text[0]);
      const covered = counts.slice(start, start + text.length).some((count) => count > 0);
      hits.push([index + 1, covered ? 1 : 0]);
    }
    offset += line.length + 1;
  });
  return hits;
}

async function report(scripts, origin) {
  const records = [];
  let total = 0;
  let covered = 0;
  const names = (await readdir(path.join(WEB_DIR, 'js'))).filter((name) => name.endsWith('.js'));
  for (const name of names.sort()) {
    const source = await readFile(path.join(WEB_DIR, 'js', name), 'utf8');
    // Bir dosya birden çok kez yüklenmişse (ör. ?adres ekiyle) satırlar birleştirilir.
    const loaded = scripts.filter((script) => script.url.split('?')[0] === `${origin}/js/${name}`);
    const runs = loaded.map((script) => lineHits(source, characterCounts(source.length, script.functions)));
    const unloaded = lineHits(source, new Array(source.length).fill(0));
    const lines = unloaded.map(([line], i) => [line, runs.some((run) => run[i][1]) ? 1 : 0]);
    const hit = lines.filter(([, count]) => count).length;
    total += lines.length;
    covered += hit;
    console.log(`${name.padEnd(20)} ${hit}/${lines.length} satır`);
    records.push(`SF:web/js/${name}`, ...lines.map(([line, count]) => `DA:${line},${count}`),
      `LF:${lines.length}`, `LH:${hit}`, 'end_of_record');
  }
  await mkdir(path.dirname(OUTPUT), { recursive: true });
  await writeFile(OUTPUT, `${records.join('\n')}\n`);
  console.log(`web/js kapsamı: %${((covered / total) * 100).toFixed(1)} (${covered}/${total})`);
}

const server = await serve();
const origin = `http://127.0.0.1:${server.address().port}`;
const profile = await mkdtemp(path.join(tmpdir(), 'web-kapsam-'));
const { chrome, endpoint } = launchChrome(profile);
try {
  const send = await connect(await endpoint);
  const { result, summary, scripts } = await runTests(send, `${origin}/tests/index.html`);
  console.log(summary);
  await report(scripts, origin);
  if (result !== 'pass') process.exitCode = 1;
} finally {
  chrome.kill();
  server.close();
  // Chrome kapanırken profil dosyaları kilitli kalabilir; silinemezse geçici klasörde kalır.
  await rm(profile, { recursive: true, force: true, maxRetries: 5 }).catch(() => {});
}
