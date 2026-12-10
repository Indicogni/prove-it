#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Checkpoint states answers that are line numbers still point at their line (Phase 5;
// DECISIONS/open-CP4-requests.md §5). A protected `ANSWERS.toml` under `(math/)solutions/
// checkpoints/*/states/*/` whose answer is a line number (`answer = ["34"]`) pins it with the
// comment line above its section:
//
//   # attempt/PushAttempt.lean, line 34: the second `omega`, under `case neg`.
//   [full_case_closed_at]
//   answer = ["34"]
//
// This step requires that comment for every line-number answer, that its line equals the answer,
// and that the attempt file shipped to the learner (`checkpoints/…/attempt/<file>`) holds the
// comment's first backticked text on that line. A header edit that shifts the attempt's lines
// then fails here instead of silently making the correct answer wrong.
//
//   node scripts/ci/checkpoint-lines.mjs

import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, listFiles, Findings } from './lib.mjs';

const f = new Findings('checkpoint-lines');
const files = listFiles().filter((p) => /^(math\/)?solutions\/checkpoints\/[^/]+\/states\/[^/]+\/ANSWERS\.toml$/.test(p));
let pinned = 0;
for (const p of files) {
  const lines = readFileSync(join(ROOT, p), 'utf8').split('\n');
  const shipped = p.replace(/^(math\/)?solutions\//, '$1');
  const dir = shipped.slice(0, shipped.lastIndexOf('/'));
  let pin = null; // { file, line, snippet, at }
  let section = null;
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    const c = /^# attempt\/([\w.-]+\.lean), line (\d+): (.*)$/.exec(l);
    if (c) { pin = { file: c[1], line: Number(c[2]), snippet: (/`([^`]+)`/.exec(c[3]) || [])[1], at: i + 1 }; continue; }
    const s = /^\[([\w-]+)\]\s*$/.exec(l);
    if (s) { section = { key: s[1], pin }; pin = null; continue; }
    const a = /^answer\s*=\s*\["(\d+)"\]\s*$/.exec(l);
    if (!a || !section) continue;
    const n = Number(a[1]);
    const sp = section.pin;
    if (!sp) { f.error(p, i + 1, `\`${section.key}\` answers a line number (${n}) with no pin comment above its section; write "# attempt/<File>.lean, line ${n}: \`<text on that line>\`"`); continue; }
    if (sp.line !== n) { f.error(p, sp.at, `\`${section.key}\`: the pin comment says line ${sp.line}, the answer is ${n}`); continue; }
    const attempt = join(ROOT, dir, 'attempt', sp.file);
    if (!existsSync(attempt)) { f.error(p, sp.at, `\`${section.key}\`: ${dir}/attempt/${sp.file} does not exist`); continue; }
    if (!sp.snippet) { f.error(p, sp.at, `\`${section.key}\`: the pin comment names no backticked text to find on line ${n}`); continue; }
    const text = readFileSync(attempt, 'utf8').split('\n')[n - 1] ?? '';
    // `…` in a pin stands for the rest of a long term
    const parts = sp.snippet.split('…').map((x) => x.trim()).filter(Boolean);
    if (!parts.every((x) => text.includes(x))) {
      f.error(p, sp.at, `\`${section.key}\` = ${n}: line ${n} of ${dir}/attempt/${sp.file} is "${text.trim()}", which does not hold \`${sp.snippet}\`; the attempt's lines moved: fix the answer and its pin together`);
      continue;
    }
    pinned++;
    console.log(`ok      ${p} [${section.key}] = ${n}: ${sp.file}:${n} holds \`${sp.snippet}\``);
  }
}
console.log(`checkpoint-lines: ${pinned} line-number answers checked in ${files.length} ANSWERS.toml files`);
process.exit(f.finish());
