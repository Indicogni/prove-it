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
  // Its own process group, so the cleanup ends Chrome's helper processes too.
  const proc = spawn(chrome, ['--headless=new', '--no-first-run', '--remote-debugging-port=0', `--user-data-dir=${prof}`, 'about:blank'], { stdio: 'ignore', detached: true });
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
  } finally {
    // Chrome may still write to its profile while it exits: wait for it, then retry the removal.
    const gone = new Promise((r) => { if (proc.exitCode !== null) r(); else proc.once('exit', r); });
    try { process.kill(-proc.pid, 'SIGTERM'); } catch { proc.kill(); }
    await Promise.race([gone, new Promise((r) => setTimeout(r, 5000))]);
    try { rmSync(prof, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 }); } catch { /* a helper still writing: the temp directory is the OS's to clear */ }
  }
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

/** Serve a built tree on a free port for the browser tests. */
async function serving(out, fn) {
  const port = 8900 + Math.floor(Math.random() * 90);
  const srv = spawn(process.execPath, [join(REPO, 'site', 'serve.mjs'), '--dir', out, '--port', String(port)], { stdio: 'ignore' });
  try { await new Promise((r) => setTimeout(r, 600)); return await fn(`http://127.0.0.1:${port}`); } finally { srv.kill(); }
}

test('dist: the lens switch opens the matching folds on every switch and on a fresh load (headless Chrome; PROVE_IT_BROWSER=1)', { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run' }, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result?.result?.value;
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const page = `${origin}${BASE}00-the-claim-that-held/04-who-checks-the-checker/`;
    // Which folds are open, by lens: { code: [true, true], math: [false, false] }.
    const folds = () => ev(`(() => { const o = { code: [], math: [] }; for (const d of document.querySelectorAll('details.fold.side[data-lens]')) o[d.dataset.lens]?.push(d.open); return o; })()`);
    const lens = async (l) => { await ev(`document.querySelector('[data-lens-set="${l}"]').click()`); await wait(150); };
    const only = (o, l) => o[l].length > 0 && o[l].every(Boolean) && o[l === 'code' ? 'math' : 'code'].every((x) => !x);
    await send('Page.navigate', { url: page });
    await wait(1500);
    await ev('localStorage.clear()');
    for (const l of ['code', 'math', 'code']) {
      await lens(l);
      const o = await folds();
      assert.ok(only(o, l), `after switching to ${l}: ${JSON.stringify(o)}`);
    }
    // A fresh load with the saved lens opens its folds.
    await send('Page.reload', {});
    await wait(1500);
    assert.ok(only(await folds(), 'code'), `fresh load with the Code lens saved: ${JSON.stringify(await folds())}`);
    await lens('math');
    assert.ok(only(await folds(), 'math'), `math after a fresh load: ${JSON.stringify(await folds())}`);
    // A fold the reader opened by hand keeps its state across switches.
    await ev(`document.querySelector('details.fold.side[data-lens="code"] > summary').click()`);
    await wait(150);
    await lens('both');
    const o = await folds();
    assert.equal(o.code[0], true, `the reader's fold stays open: ${JSON.stringify(o)}`);
    assert.ok(o.math.every((x) => !x), `the Both lens closes the other folds: ${JSON.stringify(o)}`);
  }));
});

