#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// A lesson is not ready while an item it sends the learner to is refused on its own reference
// (DECISIONS/open-23-ci-referenced-items-gate.md; open-24-engine-messages.md §4,
// open-26-gate-requests.md §2, open-capstone-policy-engine-requests.md §1). For every built lesson
// (a lessons/*.md file), this runs `./prove check <ID> --reference` on every item that names it:
// its exercises (README front matter `lesson:`), the gate and twin, the Mixed and AI items that name
// it, and the chapter's review (graded at the chapter's last lesson). It fails on a refusal by the
// tactic and construct policy (check 12) or by the axiom check (check 9), the two that a lesson's
// prose cannot fix. An item under an open blocking request may carry a dated exception in
// scripts/ci/referenced-items.exceptions.json (reviewed like code); a lapsed exception fails.
//
//   node scripts/ci/referenced-items.mjs [--core | --math] [--chapters 20,21] [--jobs N] [--shard K/N] [--list]
//
// --core / --math: one package only (the math package needs `cd math && lake exe cache get`;
// without it, math items are skipped with a note). Math items run one at a time
// (PROVE_MATH_JOBS=1: each uses several GB). --shard K/N (CI): the items in list order whose
// position is K modulo N, counted from 1. Exit 1 on any unexcused refusal.

import { spawn } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { cpus } from 'node:os';
import { ROOT, Findings, args, shardOpt } from './lib.mjs';
import { parseFrontMatter } from '../../site/lib/md.mjs';

const a = args();
const f = new Findings('referenced-items');
const onlyCore = a.flag('core');
const onlyMath = a.flag('math');
const chaptersOpt = (a.opt('chapters') || '').split(',').filter(Boolean);
const jobs = Number(a.opt('jobs')) || Math.max(1, Math.min(8, cpus().length - 1));
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
const ls = (p) => (isDir(p) ? readdirSync(p).sort() : []);
const fm = (p) => (existsSync(p) ? parseFrontMatter(readFileSync(p, 'utf8')).data || {} : {});

/** [{ id, lesson, dir, pkg }] for every graded item of the built chapters. */
function items() {
  const out = [];
  for (const [pkg, base] of [['core', 'chapters'], ['math', join('math', 'chapters')]]) {
    if ((onlyCore && pkg !== 'core') || (onlyMath && pkg !== 'math')) continue;
    for (const ch of ls(join(ROOT, base))) {
      const n = ch.slice(0, 2);
      if (chaptersOpt.length && !chaptersOpt.includes(n)) continue;
      const cdir = join(ROOT, base, ch);
      const lessons = ls(join(cdir, 'lessons')).filter((x) => x.endsWith('.md')).map((x) => `${n}-${x.slice(0, 2)}`);
      if (!lessons.length) continue;
      const last = lessons[lessons.length - 1];
      const add = (dir, fallbackId) => {
        if (!existsSync(join(dir, 'check.toml'))) return;
        const m = fm(join(dir, 'README.md'));
        const id = String(m.id || fallbackId || '');
        if (!id) return;
        out.push({ id, lesson: String(m.lesson || last), dir: relative(ROOT, dir), pkg, lessons });
      };
      for (const x of ls(join(cdir, 'exercises'))) add(join(cdir, 'exercises', x));
      add(join(cdir, 'gate'), `${n}-gate`);
      add(join(cdir, 'gate', 'twin'), `${n}-gate-twin`);
      add(join(cdir, 'review'), `${n}-review`);
      for (const x of ls(join(cdir, 'ai'))) add(join(cdir, 'ai', x), `${n}-ai${x.split('-')[0]}`);
    }
  }
  // only items whose lesson is a built lesson (a lesson page in the release)
  return out.filter((x) => x.lessons.includes(x.lesson));
}

const exFile = join(ROOT, 'scripts', 'ci', 'referenced-items.exceptions.json');
const exceptions = existsSync(exFile) ? JSON.parse(readFileSync(exFile, 'utf8')).exceptions || [] : [];
const today = new Date().toISOString().slice(0, 10);
for (const e of exceptions) {
  if (!e.id || !e.check || !e.until || !e.request) f.error('scripts/ci/referenced-items.exceptions.json', 0, `an exception needs id, check, until and request: ${JSON.stringify(e)}`);
  else if (e.until < today) f.error('scripts/ci/referenced-items.exceptions.json', 0, `the exception for ${e.id} (${e.check}) lapsed on ${e.until}; fix the item or renew it with a reviewed date (${e.request})`);
}
const excused = (id, check) => exceptions.some((e) => e.id === id && e.check === check && e.until >= today);

const mathReady = existsSync(join(ROOT, 'math', '.lake', 'packages', 'mathlib'));
const shard = shardOpt(a);
const list = items().filter((_, i) => shard.inShard(i));
if (a.flag('list')) { for (const x of list) console.log(`${x.lesson}  ${x.id}  ${x.dir}`); process.exit(0); }
const runnable = list.filter((x) => x.pkg === 'core' || mathReady);
if (list.length !== runnable.length) console.log(`referenced-items: ${list.length - runnable.length} math items skipped (the math package is not set up: cd math && lake exe cache get)`);

function run(x) {
  return new Promise((res) => {
    const env = { ...process.env, NO_COLOR: '1', PROVE_MATH_JOBS: '1' };
    const p = spawn(join(ROOT, 'prove'), ['check', x.id, '--reference'], { cwd: ROOT, env });
    let out = '';
    p.stdout.on('data', (d) => { out += d; });
    p.stderr.on('data', (d) => { out += d; });
    p.on('close', (code) => res({ x, code, out }));
  });
}

/** Refusals by check 12 (`policy:`) and check 9 (`axioms:`), as findings print them. */
const refusals = (out) => out.split('\n').map((l) => /^\s{2}(policy|axioms): (.*)$/.exec(l)).filter(Boolean).map((m) => ({ check: m[1], msg: m[2] }));

const queue = [...runnable.filter((x) => x.pkg === 'core')];
const mathQueue = runnable.filter((x) => x.pkg === 'math');
let bad = 0;
let done = 0;
const report = ({ x, code, out }) => {
  done++;
  const rs = refusals(out).filter((r) => !excused(x.id, r.check));
  const noVerdict = !/^goal |as expected|: passed/m.test(out);
  if (rs.length) {
    bad++;
    for (const r of rs) f.error(x.dir, 0, `${x.id} (lesson ${x.lesson}): ${r.check}: ${r.msg}`);
  } else if (noVerdict && code !== 0) {
    bad++;
    f.error(x.dir, 0, `${x.id} (lesson ${x.lesson}): no verdict (exit ${code}): ${out.trim().split('\n').slice(-2).join(' | ')}`);
  }
};
async function pool(q, n) {
  const workers = Array.from({ length: n }, async () => { while (q.length) report(await run(q.shift())); });
  await Promise.all(workers);
}
await pool(queue, jobs);
await pool(mathQueue, 1);
console.log(`referenced-items${shard.label}: ${done} items of ${new Set(runnable.map((x) => x.lesson)).size} lessons checked, ${bad} refused on policy or axioms`);
process.exit(f.finish());
