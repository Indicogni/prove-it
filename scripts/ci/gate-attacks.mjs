#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Every recorded attack on a gate, a checkpoint spec or a capstone part must fail (AUTHORING §5.2,
// §7.10; DECISIONS/open-11-integrator-requests.md §5). An attack is a folder with a WHAT.md under
//   solutions/chapters/NN-*/gate/{mutants,cheats}/<X>/           graded as NN-gate
//   solutions/chapters/NN-*/gate/twin/{mutants,cheats}/<X>/      graded as NN-gate-twin
//   solutions/checkpoints/CPn-*/spec[/twin]/{mutants,cheats}/<X>/   graded as CPn-spec[-twin]
//   solutions/capstones/<name>/<part>/{mutants,cheats}/<X>/      graded as capstone-<name>-<part>
// Its files (all but WHAT.md) are copied over the shipped starter in a scratch copy of the
// course, `./prove --root <copy> check <ID>` runs, and the verdict must be "goal not met". The
// starter is restored before the next attack. In an item whose check.toml has a `mutation` key,
// `mutants/` holds the hand mutants that grade the learner's statement (§5.1 kind 4), not attacks,
// so only its `cheats/` are run. An attack whose WHAT.md starts "KNOWN SURVIVOR" records a gap
// with an open request; it is reported as a warning while it passes. The scratch copy lives under
// .prove-out/scratch/gate-attacks/.
//
//   node scripts/ci/gate-attacks.mjs [--only <ID prefix>] [--keep]
//
// Needs the engine built (`lake build`) and rsync. Exit 1 when an attack passes or cannot run.

import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, readdirSync, statSync, readFileSync, copyFileSync, rmSync, mkdirSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT, Findings, args } from './lib.mjs';

const a = args();
const only = a.opt('only');
const f = new Findings('gate-attacks');
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
const ls = (p) => (isDir(p) ? readdirSync(p).sort() : []);

/** [{ dir (attack folder, repo-relative), target (starter folder), id }] */
function attacks() {
  const out = [];
  const add = (base, target, id) => {
    const toml = join(ROOT, target, 'check.toml');
    const mutation = existsSync(toml) && /^\s*mutation\s*=/m.test(readFileSync(toml, 'utf8'));
    for (const kind of mutation ? ['cheats'] : ['mutants', 'cheats']) {
      for (const x of ls(join(ROOT, base, kind))) {
        const dir = join(base, kind, x);
        if (existsSync(join(ROOT, dir, 'WHAT.md'))) out.push({ dir, target, id });
      }
    }
  };
  for (const ch of ls(join(ROOT, 'solutions/chapters'))) {
    const nn = ch.slice(0, 2);
    add(`solutions/chapters/${ch}/gate`, `chapters/${ch}/gate`, `${nn}-gate`);
    add(`solutions/chapters/${ch}/gate/twin`, `chapters/${ch}/gate/twin`, `${nn}-gate-twin`);
  }
  for (const cp of ls(join(ROOT, 'solutions/checkpoints'))) {
    const n = cp.split('-')[0];
    add(`solutions/checkpoints/${cp}/spec`, `checkpoints/${cp}/spec`, `${n}-spec`);
    add(`solutions/checkpoints/${cp}/spec/twin`, `checkpoints/${cp}/spec/twin`, `${n}-spec-twin`);
  }
  for (const cap of ls(join(ROOT, 'solutions/capstones'))) {
    for (const part of ls(join(ROOT, 'solutions/capstones', cap))) {
      if (isDir(join(ROOT, 'capstones', cap, part))) add(`solutions/capstones/${cap}/${part}`, `capstones/${cap}/${part}`, `capstone-${cap}-${part}`);
    }
  }
  return out.filter((x) => !only || x.id.startsWith(only));
}

const list = attacks();
if (!list.length) { console.log('gate-attacks: no attacks found'); process.exit(0); }
const scratch = join(ROOT, '.prove-out', 'scratch', 'gate-attacks');
const copy = join(scratch, 'course');
mkdirSync(scratch, { recursive: true });
execFileSync('rsync', ['-a', '--delete', '--exclude', '.lake', '--exclude', '.git', '--exclude', 'dist', '--exclude', '.prove-out', '--exclude', 'node_modules', `${ROOT}/`, `${copy}/`]);

let failed = 0;
for (const x of list) {
  const files = ls(join(ROOT, x.dir)).filter((n) => n !== 'WHAT.md' && !isDir(join(ROOT, x.dir, n)));
  const placed = [];
  for (const n of files) {
    const dst = join(copy, x.target, n);
    placed.push({ dst, orig: join(ROOT, x.target, n) });
    copyFileSync(join(ROOT, x.dir, n), dst);
  }
  const run = () => spawnSync(join(ROOT, 'prove'), ['--root', copy, 'check', x.id], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' }, maxBuffer: 1 << 26 });
  let r = run();
  let out = `${r.stdout || ''}${r.stderr || ''}`;
  for (let k = 0; k < 2 && !/^goal |not passed yet|: passed/m.test(out); k++) {
    // no verdict at all (an engine rebuild under way): build, then run again
    spawnSync('lake', ['build'], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 26 });
    r = run();
    out = `${r.stdout || ''}${r.stderr || ''}`;
  }
  for (const p of placed) { if (existsSync(p.orig)) copyFileSync(p.orig, p.dst); else rmSync(p.dst, { force: true }); }
  const verdict = (out.match(/^(goal (not )?met[^\n]*|[^\n]*not passed yet[^\n]*|[^\n]*: passed[^\n]*)$/m) || [''])[0];
  const notMet = /goal not met|not passed yet|as expected: no|starter state/.test(out) && !/^goal met: pass/m.test(out);
  const known = /^KNOWN SURVIVOR\b/m.test(readFileSync(join(ROOT, x.dir, 'WHAT.md'), 'utf8'));
  if (!notMet && known && verdict) { f.warn(x.dir, 0, `${x.id}: known survivor, passes as its WHAT.md records (${verdict.slice(0, 80)})`); continue; }
  if (notMet) console.log(`ok      ${x.id}  ${relative(ROOT, join(ROOT, x.dir))}  ${verdict.slice(0, 120)}`);
  else { failed++; f.error(x.dir, 0, `${x.id}: the attack was not refused (${verdict || `no verdict; exit ${r.status}`})`); }
}
if (!a.flag('keep')) rmSync(copy, { recursive: true, force: true });
console.log(`gate-attacks: ${list.length} attacks run, ${list.length - failed} refused`);
process.exit(f.finish());