test('dist: Proof Theater opens on the named declaration, keeps Lean names in their case, and its source lines sit flush (headless Chrome; PROVE_IT_BROWSER=1)', { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run' }, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
  const href = (id) => course.lessons.find((l) => l.id === id).href;
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result?.result?.value;
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const open = async (id) => {
      await send('Page.navigate', { url: `${origin}${href(id)}` });
      await wait(1200);
      await ev(`document.querySelector('figure[data-lab="proof-theater"]').scrollIntoView()`);
      for (let k = 0; k < 30 && !(await ev(`!!document.querySelector('.pt-live')`)); k++) await wait(200);
    };
    await open('22-02');
    const r = await ev(`(() => {
      const sel = document.querySelector('select.pt-decl');
      const lines = [...document.querySelectorAll('.pt-live .pt-src .ln')].slice(0, 6).map((l) => l.getBoundingClientRect());
      const gaps = lines.slice(1).map((b, k) => Math.round(b.top - lines[k].bottom));
      return { decl: sel.options[sel.selectedIndex].text, transform: getComputedStyle(sel).textTransform, count: document.querySelector('.pt-count code')?.textContent, gaps, scrolled: document.querySelector('.pt-live .pt-src').scrollTop };
    })()`);
    assert.equal(r.decl, 'ChargeCapped.charge_capped', JSON.stringify(r));
    assert.equal(r.transform, 'none');
    assert.equal(r.count, 'charge_capped');
    assert.ok(r.gaps.length > 2 && r.gaps.every((g) => g === 0), `gaps between source lines: ${r.gaps}`);
    assert.ok(r.scrolled > 0, 'the source pane shows the declaration, further down the file');
    // An induction block shows its cases, and the whole-theorem line never says fewer goals than it shows.
    await open('24-03');
    const t = await ev(`(async () => {
      const sel = document.querySelector('select.pt-decl');
      sel.value = String([...sel.options].findIndex((o) => o.text.endsWith('takeExact_sound')));
      sel.dispatchEvent(new Event('change'));
      const next = [...document.querySelectorAll('.pt-live .lab-ctl .btn')].find((b) => /Next/.test(b.textContent));
      const seen = [];
      while (!next.disabled) {
        next.click();
        const iv = document.querySelector('.pt-iv');
        const shown = iv.querySelectorAll('.iv-goal').length;
        const m = /The whole theorem: (?:\\d+ cases? failed, )?(\\d+) goals? open/.exec(iv.textContent);
        seen.push({ shown, open: m ? Number(m[1]) : shown, text: iv.textContent.slice(0, 40), delta: document.querySelector('.pt-delta').textContent });
      }
      return seen;
    })()`);
    assert.ok(t.length > 5, JSON.stringify(t));
    assert.match(t[0].text, /Cases this block opens/);
    assert.match(t[0].delta, /its cases follow/);
    assert.equal(t[0].shown, 2);
    const bad = t.filter((x) => x.open < x.shown);
    assert.deepEqual(bad, [], JSON.stringify(bad));
  }));
});

test('dist: branch fixes in the built site (experimental lessons, labs, sets, pager data, generated strings)', () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const page = (p) => readFileSync(join(out, 'learn/prove-it', p, 'index.html'), 'utf8');
  const find = (dir, prefix) => readdirSync(join(out, 'learn/prove-it', dir)).find((d) => d.startsWith(prefix));
  // 22-05 is read from lessons/experimental/, carries the generated banner, and is off the map's dots.
  const exp = page(`22-hoare-triples/${find('22-hoare-triples', '05-')}`);
  assert.match(exp, /class="callout exp-banner"/);
  assert.match(exp, /Experimental, off every path/);
  const home = readFileSync(join(out, 'learn/prove-it/index.html'), 'utf8');
  assert.doesNotMatch(home, /data-lesson="22-05"[^>]*><span class="row">/, '22-05 is not in a "still planned" list');
  // Name Forge in 30-03, Blueprint Viewer in 36-05, each with its data; the labs page names them.
  assert.match(page(`30-meeting-mathlib/${find('30-meeting-mathlib', '03-')}`), /data-lab="name-forge"/);
  assert.match(page(`36-structures-and-blueprints/${find('36-structures-and-blueprints', '05-')}`), /data-lab="blueprint-viewer"[\s\S]*class="bp-node st-blocked"/);
  assert.ok(existsSync(join(out, 'learn/prove-it/assets/data/name-forge/30-03.json')));
  assert.ok(existsSync(join(out, 'learn/prove-it/assets/labs/blueprint.js')) && existsSync(join(out, 'learn/prove-it/assets/labs/epsn.js')));
  const labs = page('labs');
  assert.doesNotMatch(labs.slice(labs.indexOf('id="name-forge"'), labs.indexOf('id="blueprint-viewer"') + 2000), /Not used by a built lesson yet/);
  // The blueprint capstone shows the course's blueprint, folded as hint 4.
  assert.match(page('capstones/blueprint'), /hint 4\)[\s\S]*data-lab="blueprint-viewer"/);
  // Proof Theater data names the declaration it opens on.
  assert.equal(JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/proof-theater/22-hoare-triples/examples/ChargeCapped.charge_capped.json'), 'utf8')).decl, 'ChargeCapped.charge_capped');
  // Generated strings: no zero-minute term, no doubled "after chapter", no bare drills row.
  for (const c of ['stack-vm', 'policy-engine']) assert.doesNotMatch(page(`capstones/${c}`), /0 min for the option/);
  assert.doesNotMatch(page('checkpoints'), /after chapter (\d+)<\/a> <span class="muted small">· after chapter \1/);
  assert.match(page('checkpoints'), /Checkpoint 3, Mathematics: after chapter 33/);
  // the drills row names the drills page once it is built, "in preparation" before
  assert.match(page('paths/mastery-math'), /Drills<\/span> (<span class="prep">in preparation|<a href="\/learn\/prove-it\/drills\/">)/);
  // CP3-M parts carry the engine's spelling, CP3M-…, from the folder's scope.
  assert.match(page('checkpoints/CP3-M'), /id="CP3M-review"/);
  // A lens-skipped lesson tells the pager which lenses take it (23-00 on the Code lens of Software).
  const pn = /data-pn="([^"]*)"/.exec(page(`23-bits/${find('23-bits', '00-')}`))[1].replace(/&quot;/g, '"').replace(/&amp;/g, '&');
  assert.ok(Object.values(JSON.parse(pn)).some((v) => v.off && (v.lenses || []).length), pn);
  // The course map draws unwritten lessons as planned dots.
  assert.match(home, /fig-map-dot plan/);
});

