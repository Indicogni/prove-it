// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the site's Mastery pre-flight (DECISIONS/open-site-mastery-preflight.md): set times with
// software and math variants, an optional chapter `part`, the drills page, a timed checkpoint, the
// mastery and coverage pages, and the long-goal warning of a lab opened on one declaration.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, cpSync, mkdirSync, writeFileSync, readFileSync, rmSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { partsMinutes } from '../lib/sets.mjs';
import * as lint from '../lib/lint.mjs';

const SITE = join(dirname(fileURLToPath(import.meta.url)), '..');
const BASE = 'learn/prove-it';

test('partsMinutes: a twin and a set of software and math variants are alternatives', () => {
  const part = (dir, minutes) => ({ dir, fm: minutes === undefined ? {} : { minutes } });
  const parts = [
    part('checkpoints/CP4-after-42/classify', 20),
    part('checkpoints/CP4-after-42/spec/software', 60),
    part('checkpoints/CP4-after-42/spec/math', 75),
    part('checkpoints/CP4-after-42/spec/software/twin', 60),
    part('checkpoints/CP4-after-42/spec/math/twin', 75),
    part('checkpoints/CP4-after-42/paper'),
  ];
  const t = partsMinutes(parts);
  assert.equal(t.minutes, 20 + 75);
  assert.deepEqual(t.untimed.map((d) => d.dir), ['checkpoints/CP4-after-42/paper']);
  // without variants, the old rule: every part but the twins
  assert.equal(partsMinutes([part('a/x', 10), part('a/y', 5), part('a/y/twin', 5)]).minutes, 15);
});

test('chapter front matter: part is required only when chapter.json has one', () => {
  const run = (fm, chapter) => {
    const errors = [];
    lint.lintChapterFrontMatter(fm, 'README.md', chapter, { error: (f, l, m) => errors.push(m), warn: () => {} });
    return errors;
  };
  const base = { chapter: 40, title: 'T', branch: 'mastery', package: 'core', skills: ['evidence'], gate: true };
  const ch = { chapter: '40', slug: '40-x', title: 'T', package: 'core', gate: true };
  assert.deepEqual(run(base, ch), []); // a Mastery chapter.json has no part
  assert.deepEqual(run({ ...base, part: '' }, { ...ch, part: '' }), []);
  assert.deepEqual(run({ ...base, part: '' }, ch), []);
  assert.match(run(base, { ...ch, part: 2 }).join('\n'), /missing front-matter key "part"/);
  assert.match(run({ ...base, part: 1 }, { ...ch, part: 2 }).join('\n'), /part 1 differs/);
});

