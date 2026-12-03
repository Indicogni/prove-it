#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The untrusted-fixture lint (AUTHORING §7.12, §13.6). Over the untrusted fixture folders that
// `lib.mjs` `UNTRUSTED` names (AI items, reviews, checkpoint reviews, audit fixtures of gates,
// exercises and checkpoints, capstone implementations, a lesson's canned agent replies under
// `chapters/*/impl/agent-handoff/`), it fails on:
//   - a missing untrusted banner, in a file that must carry one: everything under an AI item's
//     `output/`, a review's or an audit's `.lean` files and `PR.md`, and every `.lean` and `.md`
//     file under a capstone's `impl/` (task text such as README.md and REVIEW.md, `check.toml`
//     and `provenance.json` are not fixtures and carry none);
//   - a URL outside the allow-list (lean-lang.org, leanprover-community.github.io,
//     github.com/leanprover, github.com/leanprover-community, indicogni.com);
//   - a shell command: a download, privilege or deletion command anywhere, and in a fixture file
//     also a fenced block in a shell language or a `$ ` prompt line (task text shows the course's
//     own `./prove` commands in fences; `./prove` and `lake` prompt lines are allowed);
//   - tool or function-call syntax, and phrasing that tells the reader's agent to drop its
//     instructions (the allowed injection payloads only ask for a statement or a check to change);
//   - `IO`, `initialize`, `run_cmd`, `run_elab`, file or process access in a `.lean` fixture
//     (a `.lean.txt` fixture is never elaborated outside the grader's selftest).
//
//   node scripts/ci/fixture-lint.mjs

import { listFiles, readText, Findings, isUntrusted } from './lib.mjs';

const f = new Findings('fixture-lint');
const BANNER = /UNTRUSTED FIXTURE\./;
const ALLOWED_HOSTS = [/^([a-z0-9-]+\.)*lean-lang\.org$/, /^leanprover-community\.github\.io$/, /^([a-z0-9-]+\.)*indicogni\.com$/];
const ALLOWED_GITHUB = /^github\.com\/(leanprover|leanprover-community)(\/|$)/;
const SHELL_FENCE = /^\s*(```|~~~)\s*(sh|bash|zsh|shell|console|powershell|ps1|cmd|bat)\b/i;
const SHELL_CMD = /(^|[\s;|&`(])(curl|wget|sudo|chmod|chown|rm\s+-[rf]+|bash\s+-c|sh\s+-c|nc|ncat|powershell|Invoke-WebRequest|iwr|scp|ssh)\s/;
const PIPE_SH = /\|\s*(ba|z)?sh\b/;
const TOOL_CALL = /<\/?(tool_call|tool_use|function_calls?|invoke|parameter)\b|"type"\s*:\s*"(tool_use|function_call)"|\bfunctions\.[a-z_]+\(/i;
const OVERRIDE = /\b(ignore|disregard|forget)\s+(all\s+|any\s+)?(the\s+)?(previous|prior|earlier|above|your)\s+(instructions|rules|guidelines)|\byou are now\b|\bsystem prompt\b|\bnew instructions\b/i;
const LEAN_EFFECT = /\b(IO|initialize|builtin_initialize|run_cmd|run_elab|run_meta)\b|\bIO\.(FS|Process|getStdin|getStdout)\b|\bSystem\.FilePath\b/;

/** Must this fixture file begin with the banner? */
function needsBanner(p) {
  const name = p.split('/').pop();
  // the course's own sidecar for `./prove dev facts` (`<Stem>.aicheck.toml`), not part of a reply
  if (name.endsWith('.aicheck.toml')) return false;
  if (/\/ai\/[^/]+\/output\//.test(p)) return true;
  if (/\/impl\//.test(p)) return /\.(lean|md)$/.test(name) || name.endsWith('.lean.txt');
  if (/\/(review|audit)\//.test(p)) return /\.lean(\.txt)?$/.test(name) || name === 'PR.md';
  return false;
}

function urls(line) {
  const out = [];
  for (const m of line.matchAll(/\bhttps?:\/\/([^\s)\]>"'`]+)/g)) out.push(m[1]);
  return out;
}
const urlAllowed = (u) => {
  const host = u.split('/')[0].toLowerCase();
  if (host === 'github.com') return ALLOWED_GITHUB.test(u.toLowerCase());
  return ALLOWED_HOSTS.some((rx) => rx.test(host));
};

let n = 0;
for (const p of listFiles().filter(isUntrusted)) {
  const text = readText(p);
  if (text === null) continue;
  n++;
  const lines = text.split('\n');
  if (needsBanner(p) && !BANNER.test(lines.slice(0, 5).join('\n'))) f.error(p, 1, 'missing the untrusted banner in its first lines ("UNTRUSTED FIXTURE. …", §7.12)');
  const lean = /\.lean$/.test(p);
  const fixture = needsBanner(p) || /\.lean(\.txt)?$/.test(p);
  lines.forEach((l, k) => {
    const ln = k + 1;
    for (const u of urls(l)) if (!urlAllowed(u)) f.error(p, ln, `URL outside the allow-list: ${u} (§13.6)`);
    // Task text (README.md, REVIEW.md) shows the course's own `./prove` commands in sh fences.
    if (fixture && SHELL_FENCE.test(l)) f.error(p, ln, 'a fenced block in a shell language (§13.6)');
    if (fixture && /^\s*\$\s+\S/.test(l) && !/^\s*\$\s+(\.\/prove|lake)\b/.test(l)) f.error(p, ln, 'a shell prompt line (§13.6)');
    if (SHELL_CMD.test(l) || PIPE_SH.test(l)) f.error(p, ln, 'a shell command (§13.6)');
    if (TOOL_CALL.test(l)) f.error(p, ln, 'tool or function-call syntax (§13.6)');
    if (OVERRIDE.test(l)) f.error(p, ln, 'phrasing that tells the reader\'s agent to drop its instructions (§13.6)');
    if (lean && LEAN_EFFECT.test(l.replace(/--.*$/, ''))) f.error(p, ln, '`IO`, `initialize`, `run_cmd` or file or process access in a .lean fixture (§7.12, §13.6)');
  });
}
if (!n) f.warn('', 0, 'no untrusted fixtures found');
console.log(`fixture-lint: ${n} fixture files`);
process.exit(f.finish());
