// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Checks on the built course (open-site-fixer §25): no page prints undefined, null, NaN or
// [object Object]; no page repeats an id; every URL shape `./prove url` prints lands on a page and,
// for a fragment, on its target. With PROVE_IT_BROWSER=1 (and Chrome at CHROME or
// /usr/bin/google-chrome), one /x/ link per chapter is loaded in headless Chrome and its target
// must sit in view.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, existsSync, mkdtempSync, rmSync, statSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync, spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { badWords, duplicateIds, readRedirects, resolveUrl } from './dist-checks.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const BASE = '/learn/prove-it/';

let built = null;
function build() {
  if (built) return built;
  const out = mkdtempSync(join(tmpdir(), 'prove-it-dist-'));
  const r = spawnSync(process.execPath, [join(REPO, 'site', 'build.mjs'), '--out', out, '--quiet'], { encoding: 'utf8' });
  built = { out, status: r.status, log: r.stdout + r.stderr };
  process.on('exit', () => rmSync(out, { recursive: true, force: true }));
  return built;
}
const pagesOf = (d) => readdirSync(d).flatMap((e) => { const p = join(d, e); return statSync(p).isDirectory() ? pagesOf(p) : e.endsWith('.html') ? [p] : []; });

test('dist: no page prints undefined, null, NaN or [object Object]; no page repeats an id', () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const bad = [], dup = [];
  for (const f of pagesOf(out)) {
    const html = readFileSync(f, 'utf8');
    for (const b of badWords(html)) bad.push(`${f.slice(out.length)}: ${b.word} in "…${b.context}…"`);
    const d = duplicateIds(html);
    if (d.length) dup.push(`${f.slice(out.length)}: ${d.join(', ')}`);
  }
  assert.deepEqual(bad, [], bad.join('\n'));
  assert.deepEqual(dup, [], dup.join('\n'));
  assert.doesNotMatch(readFileSync(join(out, 'learn/prove-it/index.html'), 'utf8'), /Part undefined/);
});

test('dist: every URL shape ./prove url prints resolves (lesson, chapter, exercise, gate, checkpoint, capstone)', () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const map = readRedirects(join(out, '_redirects'));
  const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
  const builtCh = new Set(course.chapters.filter((c) => c.built).map((c) => c.n));
  const urls = new Set();
  // Lessons print /NN-LL, chapters /NN, everything else /x/<ID> (tools/Prove/Cmd/Path.lean shortUrlOf).
  for (const l of course.lessons) urls.add(`${BASE}${l.id}`);
  for (const n of builtCh) urls.add(`${BASE}${n}`);
  for (const e of course.exercises) urls.add(`${BASE}x/${e.id}`);
  // The engine's own map of item IDs, for the chapters that are built.
  const eng = join(REPO, 'generated', 'short-urls.json');
  if (existsSync(eng)) for (const k of Object.keys(JSON.parse(readFileSync(eng, 'utf8')))) if (builtCh.has(k.replace(/^x\//, '').slice(0, 2))) urls.add(`${BASE}${k}`);
  // Checkpoints (/CP1, /x/CP1-<part>) and capstones (/x/capstone-<name>, /x/capstone-<name>-<part>).
  const paths = JSON.parse(readFileSync(join(REPO, 'site', 'paths.json'), 'utf8'));
  const ids = (dir) => (existsSync(dir) ? readdirSync(dir, { recursive: true }).filter((f) => String(f).endsWith('README.md')).map((f) => (/^id:\s*(\S+)/m.exec(readFileSync(join(dir, String(f)), 'utf8')) || [])[1]).filter(Boolean) : []);
  for (const [id, def] of Object.entries(paths.checkpoints || {})) {
    if (!existsSync(join(REPO, def.folder, 'README.md'))) continue;
    urls.add(`${BASE}${id}`);
    for (const p of ids(join(REPO, def.folder))) urls.add(`${BASE}x/${p}`);
  }
  for (const [name, folder] of Object.entries(paths.capstones || {})) {
    if (!existsSync(join(REPO, folder, 'README.md'))) continue;
    urls.add(`${BASE}x/capstone-${name}`);
    urls.add(`${BASE}${name}`);
    for (const p of ids(join(REPO, folder))) urls.add(`${BASE}x/${p}`);
  }
  const bad = [...urls].map((u) => resolveUrl(out, map, u)).filter((r) => !r.ok).map((r) => r.why);
  assert.deepEqual(bad, [], bad.join('\n'));
  assert.ok(urls.size > 300, `${urls.size} URLs checked`);
});

/** A minimal Chrome DevTools Protocol client over Node's built-in WebSocket (Node 22). */
async function withChrome(fn) {
  const chrome = process.env.CHROME || '/usr/bin/google-chrome';
  const prof = mkdtempSync(join(tmpdir(), 'prove-it-chrome-'));
  const proc = spawn(chrome, ['--headless=new', '--no-first-run', '--remote-debugging-port=0', `--user-data-dir=${prof}`, 'about:blank'], { stdio: 'ignore' });
  try {
    let port = null;
    for (let k = 0; k < 100 && !port; k++) {
      await new Promise((r) => setTimeout(r, 100));
      const f = join(prof, 'DevToolsActivePort');
      if (existsSync(f)) port = readFileSync(f, 'utf8').split('\n')[0];
    }
    assert.ok(port, 'Chrome started');
    const tab = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
    const ws = new WebSocket(tab.webSocketDebuggerUrl);
    await new Promise((r) => ws.addEventListener('open', r, { once: true }));
    let seq = 0;
    const waiting = new Map();
    ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (m.id && waiting.has(m.id)) { waiting.get(m.id)(m); waiting.delete(m.id); } });
    const send = (method, params = {}) => new Promise((r) => { const id = ++seq; waiting.set(id, r); ws.send(JSON.stringify({ id, method, params })); });
    await send('Emulation.setDeviceMetricsOverride', { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
    await fn(send);
    ws.close();
  } finally { proc.kill(); rmSync(prof, { recursive: true, force: true }); }
}

test('dist: /x/ deep links land with their target in view (headless Chrome; PROVE_IT_BROWSER=1)', { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run' }, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const port = 8900 + Math.floor(Math.random() * 90);
  const srv = spawn(process.execPath, [join(REPO, 'site', 'serve.mjs'), '--dir', out, '--port', String(port)], { stdio: 'ignore' });
  try {
    await new Promise((r) => setTimeout(r, 600));
    const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
    // One practice item per built chapter: the last one, deepest in its page.
    const byCh = new Map();
    for (const e of course.exercises) byCh.set(e.id.slice(0, 2), e.id);
    const bad = [];
    await withChrome(async (send) => {
      for (const id of byCh.values()) {
        await send('Page.navigate', { url: `http://127.0.0.1:${port}${BASE}x/${id}` });
        await new Promise((r) => setTimeout(r, 2500));
        const r = await send('Runtime.evaluate', { expression: `(() => { const t = document.getElementById(decodeURIComponent(location.hash.slice(1))); return t ? Math.round(t.getBoundingClientRect().top) : null; })()`, returnByValue: true });
        const top = r.result?.result?.value;
        if (!(top >= 0 && top <= 120)) bad.push(`${id}: target top ${top}`);
      }
    });
    assert.deepEqual(bad, [], bad.join('\n'));
  } finally { srv.kill(); }
});