/** The fixture course plus CP4, drills and a Mastery-like path, built into a temporary folder. */
let fx = null;
function fixture() {
  if (fx) return fx;
  const dir = mkdtempSync(join(tmpdir(), 'prove-it-mastery-'));
  process.on('exit', () => rmSync(dir, { recursive: true, force: true }));
  const root = join(dir, 'course');
  cpSync(join(SITE, 'test-fixtures', 'course'), root, { recursive: true });
  const put = (rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
  const part = (id, minutes, title) => `---\nid: ${id}\ntier: gate\nminutes: ${minutes}\nlesson: 98-01\n---\n# ${title}\n\nWrite the statement, then prove it.\n`;
  const paths = JSON.parse(readFileSync(join(root, 'site', 'paths.json'), 'utf8'));
  paths.checkpoints = { CP4: { after: '98', folder: 'checkpoints/CP4-after-98', timed_minutes: 120 } };
  paths.paths['mastery-fixture'] = { title: 'Mastery (fixture)', steps: [{ chapters: ['98'] }, { checkpoint: 'CP4' }, { drills: true }] };
  put('site/paths.json', JSON.stringify(paths, null, 1));
  put('checkpoints/CP4-after-98/README.md', '# Checkpoint 4: after chapter 98\n\nTimed: start the clock first. The time is {{time CP4}}.\n\n| Part | Folder |\n|---|---|\n| Classify | `classify/` |\n| Spec | `spec/software/` or `spec/math/` |\n');
  put('checkpoints/CP4-after-98/classify/QUESTIONS.md', '---\nid: CP4-classify\nminutes: 20\n---\n# Classify\n\nTen questions.\n');
  put('checkpoints/CP4-after-98/spec/software/README.md', part('CP4-spec-software', 60, 'Spec, software'));
  put('checkpoints/CP4-after-98/spec/math/README.md', part('CP4-spec-math', 75, 'Spec, mathematics'));
  put('checkpoints/CP4-after-98/spec/software/twin/README.md', part('CP4-spec-software-twin', 60, 'Spec, software twin'));
  put('drills/mastery/D1/README.md', '# Mastery drill D1\n\nTwo hours, a blank page.\n');
  put('drills/mastery/D1/software/README.md', part('D1-software', 120, 'D1, software'));
  put('drills/mastery/D1/math/README.md', part('D1-math', 110, 'D1, mathematics'));
  put('drills/mastery/D1/software/twin/README.md', part('D1-software-twin', 120, 'D1, software twin'));
  put('drills/reps/rw/README.md', part('rep-rw', 10, 'Rewrite with ← and at'));
  const out = join(dir, 'dist');
  const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--root', root, '--out', out], { encoding: 'utf8' });
  const page = (p) => { const f = join(out, BASE, p, 'index.html'); return existsSync(f) ? readFileSync(f, 'utf8') : ''; };
  fx = { r, out, page, log: r.stdout + r.stderr };
  return fx;
}

test('a timed checkpoint with variants: one variant counts, and the page names the clock', () => {
  const { r, page, log } = fixture();
  assert.equal(r.status, 0, log);
  const cp = page('checkpoints/CP4');
  assert.match(cp, /1 h 35 min, the sum of the parts’ own estimates, one variant of each part/);
  assert.match(cp, /Timed: 2 h, from <code>\.\/prove check --checkpoint 4 --start<\/code>/);
  assert.match(cp, /id="CP4-spec-software-twin"/);
});

test('the drills page: reps and mastery drills, one variant each, with short URLs and the path row', () => {
  const { r, out, page, log } = fixture();
  assert.equal(r.status, 0, log);
  const d = page('drills');
  assert.ok(d, 'the drills page is built');
  assert.match(d, /id="D1"/);
  assert.match(d, /Time: 2 h, one variant, software or math/);
  assert.match(d, /id="D1-math"/);
  assert.match(d, /Time: about 2 h 10 min: 10 min of reps, 2 h for the mastery drill/);
  const red = readFileSync(join(out, '_redirects'), 'utf8');
  const fwd = (id) => readFileSync(join(out, 'learn/prove-it/x', id, 'index.html'), 'utf8');
  assert.match(fwd('D1'), /content="0; url=\/learn\/prove-it\/drills\/#D1"/);
  assert.match(fwd('D1-software'), /content="0; url=\/learn\/prove-it\/drills\/#D1-software"/);
  const path = page('paths/mastery-fixture');
  assert.match(path, /<a href="\/learn\/prove-it\/drills\/">The drills<\/a> <span class="muted small">· about 2 h 10 min<\/span>/);
  assert.match(path, /Checkpoints, capstone and drills/);
});

test('the mastery page lists every item of a Mastery path, open until results are imported', () => {
  const { r, page, log } = fixture();
  assert.equal(r.status, 0, log);
  const m = page('mastery');
  assert.match(m, /data-mastery-path="mastery-fixture"/);
  // the fixture chapter has no gate, so criterion 1 lists none (the course's chapters do)
  assert.match(m, /1\. Every gate on the path, once without hint 3 or 4<\/h3><ul class="checklist"><\/ul>/);
  assert.match(m, /data-m="CP4" data-kind="set"/);
  assert.match(m, /data-m="D1" data-kind="set"/);
  assert.match(m, /data-third="98-/);
});

test('the coverage page: generated chapters, then where to go next', () => {
  const { r, page, log } = fixture();
  assert.equal(r.status, 0, log);
  const c = page('coverage');
  assert.match(c, /id="covers"/);
  assert.match(c, /id="where-next"/);
  assert.match(c, /href="https:\/\/leanprover-community\.github\.io\/mathematics_in_lean\/"/);
});

test('count lint: a code span naming a case or hypothesis is not a hand-typed number', () => {
  const errs = [];
  const rep = { error: (f, l, m) => errs.push(m), warn: () => {} };
  lint.lintProse('x.md', 'Neither `case1` nor `case4` calls a step lemma, so neither goal uses `h2`.\n', 1, rep);
  assert.deepEqual(errs.filter((m) => /hand-typed number/.test(m)), []);
  lint.lintProse('y.md', 'The proof leaves 3 goals.\n', 1, rep);
  assert.ok(errs.some((m) => /hand-typed number "3"/.test(m)), errs.join('\n'));
});

test('constructIndex: a constant in both registries keeps every package\'s introducing lesson', async () => {
  const { constructIndex, introducedBy } = await import('../lib/registry.mjs');
  const reg = (pkg, lesson) => ({ file: `constructs.${pkg}.json`, data: { package: pkg, entries: [{ id: 'setoid', constant: 'Setoid', introducedBy: [{ path: '*', lesson }] }] } });
  const idx = constructIndex({ regs: [reg('core', '41-00'), reg('math', '32-05')] });
  const e = idx.resolve('Setoid');
  assert.deepEqual(e.firsts.map((f) => f.lesson).sort(), ['32-05', '41-00']);
  assert.ok(introducedBy(e, '32-05'));
});

test('partsMinutes: a drill math variant under math/ is an alternative to the core software variant', () => {
  const part = (dir, minutes) => ({ dir, fm: { minutes } });
  assert.equal(partsMinutes([part('drills/mastery/D1/software', 120), part('math/drills/mastery/D1/math', 120), part('math/drills/mastery/D1/math/twin', 120)]).minutes, 120);
});
