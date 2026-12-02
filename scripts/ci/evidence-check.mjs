#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Protected evidence files elaborate (DECISIONS/open-10-gate-builder.md §3.3). Maintainer
// evidence for an answer key lives in the protected mirror, never in `generated/`, so that the
// answer is not published: `solutions/**/residue/*.lean` (what a tactic leaves, pinned with
// `#guard_msgs`) and `solutions/**/*Evidence.lean` (checkpoint answer keys). `./prove check
// --all` grades items and references, not these files, so this step runs `./prove check <file>`
// on each and requires "goal met: pass". New evidence belongs in one of those two places.
//
// Programs: a protected `solutions/**/RUN.json` ({"file", "stdin", "first_line"}) names a
// reference whose `main` a capstone asks the learner to run (the stack-VM capstone's differential
// test, CURRICULUM §4.12 "an executable"); this step runs `lake env lean --run <file>` with that
// standard input and requires the first line of output, so the program is built and run in CI
// even though the learner's run is self-reported.
//
//   node scripts/ci/evidence-check.mjs

import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { readFileSync } from 'node:fs';
import { ROOT, listFiles, Findings } from './lib.mjs';

const f = new Findings('evidence-check');
const files = listFiles().filter((p) => /^(math\/)?solutions\//.test(p) && /\.lean$/.test(p) && (/\/residue\/[^/]+\.lean$/.test(p) || /Evidence\.lean$/.test(p)));
for (const p of files) {
  const r = spawnSync(join(ROOT, 'prove'), ['check', p], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' }, maxBuffer: 1 << 26 });
  const out = `${r.stdout || ''}${r.stderr || ''}`;
  if (/^goal met: pass/m.test(out)) console.log(`ok      ${p}`);
  else f.error(p, 0, `does not pass: ${(out.match(/^goal[^\n]*$/m) || [`exit ${r.status}`])[0]}`);
}
const runs = listFiles().filter((p) => /^(math\/)?solutions\//.test(p) && /\/RUN\.json$/.test(p));
for (const p of runs) {
  let spec;
  try { spec = JSON.parse(readFileSync(join(ROOT, p), 'utf8')); } catch (e) { f.error(p, 0, `does not parse: ${e.message}`); continue; }
  const r = spawnSync('lake', ['env', 'lean', '--run', spec.file], { cwd: ROOT, input: spec.stdin || '', encoding: 'utf8', maxBuffer: 1 << 26 });
  const first = (r.stdout || '').split('\n')[0];
  if (r.status === 0 && first === spec.first_line) console.log(`ok      ${spec.file} (run)`);
  else f.error(p, 0, `the program ${spec.file} printed "${first}" (exit ${r.status}), expected "${spec.first_line}"${r.stderr ? `: ${r.stderr.slice(0, 300)}` : ''}`);
}
console.log(`evidence-check: ${files.length} evidence files, ${runs.length} programs`);
process.exit(f.finish());
