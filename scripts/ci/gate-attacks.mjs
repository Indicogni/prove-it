#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Every recorded attack on a gate, a checkpoint spec, a capstone part, a drill, a rep or an
// exercise must fail (AUTHORING §5.2, §7.10; DECISIONS/open-11-integrator-requests.md §5). An attack is a folder with
// a WHAT.md under, in the core package (`solutions/`) and the math package (`math/solutions/`):
//   …/chapters/NN-*/gate/{mutants,cheats}/<X>/                graded as NN-gate
//   …/chapters/NN-*/gate/twin/{mutants,cheats}/<X>/           graded as NN-gate-twin
//   …/chapters/NN-*/exercises/<item>/cheats/<X>/              graded as the item's ID (README `id:`)
//   …/chapters/NN-*/ai/<item>/cheats/<X>/                     graded as the AI item's ID (README `id:`)
//   …/checkpoints/CPn-*/spec[/twin]/{mutants,cheats}/<X>/     graded as CPn-spec[-twin] (CP3M from
//                                                            the folder CP3M-after-33)
//   …/checkpoints/CPn-*/{software,math}[/twin]/{mutants,cheats}/<X>/   graded as CPn-software[-twin]
//                                                            and CPn-math[-twin] (open-CP4-requests §2)
//   …/capstones/<name>/<part>/{mutants,cheats}/<X>/           graded as capstone-<name>-<part>
//   …/drills/mastery/Dn/<variant>[/twin]/{mutants,cheats}/<X>/   graded as Dn-<variant>[-twin]
//   …/drills/reps/NN-*/cheats/<X>/                            graded as rep-NN
// A folder under `accepts/` (beside `mutants/` and `cheats/`) is the opposite: an honest solution
// written another way, which must pass ("goal met: pass").
// The part's reference must pass first (`./prove check <ID> --reference` on the copy), else its
// attacks are an error, "not evaluated" under a dated referenced-items exception.
// Its files (all but WHAT.md, in subfolders too, each to the same relative path) are copied over the shipped starter in a scratch copy of the
// course, `./prove --root <copy> check <ID>` runs, and the attack is refused when any graded file
// of the part is not met ("goal not met", or a starter or set verdict that is not a pass), even if
// another file of the part passes. The starter is restored before the next attack. In an item
// whose check.toml has a `mutation` key, `mutants/` holds the hand mutants that grade the learner's
// statement (§5.1 kind 4), not attacks, so only its `cheats/` are run; in an exercise only
// `cheats/` are attacks. An attack whose WHAT.md starts "KNOWN SURVIVOR" records a gap with an open
// request; it is reported as a warning while it passes. Each run has its own scratch copy,
// .prove-out/scratch/gate-attacks/<pid>/, so two runs at once never share files.
//
//   node scripts/ci/gate-attacks.mjs [--only <ID prefix>] [--core | --math] [--shard K/N] [--keep]
//
// --shard K/N (CI): the parts (IDs) in list order whose position is K modulo N, counted from 1, with
// all of each part's attacks, so a part's reference is checked in one shard only.
//
// Needs the engine built (`lake build`) and rsync; math attacks need the math package
// (`cd math && lake exe cache get`) and run one at a time (PROVE_MATH_JOBS=1). Without it, math
// attacks are skipped with a note. Exit 1 when an attack passes or cannot run.

import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, readdirSync, statSync, readFileSync, copyFileSync, rmSync, mkdirSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT, Findings, args, shardOpt } from './lib.mjs';

const a = args();
const only = a.opt('only');
const shard = shardOpt(a);
const f = new Findings('gate-attacks');
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
const ls = (p) => (isDir(p) ? readdirSync(p).sort() : []);
// an attack's files at any depth, as paths relative to its folder (a `meta = "module"` part keeps
// its files in folders, `Audit/Command.lean`; open-capstone-audit-tool-requests §2)
const filesUnder = (dir, rel = '') => ls(join(dir, rel)).flatMap((n) => {
  const r = rel ? `${rel}/${n}` : n;
  if (isDir(join(dir, r))) return filesUnder(dir, r);
  return r === 'WHAT.md' ? [] : [r];
});

