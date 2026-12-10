// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the site fixes of the Mastery review (2026-12-09): no redirect loops, Previous and Next
// on checkpoint and drills pages, the step lists course.json carries, the course map's per-lesson
// path filter, a path with variants (path_choice) on its path page and on /mastery/, the transfer
// probes' recorder, the Tactic Predictor's dead end, the Blueprint encoding, the trace marks in
// code fences, and the route lint's warnings for a further variant.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, cpSync, mkdirSync, writeFileSync, readFileSync, rmSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import * as lint from '../lib/lint.mjs';
import { render } from '../lib/md.mjs';
import { emojiWords, hasEmoji, UNICODE } from '../lib/lean-highlight.mjs';

const SITE = join(dirname(fileURLToPath(import.meta.url)), '..');
const BASE = 'learn/prove-it';
const CH = '98-fixture-every-block';

/** The fixture course with CP4 (and its probes), drills, a Mastery path and a path with variants. */
function build(mutate) {
  const dir = mkdtempSync(join(tmpdir(), 'prove-it-mreview-'));
  const root = join(dir, 'course');
  cpSync(join(SITE, 'test-fixtures', 'course'), root, { recursive: true });
  const put = (rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
  const part = (id, minutes, title) => `---\nid: ${id}\ntier: gate\nminutes: ${minutes}\nlesson: 98-01\n---\n# ${title}\n\nWrite the statement, then prove it.\n`;
  const paths = JSON.parse(readFileSync(join(root, 'site', 'paths.json'), 'utf8'));
  paths.checkpoints = { CP4: { after: '98', folder: 'checkpoints/CP4-after-98', timed_minutes: 120 } };
  paths.paths['mastery-fixture'] = { title: 'Mastery (fixture)', steps: [{ path: 'fixture' }, { checkpoint: 'CP4' }, { drills: true }] };
  paths.paths['mastery-choice'] = { title: 'Mastery (choice)', steps: [{ path_choice: ['fixture', 'essentials'], closure: true }, { checkpoint: 'CP4' }, { drills: true }] };
  put('site/paths.json', JSON.stringify(paths, null, 1));
  put('checkpoints/CP4-after-98/README.md', '# Checkpoint 4: after chapter 98\n\nTimed: start the clock first. The time is {{time CP4}}.\n\n| Part | Folder |\n|---|---|\n| Probes | `transfer/` |\n| Spec | `spec/software/` |\n');
  put('checkpoints/CP4-after-98/transfer/PROBES.md', '---\nid: CP4-transfer\ntier: checkpoint\nminutes: 5\nlesson: 98-01\n---\n# Probes\n\nDo these first.\n\n## Probe 1\n\nWhich one?\n\n## Probe 2\n\nAnd this one?\n');
  put('checkpoints/CP4-after-98/spec/software/README.md', part('CP4-spec-software', 60, 'Spec, software'));
  put('drills/mastery/D1/README.md', '# Mastery drill D1\n\nTwo hours, a blank page.\n');
  put('drills/mastery/D1/software/README.md', part('D1-software', 120, 'D1, software'));
  put('drills/reps/rw/README.md', '---\nid: rep-01\ntier: rep\nminutes: 10\nlesson: 98-01\n---\n# rep-01: rewrite with ← and at\n\nOne rewrite.\n');
  if (mutate) mutate(root, put);
  const out = join(dir, 'dist');
  const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--root', root, '--out', out], { encoding: 'utf8' });
  const page = (p) => { const f = join(out, BASE, p, 'index.html'); return existsSync(f) ? readFileSync(f, 'utf8') : ''; };
  return { r, dir, out, page, log: r.stdout + r.stderr, done: () => rmSync(dir, { recursive: true, force: true }) };
}
let fx = null;
const fixture = () => { if (!fx) { fx = build(); process.on('exit', () => fx.done()); } return fx; };

test('_redirects: no row sends a page to itself, and the drills page is reachable', () => {
  const { r, out, log } = fixture();
  assert.equal(r.status, 0, log);
  const red = readFileSync(join(out, '_redirects'), 'utf8');
  for (const l of red.split('\n').filter(Boolean)) { const [a, b] = l.split(' '); assert.notEqual(a, b.split('#')[0], l); }
  assert.match(red, /^\/learn\/prove-it\/drills \/learn\/prove-it\/drills\/ 301$/m);
  assert.doesNotMatch(red, /^\/learn\/prove-it\/drills\/ /m);
});

test('_redirects lint: a row that redirects a page the build writes fails the build', () => {
  const b = build((root, put) => put('site/redirects.old.json', JSON.stringify({ '/learn/prove-it/progress/': '/learn/prove-it/review/' })));
  try {
    assert.equal(b.r.status, 1, b.log);
    assert.match(b.log, /\/learn\/prove-it\/progress\/ is a page the build writes, but a row redirects it/);
  } finally { b.done(); }
});

test('checkpoint and drills pages carry Previous and Next along the path, and course.json the steps', () => {
  const { r, out, page, log } = fixture();
  assert.equal(r.status, 0, log);
  const cp = page('checkpoints/CP4');
  assert.match(cp, /<nav class="pn" aria-label="Previous and next" data-what="checkpoint"/);
  assert.match(cp, /<a class="prev" href="\/learn\/prove-it\/98-fixture-every-block\/01-every-block\/">/);
  assert.match(cp, /<a class="next" href="\/learn\/prove-it\/drills\/"><span class="lbl">Next<\/span>The drills/);
  const d = page('drills');
  assert.match(d, /data-what="drills"/);
  assert.match(d, /<a class="prev" href="\/learn\/prove-it\/checkpoints\/CP4\/">/);
  const course = JSON.parse(readFileSync(join(out, BASE, 'assets/data/course.json'), 'utf8'));
  const mf = course.paths.find((p) => p.name === 'mastery-fixture');
  assert.deepEqual(mf.steps.both.slice(-2), ['CP4', 'drills']);
  assert.deepEqual(course.sets.CP4.done, [['CP4']]);
  assert.deepEqual(course.sets.drills.done, [['D1'], ['D2']]);
  assert.equal(course.sets.drills.href, '/learn/prove-it/drills/');
  // the rep's title starts with its id, which the page shows once
  assert.match(d, /<span class="lid">rep-01<\/span> rewrite with/);
});

test('the course map tags every lesson with its paths; a path with variants shows both routes', () => {
  const { r, out, page, log } = fixture();
  assert.equal(r.status, 0, log);
  assert.match(page(''), /<li data-lesson="98-01" data-paths="[^"]*\bfixture\b[^"]*"/);
  const course = JSON.parse(readFileSync(join(out, BASE, 'assets/data/course.json'), 'utf8'));
  const mc = course.paths.find((p) => p.name === 'mastery-choice');
  assert.deepEqual(mc.variants.map((v) => v.via), ['fixture', 'essentials']);
  const pp = page('paths/mastery-choice');
  assert.match(pp, /Two ways in/);
  assert.match(pp, /<fieldset class="via-pick" data-via-for="mastery-choice" hidden>/);
  const m = page('mastery');
  assert.match(m, /data-mastery-path="mastery-choice"[^>]* data-vias="fixture essentials"/);
  assert.match(m, /Checkpoint <a href="\/learn\/prove-it\/checkpoints\/CP4\/">CP4<\/a> \(take it timed: <code>\.\/prove check --checkpoint 4 --start<\/code>\)/);
  // the Mastery path cards name the drills
  assert.match(page('paths'), /<li>drills D1, D2<\/li>/);
});

test('a checkpoint with transfer probes gets a recorder for each probe, and the mastery page counts them', () => {
  const { r, page, log } = fixture();
  assert.equal(r.status, 0, log);
  assert.match(page('checkpoints/CP4'), /<div class="probe-rec" data-probes="CP4" data-n="2" hidden><\/div>/);
  assert.match(page('mastery'), /5\. Calibration and transfer, shown and never gated/);
});

test('Tactic Predictor: a model marks a recorded progress as a dead end; anything else fails the build', () => {
  const model = (de) => JSON.stringify({ v: 1, anchors: [{ anchor: 's2', candidates: ['rcases h with hp | hq', 'left', 'right', 'constructor', 'exact h', 'assumption'], dead_ends: de }] });
  const good = build((root, put) => put(`labs/models/tactic-predictor/${CH}/examples/OrSwap.json`, model({ left: 'Lean accepts it, and q is out of reach.' })));
  try {
    assert.equal(good.r.status, 0, good.log);
    const data = JSON.parse(readFileSync(join(good.out, BASE, `assets/data/tactic-predictor/${CH}/examples/OrSwap.json`), 'utf8'));
    const c = data.anchors[0].candidates.find((x) => x.tactic === 'left');
    assert.equal(c.result, 'dead-end');
    assert.match(c.why, /out of reach/);
    assert.match(good.page(`${CH}/01-every-block`), /<p class="tp-res r-dead-end"><span class="g" aria-hidden="true">↛<\/span> a dead end/);
  } finally { good.done(); }
  const bad = build((root, put) => put(`labs/models/tactic-predictor/${CH}/examples/OrSwap.json`, model({ 'exact h': 'no', nope: 'x' })));
  try {
    assert.equal(bad.r.status, 1, bad.log);
    assert.match(bad.log, /"exact h" is a dead end only if Lean accepted it and left goals; Lean recorded error/);
    assert.match(bad.log, /dead_ends names "nope", which is not a candidate/);
  } finally { bad.done(); }
});

test('code fences: Lean\'s trace marks show as words, the copy keeps them, and a note beside the copy says so', () => {
  const marks = '✅️ step\n❌️ step\n\u{1F4A5}️ step';
  assert.ok(hasEmoji(marks));
  assert.equal(emojiWords(marks).match(/class="emo-w"/g).length, 3);
  assert.match(emojiWords(marks), /\[ok\][\s\S]*\[failed\][\s\S]*\[error\]/);
  const html = render('```text\n' + marks + '\n```', {});
  assert.match(html, /class="code-note muted small">the copy keeps Lean’s marks/);
  assert.match(html, /data-src="✅️ step/);
  assert.doesNotMatch(render('```text\nplain\n```', {}), /code-note/);
});

test('reading table: the glyphs of Gate 43 and its twin have readings and inputs', () => {
  const row = (g) => UNICODE.find((x) => x[0] === g);
  assert.deepEqual(row('ᵢ').slice(0, 3), ['ᵢ', '\\_i', 'subscript i']);
  assert.deepEqual(row('∈ᵢ').slice(0, 3), ['∈ᵢ', '\\in\\_i', 'is in the range']);
  assert.deepEqual(row('≺').slice(0, 3), ['≺', '\\prec', 'comes before']);
});

test('route lint: a back-reference off a soft route (a further variant) warns, off a hard route fails', () => {
  const run = (soft) => {
    const rep = new lint.Report();
    lint.lintRouteRefs('f.md', 'As {{lesson 09-01}} showed.\n', 1, '44-01', [{ name: 'p through x (both lens)', ids: ['44-01'], soft }], rep);
    return rep;
  };
  assert.equal(run(true).errors.length, 0);
  assert.equal(run(true).warnings.length, 1);
  assert.equal(run(false).errors.length, 1);
});

test('Blueprint graphs follow §3.5: sorry dotted and muted, blocked solid in the accent', () => {
  const css = readFileSync(join(SITE, 'assets', 'figures.css'), 'utf8');
  assert.match(css, /\.bp-node\.st-sorry \{ border-style: dotted; border-color: var\(--muted\); \}/);
  assert.match(css, /\.bp-node\.st-blocked \{ border-style: solid; border-color: var\(--accent\); \}/);
  const viewer = readFileSync(join(SITE, 'assets', 'labs', 'blueprint-viewer.js'), 'utf8');
  assert.doesNotMatch(viewer, /bp-count/, 'one stage label: the stage heading');
});

test('constructIndex: a notation entry in both registries is listed once, with every package\'s introducing lesson', async () => {
  const { constructIndex } = await import('../lib/registry.mjs');
  const reg = (pkg, lesson) => ({ file: `constructs.${pkg}.json`, data: { package: pkg, entries: [{ id: 'noncomputable', constant: null, introducedBy: [{ path: '*', lesson }] }] } });
  const idx = constructIndex({ regs: [reg('core', '41-03'), reg('math', '31-02')] });
  assert.equal(idx.notation.length, 1);
  assert.deepEqual(idx.notation[0].firsts.map((f) => f.lesson).sort(), ['31-02', '41-03']);
});