test('dist: Name Forge answers a guess, Blueprint Viewer steps its stages, inline code keeps its spaces at phone width (headless Chrome; PROVE_IT_BROWSER=1)', { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run' }, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
  const href = (id) => course.lessons.find((l) => l.id === id).href;
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result?.result?.value;
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const open = async (id, lab, live) => {
      await send('Page.navigate', { url: `${origin}${href(id)}` });
      await wait(1200);
      if (!lab) return;
      await ev(`document.querySelector('figure[data-lab="${lab}"]').scrollIntoView()`);
      for (let k = 0; k < 30 && !(await ev(`!!document.querySelector('${live}')`)); k++) await wait(200);
    };
    await open('30-03', 'name-forge', '.nf-live');
    const nf = await ev(`(() => {
      const sel = document.querySelector('.nf-live select.nf-sel');
      const input = document.querySelector('.nf-guess');
      const form = document.querySelector('.nf-form');
      const say = (v) => { input.value = v; form.requestSubmit(); return document.querySelector('.nf-msg').textContent; };
      const out = {};
      for (const o of sel.options) {
        sel.value = o.value; sel.dispatchEvent(new Event('change'));
        const r = say('two_mul_le_add_sq');
        if (/^Right/.test(r)) out.right = r;
      }
      out.nope = say('two_mul_le_add_sqq');
      out.other = say('abs_nonneg');
      out.unknown = say('foo_bar');
      return out;
    })()`);
    assert.match(nf.right || '', /two_mul_le_add_sq is this statement/);
    assert.match(nf.nope, /No such name/);
    assert.match(nf.unknown, /cannot tell[\s\S]*#check foo_bar/);
    await open('36-05', 'blueprint-viewer', '.bp-live');
    const bp = await ev(`(() => {
      const btn = (t) => [...document.querySelectorAll('.bp-live .lab-ctl .btn')].find((b) => b.textContent.includes(t));
      // one stage label, the visible stage's own heading (Mastery review: the controls added a second)
      const label = () => { const shown = [...document.querySelectorAll('.bp-live .bp-stage')].filter((s) => !s.hidden); return shown.length === 1 ? shown[0].querySelector('.bp-h .lbl').textContent : shown.length + ' stages shown'; };
      const seen = [label(), document.querySelector('.bp-trend').textContent, document.querySelectorAll('.bp-live .bp-count').length];
      btn('Later').click();
      const stage = [...document.querySelectorAll('.bp-live .bp-stage')].find((s) => !s.hidden);
      stage.querySelector('.bp-node.st-blocked').click();
      seen.push(label(), document.querySelector('.bp-panel').textContent);
      return seen;
    })()`);
    assert.equal(bp[0], 'Stage 1 of 3');
    assert.match(bp[1], /Written sorry by stage: 6 → 2 → 0/);
    assert.equal(bp[2], 0);
    assert.equal(bp[3], 'Stage 2 of 3');
    assert.match(bp[4], /waits for the sorry in zpowers_eq_top/);
    // Phone width: inline code in prose keeps runs of spaces (a log line whose double space is the
    // point, open-20-requests §6), and the page does not scroll sideways.
    await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 800, deviceScaleFactor: 2, mobile: true });
    await open('20-04');
    const ph = await ev(`(() => { const c = document.querySelector('main p > code'); return { ws: c ? getComputedStyle(c).whiteSpace : null, over: document.documentElement.scrollWidth - window.innerWidth }; })()`);
    assert.equal(ph.ws, 'pre-wrap');
    assert.ok(ph.over <= 0, `page overflows by ${ph.over}px`);
  }));
});