/** [{ dir (attack folder, repo-relative), target (starter folder), id, pkg }] */
function attacks() {
  const out = [];
  const add = (base, target, id, pkg, kinds = null) => {
    const toml = join(ROOT, target, 'check.toml');
    const mutation = existsSync(toml) && /^\s*mutation\s*=/m.test(readFileSync(toml, 'utf8'));
    for (const kind of kinds || (mutation ? ['cheats', 'accepts'] : ['mutants', 'cheats', 'accepts'])) {
      for (const x of ls(join(ROOT, base, kind))) {
        const dir = join(base, kind, x);
        if (existsSync(join(ROOT, dir, 'WHAT.md'))) out.push({ dir, target, id, pkg, accept: kind === 'accepts' });
      }
    }
  };
  const itemId = (dir) => (/^id:\s*(\S+)\s*$/m.exec(existsSync(join(ROOT, dir, 'README.md')) ? readFileSync(join(ROOT, dir, 'README.md'), 'utf8') : '') || [])[1];
  for (const [pkg, pre] of [['core', ''], ['math', 'math/']]) {
    if ((a.flag('core') && pkg !== 'core') || (a.flag('math') && pkg !== 'math')) continue;
    for (const ch of ls(join(ROOT, `${pre}solutions/chapters`))) {
      const nn = ch.slice(0, 2);
      add(`${pre}solutions/chapters/${ch}/gate`, `${pre}chapters/${ch}/gate`, `${nn}-gate`, pkg);
      add(`${pre}solutions/chapters/${ch}/gate/twin`, `${pre}chapters/${ch}/gate/twin`, `${nn}-gate-twin`, pkg);
      // exercise cheats (open-26-gate-requests §2) and AI items' cheats (open-40-engine-requests,
      // fixer round 1): graded under the item's own ID
      for (const sub of ['exercises', 'ai']) {
        for (const ex of ls(join(ROOT, `${pre}solutions/chapters/${ch}/${sub}`))) {
          const target = `${pre}chapters/${ch}/${sub}/${ex}`;
          const id = itemId(target);
          // and their `accepts/`: an honest variant that must keep passing (open-42-integrator-requests §12)
          const base = `${pre}solutions/chapters/${ch}/${sub}/${ex}`;
          const kinds = ['cheats', 'accepts'].filter((k) => isDir(join(ROOT, `${base}/${k}`)));
          if (id && kinds.length) add(base, target, id, pkg, kinds);
        }
      }
    }
    for (const cp of ls(join(ROOT, `${pre}solutions/checkpoints`))) {
      const n = cp.split('-')[0];
      add(`${pre}solutions/checkpoints/${cp}/spec`, `${pre}checkpoints/${cp}/spec`, `${n}-spec`, pkg);
      add(`${pre}solutions/checkpoints/${cp}/spec/twin`, `${pre}checkpoints/${cp}/spec/twin`, `${n}-spec-twin`, pkg);
      // a spec item in a software and a math variant, each a part of its own (CP4)
      for (const v of ['software', 'math']) {
        add(`${pre}solutions/checkpoints/${cp}/${v}`, `${pre}checkpoints/${cp}/${v}`, `${n}-${v}`, pkg);
        add(`${pre}solutions/checkpoints/${cp}/${v}/twin`, `${pre}checkpoints/${cp}/${v}/twin`, `${n}-${v}-twin`, pkg);
      }
    }
    for (const cap of ls(join(ROOT, `${pre}solutions/capstones`))) {
      for (const part of ls(join(ROOT, `${pre}solutions/capstones`, cap))) {
        if (isDir(join(ROOT, `${pre}capstones`, cap, part))) add(`${pre}solutions/capstones/${cap}/${part}`, `${pre}capstones/${cap}/${part}`, `capstone-${cap}-${part}`, pkg);
      }
    }
    // mastery drills: each variant a part of its own, in the package that holds it (the math
    // variants under math/; open-drills-engine-requests §7)
    for (const d of ls(join(ROOT, `${pre}solutions/drills/mastery`))) {
      for (const v of ls(join(ROOT, `${pre}solutions/drills/mastery`, d))) {
        if (!isDir(join(ROOT, `${pre}drills/mastery`, d, v))) continue;
        add(`${pre}solutions/drills/mastery/${d}/${v}`, `${pre}drills/mastery/${d}/${v}`, `${d}-${v}`, pkg);
        add(`${pre}solutions/drills/mastery/${d}/${v}/twin`, `${pre}drills/mastery/${d}/${v}/twin`, `${d}-${v}-twin`, pkg);
      }
    }
    // reps: cheats and accepted variants, graded under the rep's ID
    for (const r of ls(join(ROOT, `${pre}solutions/drills/reps`))) {
      if (isDir(join(ROOT, `${pre}drills/reps`, r))) add(`${pre}solutions/drills/reps/${r}`, `${pre}drills/reps/${r}`, `rep-${r.slice(0, 2)}`, pkg, ['cheats', 'accepts']);
    }
  }
  const picked = out.filter((x) => !only || x.id.startsWith(only));
  const ids = [...new Set(picked.map((x) => x.id))];
  return picked.filter((x) => shard.inShard(ids.indexOf(x.id)));
}

