#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The audit-tool capstone's test files pin reports that the course's own `#audit` produced, so a
// mistake in the reference would become the expected answer (audit-tool capstone review;
// CURRICULUM §4.12: the tool's output is "compared against `./prove axioms`"). This step checks the
// pins against tools the capstone does not write: for each fixture in
// solutions/capstones/audit-tool/tool/fixtures/, a plain copy without `#audit` (and without
// `import Audit.Command` and `@[audited]`) goes to a scratch folder; `./prove axioms` on it must
// list, for every audited theorem, the axioms of its pinned `axioms:` line, and the advice of
// `./prove ai-check` on it must name exactly the hypotheses of its pinned `unused hypotheses:`
// line (the check BRIEF.md, "Unused", says `ai-check` makes). The vacuity line has no outside
// oracle; the fixtures' own docstrings say why each theorem is or is not vacuous.
//
//   node scripts/ci/audit-tool-oracle.mjs

import { spawnSync } from 'node:child_process';
import { readdirSync, readFileSync, writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, Findings } from './lib.mjs';

const DIR = 'solutions/capstones/audit-tool/tool/fixtures';
const f = new Findings('audit-tool-oracle');
const scratch = join(ROOT, '.prove-out', 'scratch', 'audit-tool-oracle', String(process.pid));
mkdirSync(scratch, { recursive: true });

const prove = (...args) => {
  const r = spawnSync(join(ROOT, 'prove'), args, { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' }, maxBuffer: 1 << 26 });
  return `${r.stdout || ''}${r.stderr || ''}`;
};
const list = (s) => (s.trim() === 'none' ? [] : s.split(',').map((x) => x.trim()).filter(Boolean));
const same = (a, b) => JSON.stringify([...a].sort()) === JSON.stringify([...b].sort());

let pins = 0;
for (const n of readdirSync(join(ROOT, DIR)).filter((x) => x.endsWith('.lean')).sort()) {
  const text = readFileSync(join(ROOT, DIR, n), 'utf8');
  const rel = `${DIR}/${n}`;
  // the pinned reports: every chunk of a doc comment above `#guard_msgs in` that is a report
  const want = new Map();
  for (const m of text.matchAll(/\/--\n((?:(?!-\/)[\s\S])*?)-\/\n#guard_msgs in\n/g)) {
    for (const chunk of m[1].split(/\n---\n/)) {
      const name = (chunk.match(/^(?:info|error): (\S+)\n {2}statement:/) || [])[1];
      if (!name) continue;
      const axioms = list((chunk.match(/\n {2}axioms: (.*)/) || ['', 'none'])[1]);
      const unused = list((chunk.match(/\n {2}unused hypotheses: (.*)/) || ['', 'none'])[1]);
      want.set(name, { axioms, unused });
    }
  }
  // the plain copy: no import of the tool, no `#audit`, no attribute; other guarded commands stay
  const plain = text
    .replace(/^import Audit\.Command\n/m, '')
    .replace(/\/--\n(?:(?!-\/)[\s\S])*?-\/\n#guard_msgs in\n(#audit[^\n]*|@\[audited\] def[^\n]*)\n/g, '')
    .replace(/\/--\n(?:(?!-\/)[\s\S])*?-\/\n#guard_msgs in\n/g, '')
    .replace(/@\[audited\] /g, '');
  const copy = join(scratch, n);
  writeFileSync(copy, plain);
  const axOut = prove('axioms', copy);
  const aiOut = prove('ai-check', copy);
  const gotAx = new Map();
  // `theorem N: axioms: a, b (within the allow-list)`, `… (outside the allow-list (…): x)`, `… (uses sorry)`
  for (const m of axOut.matchAll(/^theorem (\S+): axioms: (.*)$/gm)) gotAx.set(m[1], list(m[2].split(' (')[0]));
  const gotUnused = new Map();
  for (const m of aiOut.matchAll(/unused hypothesis `([^`]+)` in `([^`]+)`/g)) gotUnused.set(m[2], [...(gotUnused.get(m[2]) || []), m[1]]);
  for (const [name, w] of want) {
    pins++;
    if (!gotAx.has(name)) f.error(rel, 0, `\`./prove axioms\` lists no theorem ${name} in the plain copy of the fixture`);
    else if (!same(gotAx.get(name), w.axioms)) f.error(rel, 0, `${name}: pinned axioms ${w.axioms.join(', ') || 'none'}, \`./prove axioms\` lists ${gotAx.get(name).join(', ') || 'none'}`);
    const u = gotUnused.get(name) || [];
    if (!same(u, w.unused)) f.error(rel, 0, `${name}: pinned unused hypotheses ${w.unused.join(', ') || 'none'}, \`./prove ai-check\` advises ${u.join(', ') || 'none'}`);
  }
}
rmSync(scratch, { recursive: true, force: true });
console.log(`audit-tool-oracle: ${pins} pinned reports compared with ./prove axioms and ./prove ai-check`);
process.exit(f.finish());
