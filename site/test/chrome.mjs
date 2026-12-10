// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Headless Chrome for the browser tests (PROVE_IT_BROWSER=1; Chrome at CHROME or /usr/bin/google-chrome):
// a minimal DevTools Protocol client, a static server for a built tree, and cleanup that ends every
// Chrome and server a test started, even when the run is interrupted (Phase 5).

import assert from 'node:assert/strict';
import { readFileSync, existsSync, mkdtempSync, rmSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const REPO = join(dirname(fileURLToPath(import.meta.url)), '..', '..');

/**
 * Every Chrome and server a browser test starts, so a run that is interrupted (Ctrl+C, a kill, a
 * test timeout) ends them instead of leaving them orphaned (Phase 5). Chrome runs in its own process
 * group: killing -pid ends its helpers too.
 */
const children = new Set();
function reap() {
  for (const c of children) {
    try { if (c.group) process.kill(-c.proc.pid, 'SIGKILL'); else c.proc.kill('SIGKILL'); } catch { /* already gone */ }
  }
  children.clear();
}
process.on('exit', reap);
/** Track a process a test started itself (a server); returns the function that stops tracking it. */
export function track(proc) { const c = { proc, group: false }; children.add(c); return () => children.delete(c); }
for (const sig of ['SIGINT', 'SIGTERM']) process.on(sig, () => { reap(); process.exit(130); });
/** A browser test may take minutes (a full build, then pages); never forever. */
export const BROWSER = { skip: !process.env.PROVE_IT_BROWSER && 'set PROVE_IT_BROWSER=1 to run', timeout: 300_000 };
/** Chrome's flags: headless, a fresh profile, and no OS keyring (a locked GNOME keyring made Chrome wait forever on the cookie store). */
export const CHROME_ARGS = (prof) => ['--headless=new', '--no-first-run', '--password-store=basic', '--use-mock-keychain', '--remote-debugging-port=0', `--user-data-dir=${prof}`, 'about:blank'];

/** A minimal Chrome DevTools Protocol client over Node's built-in WebSocket (Node 22). */
export async function withChrome(fn) {
  const chrome = process.env.CHROME || '/usr/bin/google-chrome';
  const prof = mkdtempSync(join(tmpdir(), 'prove-it-chrome-'));
  // Its own process group, so the cleanup ends Chrome's helper processes too.
  const proc = spawn(chrome, CHROME_ARGS(prof), { stdio: 'ignore', detached: true });
  const child = { proc, group: true };
  children.add(child);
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
    // Every DevTools call answers within 30 s or fails naming its method, so a stuck Chrome fails the test.
    const send = (method, params = {}) => new Promise((r, reject) => {
      const id = ++seq;
      const t = setTimeout(() => { waiting.delete(id); reject(new Error(`Chrome did not answer ${method} within 30 s`)); }, 30_000);
      waiting.set(id, (m) => { clearTimeout(t); r(m); });
      ws.send(JSON.stringify({ id, method, params }));
    });
    await send('Emulation.setDeviceMetricsOverride', { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
    await fn(send);
    ws.close();
  } finally {
    // Chrome may still write to its profile while it exits: wait for it, then retry the removal.
    const gone = new Promise((r) => { if (proc.exitCode !== null) r(); else proc.once('exit', r); });
    try { process.kill(-proc.pid, 'SIGTERM'); } catch { proc.kill(); }
    await Promise.race([gone, new Promise((r) => setTimeout(r, 5000))]);
    if (proc.exitCode === null && proc.signalCode === null) { try { process.kill(-proc.pid, 'SIGKILL'); } catch { /* gone */ } }
    children.delete(child);
    try { rmSync(prof, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 }); } catch { /* a helper still writing: the temp directory is the OS's to clear */ }
  }
}

/** Serve a built tree on a free port for the browser tests. */
export async function serving(out, fn) {
  const port = 8900 + Math.floor(Math.random() * 90);
  const srv = spawn(process.execPath, [join(REPO, 'site', 'serve.mjs'), '--dir', out, '--port', String(port)], { stdio: 'ignore' });
  const sc = { proc: srv, group: false };
  children.add(sc);
  try { await new Promise((r) => setTimeout(r, 600)); return await fn(`http://127.0.0.1:${port}`); } finally { srv.kill(); children.delete(sc); }
}