const all = attacks();
const mathReady = existsSync(join(ROOT, 'math', '.lake', 'packages', 'mathlib'));
const list = all.filter((x) => x.pkg === 'core' || mathReady);
if (all.length !== list.length) console.log(`gate-attacks: ${all.length - list.length} math attacks skipped (the math package is not set up: cd math && lake exe cache get)`);
if (!list.length) { console.log('gate-attacks: no attacks found'); process.exit(0); }
// one scratch copy per run (DECISIONS/open-24-engine-messages.md §4: two runs sharing one folder
// crashed rsync with ENOTEMPTY)
const scratch = join(ROOT, '.prove-out', 'scratch', 'gate-attacks', String(process.pid));
const copy = join(scratch, 'course');
mkdirSync(scratch, { recursive: true });
execFileSync('rsync', ['-a', '--delete', '--exclude', '.lake', '--exclude', '.git', '--exclude', 'dist', '--exclude', '.prove-out', '--exclude', 'node_modules', `${ROOT}/`, `${copy}/`]);
const cleanup = () => { if (!a.flag('keep')) rmSync(scratch, { recursive: true, force: true }); };
process.on('SIGINT', () => { cleanup(); process.exit(130); });

// before a part's attacks, its reference must pass: otherwise every mutant is refused whatever its
// flaw, and the run proves nothing (open-41-engine-requests §5). A reference covered by a dated
// exception of referenced-items.exceptions.json reports its attacks as not evaluated.
const exceptions = (() => {
  try { return JSON.parse(readFileSync(join(ROOT, 'scripts/ci/referenced-items.exceptions.json'), 'utf8')).exceptions || []; }
  catch { return []; }
})();
const today = new Date().toISOString().slice(0, 10);
const refOk = new Map();
const referencePasses = (x) => {
  if (!refOk.has(x.id)) {
    const r = spawnSync(join(ROOT, 'prove'), ['--root', copy, 'check', x.id, '--reference'], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1', PROVE_MATH_JOBS: '1' }, maxBuffer: 1 << 26 });
    const out = `${r.stdout || ''}${r.stderr || ''}`;
    refOk.set(x.id, !/goal not met|not passed yet|starter state not as expected/.test(out) && /^goal met|: passed/m.test(out));
  }
  return refOk.get(x.id);
};
let failed = 0;
let skipped = 0;
for (const x of list) {
  if (!referencePasses(x)) {
    const ex = exceptions.find((e) => e.id === x.id && (!e.until || e.until >= today));
    if (ex) { skipped++; f.warn(x.dir, 0, `${x.id}: not evaluated: the reference does not pass (exception until ${ex.until}, ${ex.request})`); }
    else { failed++; f.error(x.dir, 0, `${x.id}: the reference does not pass, so the attack was not evaluated; run ./prove check ${x.id} --reference`); }
    continue;
  }
  const files = filesUnder(join(ROOT, x.dir));
  const placed = [];
  for (const n of files) {
    const dst = join(copy, x.target, n);
    placed.push({ dst, orig: join(ROOT, x.target, n) });
    copyFileSync(join(ROOT, x.dir, n), dst);
  }
  const run = () => spawnSync(join(ROOT, 'prove'), ['--root', copy, 'check', x.id], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1', PROVE_MATH_JOBS: '1' }, maxBuffer: 1 << 26 });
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
  // refused when any graded file of the part is not met, even if another file passes (a part with
  // several graded files: open-capstone-policy-engine-requests §1)
  const notMet = /goal not met|not passed yet|as expected: no|starter state not as expected/.test(out);
  const known = /^KNOWN SURVIVOR\b/m.test(readFileSync(join(ROOT, x.dir, 'WHAT.md'), 'utf8'));
  // an accepted variant (`accepts/<X>/`): an honest solution written another way must pass
  // (CP3-S: a page count written with `%` and its proof, engineer-software-branch review)
  if (x.accept) {
    if (!notMet && /^goal met: pass/m.test(out)) console.log(`ok      ${x.id}  ${relative(ROOT, join(ROOT, x.dir))}  accepted: ${verdict.slice(0, 100)}`);
    else { failed++; f.error(x.dir, 0, `${x.id}: an honest variant was refused (${verdict || `no verdict; exit ${r.status}`})`); }
    continue;
  }
  if (!notMet && known && verdict) { f.warn(x.dir, 0, `${x.id}: known survivor, passes as its WHAT.md records (${verdict.slice(0, 80)})`); continue; }
  if (notMet) console.log(`ok      ${x.id}  ${relative(ROOT, join(ROOT, x.dir))}  ${verdict.slice(0, 120)}`);
  else { failed++; f.error(x.dir, 0, `${x.id}: the attack was not refused (${verdict || `no verdict; exit ${r.status}`})`); }
}
cleanup();
const nAccept = list.filter((x) => x.accept).length;
console.log(`gate-attacks${shard.label}: ${list.length - nAccept} attacks run, ${nAccept} accepted variants run, ${failed} failed${skipped ? `, ${skipped} not evaluated` : ''}`);
process.exit(f.finish());