test('dist: Mastery paths in the browser: map filter, phone width, imported hints, resume, the mastery page, the CP4 pager (headless Chrome; PROVE_IT_BROWSER=1)', { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run' }, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result?.result?.value;
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const go = async (p) => { await send('Page.navigate', { url: `${origin}${BASE}${p}` }); await wait(1200); };
    const put = (st) => ev(`localStorage.setItem('prove-it:v1', ${JSON.stringify(JSON.stringify(st))}), true`);
    // Home page, course map: one path hides the other path's bridge lesson and the experimental one.
    await go('');
    const map = await ev(`(() => {
      const sel = document.querySelector('select[data-filter="path"]');
      sel.value = 'mastery-software'; sel.dispatchEvent(new Event('change'));
      const vis = (id) => { const li = document.querySelector('li[data-lesson="' + id + '"]'); return li && !li.closest('[hidden]') && !li.hidden; };
      return { b40: vis('40-00'), b41: vis('41-00'), x22: vis('22-05'), l40: vis('40-01') };
    })()`);
    assert.deepEqual(map, { b40: false, b41: true, x22: false, l40: true });
    // Phone width: the experimental label does not push the page sideways (Mastery review, 22-05 row).
    await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 800, deviceScaleFactor: 2, mobile: true });
    await put({ path: null });
    await go('');
    assert.ok(await ev('document.documentElement.scrollWidth <= window.innerWidth'), 'home page at 390 px scrolls sideways');
    await send('Emulation.setDeviceMetricsOverride', { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
    // Progress page: a ./prove progress line whose gate pass came after hint 4 counts as passed with help,
    // and its path becomes the reader's when none is set.
    await put({ path: null, imports: [] });
    await go('progress/');
    const line = JSON.stringify({ v: 1, toolchain: 'x', path: 'mastery-software', results: [{ id: '05-gate', verdict: 'pass', at: '2026-12-09T00:00:00Z', hint: 4 }, { id: '06-gate', verdict: 'pass', at: '2026-12-09T00:00:00Z', hint: 0 }] });
    const prog = await ev(`(() => {
      document.querySelector('#import-text').value = ${JSON.stringify(line)};
      document.querySelector('[data-action="import"]').click();
      const st = JSON.parse(localStorage.getItem('prove-it:v1'));
      return { path: st.path, hint: st.imports[0].results[0].hint, text: document.querySelector('#progress-app').textContent };
    })()`);
    assert.equal(prog.path, 'mastery-software');
    assert.equal(prog.hint, 4);
    assert.match(prog.text, /Gates on Mastery \(software\) passed without hint 3 or 4: 1 of 23 \(2 passed in all\)/);
    // The mastery page: the reader's section first, the other folded; the helped gate is not met.
    await go('mastery/');
    const m = await ev(`(() => {
      const secs = [...document.querySelectorAll('[data-mastery-path]')];
      const g = (id) => document.querySelector('#mastery-software li[data-m^="' + id + '"] .g').textContent;
      return { first: secs[0].dataset.masteryPath, folded: !!document.querySelector('details.m-other #mastery-math'), g05: g('05-gate'), g06: g('06-gate') };
    })()`);
    assert.deepEqual(m, { first: 'mastery-software', folded: true, g05: '◐', g06: '✓' });
    // Home page "Where you are": the path's next step, and a link to its Mastery items.
    await put({ path: 'mastery-software', lessons: { '42-05': { done: true, seen: 1 } } });
    await go('');
    const res = await ev(`document.querySelector('[data-resume]').textContent`);
    assert.match(res, /Next on your path: Checkpoint 4/);
    assert.match(res, /What Mastery asks for on your path/);
    // CP4 page: Next is 43-01 on a Mastery path.
    await go('checkpoints/CP4/');
    const pn = await ev(`document.querySelector('nav.pn a.next').getAttribute('href')`);
    assert.match(pn, /\/43-macros\/01-/);
  }));
});
