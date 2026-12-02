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
//   node scripts/ci/evidence-check.mjs

import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { ROOT, listFiles, Findings } from './lib.mjs';

const f = new Findings('evidence-check');
const files = listFiles().filter((p) => /^(math\/)?solutions\//.test(p) && /\.lean$/.test(p) && (/\/residue\/[^/]+\.lean$/.test(p) || /Evidence\.lean$/.test(p)));
for (const p of files) {
  const r = spawnSync(join(ROOT, 'prove'), ['check', p], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' }, maxBuffer: 1 << 26 });
  const out = `${r.stdout || ''}${r.stderr || ''}`;
  if (/^goal met: pass/m.test(out)) console.log(`ok      ${p}`);
  else f.error(p, 0, `does not pass: ${(out.match(/^goal[^\n]*$/m) || [`exit ${r.status}`])[0]}`);
}
console.log(`evidence-check: ${files.length} evidence files`);
process.exit(f.finish());
