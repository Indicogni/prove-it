// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the site requests of the spine build (DECISIONS/triage-spine.md, site rows) and the
// site actions of DECISIONS/0006: node --test site/test/

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { glyphs, codeGlyphs, highlightLean, readingAt } from '../lib/lean-highlight.mjs';
import { parseFrontMatter, render, renderInline, parseCommit, titleHtml, titleText } from '../lib/md.mjs';
import { parseStates, theoremTally } from '../lib/state-parse.mjs';
import { goalHtml, parseLabels, stepsHtml } from '../lib/goal.mjs';
import { validateFigure, figureWarnings, goalTreeSvg, wrapGoal, courseMapSvg, spineSvg } from '../lib/figgen.mjs';
import { pinnedTraces, parseTrace, instanceTreeSvg } from '../lib/instances.mjs';
import { checkQuantModel } from '../lib/quant.mjs';
import * as lint from '../lib/lint.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');

test('front matter: quoted flow items may hold commas, brackets and braces (open-02-01)', () => {
  const r = parseFrontMatter('---\nconstructs: [structure, "{ x := … }", "⟨hp, hq⟩", {α}, @f, "#[…]", a[i]?, >>=]   # c\nrecall: [02-01-a|02-00-b, 01-04-b]\ntitle: The #check command\n---\nb');
  assert.deepEqual(r.errors, []);
  assert.deepEqual(r.data.constructs, ['structure', '{ x := … }', '⟨hp, hq⟩', '{α}', '@f', '#[…]', 'a[i]?', '>>=']);
  assert.deepEqual(r.data.recall, ['02-01-a|02-00-b', '01-04-b']);
  assert.equal(r.data.title, 'The #check command');
  for (const bad of ['a: [x, [y]]', 'a: [x, ]', 'a: ["x" y]', 'a: ["x]']) assert.ok(parseFrontMatter(`---\n${bad}\n---\n`).errors.length, bad);
});

const fm = (extra) => ({ id: '01-02', title: 'T', minutes: 30, track: 'core', branch: 'spine', lane: 'none', explain: 'proof', introduces: [], constructs: [], requires: [], lens: 'both', lab: 'none', figures: [], recall: [], skills: ['s'], milestone: 0, ...extra });
const cfg = { labs: [] };

test('construct cap: the registry decides what counts; the fast lane is bounded by the lessons it replaces (0006 #3)', () => {
  const counts = new Map([['Nat', false], ['Int', false], ['true', false], ['#check', true], ['/', true]]);
  const items = ['Nat', 'Int', 'true', '#check', '/', '-', '<', '≤', 'Nat.add_zero'];
  let r = new lint.Report();
  lint.lintLessonFrontMatter(fm({ constructs: items }), 'f', '01-02', cfg, { title: 'T', track: 'core', branch: 'spine', constructs: items, introduces: [] }, r, { counts });
  assert.ok(!r.errors.some((e) => /at most six/.test(e.msg)), r.errors.map((e) => e.msg).join('\n'));
  r = new lint.Report();
  const eight = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'Nat'];
  lint.lintLessonFrontMatter(fm({ constructs: eight }), 'f', '01-02', cfg, { title: 'T', track: 'core', branch: 'spine', constructs: eight, introduces: [] }, r, { counts });
  assert.match(r.errors.map((e) => e.msg).join('\n'), /found 7: a, b, c, d, e, f, g/);
  // A fast-lane lesson: no cap, but only what 01-01 to 01-05 introduce.
  r = new lint.Report();
  const lane = { title: 'T', track: 'core', branch: 'spine', lane: 'math-fast', constructs: [...eight, 'zz'], introduces: [] };
  lint.lintLessonFrontMatter(fm({ id: '01-00', lane: 'math-fast', constructs: [...eight, 'zz'] }), 'f', '01-00', cfg, lane, r, { counts, replaced: [{ id: '01-01', constructs: eight }] });
  const msgs = r.errors.map((e) => e.msg).join('\n');
  assert.doesNotMatch(msgs, /at most six/);
  assert.match(msgs, /not among them: zz/);
  // The mismatch message names the difference.
  r = new lint.Report();
  lint.lintLessonFrontMatter(fm({ constructs: ['a', 'b'] }), 'f', '01-02', cfg, { title: 'T', track: 'core', branch: 'spine', constructs: ['a', 'c'], introduces: [] }, r, { counts });
  assert.match(r.errors.map((e) => e.msg).join('\n'), /missing "c"; not in the schedule "b"/);
});

test('number commits: per-value bands, exact answers, optional close and untagged other (open-00 §19, open-01-number-commit-close)', () => {
  const c = parseCommit('id: b\nkind: number\nprompt: p\nanswer: 2\nexact: true\nband: exact | Right.\nband: =3 | Three counts both branches. | misc=M1\nband: low | l | misc=M1\nband: high | h | misc=M1\nband: other | Several beliefs.', 1);
  assert.equal(c.exact, true);
  assert.deepEqual(c.values.map((v) => v.value), [3]);
  const html = render('```commit\nid: b\nkind: number\nprompt: p\nanswer: 2\nexact: true\nband: exact | Right.\nband: =3 | Three. | misc=M1\nband: low | l | misc=M1\nband: high | h | misc=M1\nband: other | o\n```\n', {});
  assert.match(html, /data-exact=""/);
  assert.match(html, /data-for="=3"><dt>If you said 3/);
});

test('titles: code spans render as <code> on pages and as plain text elsewhere (open-09-title-backticks)', () => {
  assert.equal(titleText('`rw` is find-and-replace'), 'rw is find-and-replace');
  assert.match(titleHtml('`rw` is find-and-replace'), /^<code>rw<\/code> is find-and-replace$/);
});

test('glyph readings follow context: · and ← (open-00 §11, open-03-dot-gloss, open-02-06 §4)', () => {
  assert.match(renderInline('41·41 and Chapter 01 · Values'), /41<span class="u"><span aria-hidden="true">·<\/span><span class="vh"> times /);
  assert.doesNotMatch(renderInline('Chapter 01 · Values'), /focus on the next goal/);
  assert.match(codeGlyphs('(· + 1)'), /the argument of this small function/);
  assert.match(highlightLean('  · omega'), /focus on the next goal/);
  assert.match(highlightLean('rw [← h]'), /from, rewriting right to left/);
  assert.match(highlightLean('let x ← get'), /<span class="vh"> from <\/span>/);
  assert.equal(readingAt('a · b', 2, false), null);
  assert.match(glyphs('a ∣ b'), /class="u u-mid"/);
});

const failedDecl = { v: 1, decl: 'D.t', steps: [
  { decl: 'D.t', anchor: 's1', tactic: 'split', range: [1, 2, 1, 7], before: [{ mvar: 'g1', hyps: [], target: 'P', text: '⊢ P' }], after: [{ mvar: 'g2', case: 'isTrue', hyps: [], target: 'A', text: 'case isTrue\n⊢ A' }, { mvar: 'g3', case: 'isFalse', hyps: [], target: 'B', text: 'case isFalse\n⊢ B' }] },
  { decl: 'D.t', anchor: 's2', tactic: 'omega', failed: true, range: [2, 4, 2, 9], before: [{ mvar: 'g2', case: 'isTrue', hyps: [], target: 'A', text: 'case isTrue\n⊢ A' }], after: [] },
  { decl: 'D.t', anchor: 's3', tactic: 'omega', range: [3, 4, 3, 9], before: [{ mvar: 'g3', case: 'isFalse', hyps: [], target: 'B', text: 'case isFalse\n⊢ B' }], after: [] },
] };

test('Proof Theater: the whole theorem beside a focused case; never "no goals" after a failed step (open-00-proof-theater-failed-decl)', () => {
  const d = parseStates(failedDecl).decls[0];
  const t = theoremTally(d.steps);
  assert.deepEqual(t.map((x) => [x.open, x.failed]), [[1, 0], [2, 0], [1, 1], [0, 1]]);
  const html = stepsHtml(d, { theorem: true, glosses: { s1: 'Two cases now.' } });
  assert.match(html, /This case is closed; the theorem has a failed case/);
  assert.match(html, /The whole theorem: 1 case failed, 0 goals open/);
  assert.match(html, /In words<\/span> Two cases now\./);
  assert.doesNotMatch(html, /no goals left/);
});

test(':::state labels name lines by hypothesis, case or goal (open-04-annotated-state)', () => {
  const { map, problems } = parseLabels('case=case tag; p q=objects; hp=a hypothesis; goal=the goal');
  assert.deepEqual(problems, []);
  const used = new Set();
  const html = goalHtml({ text: 'case inl\np q : Prop\nhp : p\n⊢ q' }, map, used);
  assert.equal(used.size, 4);
  assert.match(html, /iv-lab.*case tag/);
  assert.ok(parseLabels('nothing').problems.length);
});

test('figures inside :::deeper; Goal Tree: fails-here leaves, case blocks and wrapped goals (open-02-05 §2, open-07 §1, open-08-03, open-00 §30)', () => {
  const errs = [];
  const html = render(':::deeper Fold\n:::figure I1 caption="x" misread="y"\n:::\n', { error: (m) => errs.push(m), figure: () => '<i>fig</i>' });
  assert.deepEqual(errs, []);
  assert.match(html, /<i>fig<\/i>/);
  const lines = wrapGoal('⊢ ' + 'a + b '.repeat(20), 30);
  assert.ok(lines.length > 1 && lines.every((l) => l.length <= 30));
  // A dead branch whose step fails is drawn as a leaf.
  const host = parseStates({ v: 1, steps: [{ decl: 'H', tactic: 'exact h', before: [{ mvar: 'g1', hyps: [], target: 'P', text: '⊢ P' }], after: [] }] }).decls[0];
  const alt = parseStates({ v: 1, steps: [{ decl: 'A', anchor: 'k1', tactic: 'rw [foo]', failed: true, before: [{ mvar: 'x1', hyps: [], target: 'P', text: '⊢ P' }], after: [] }] }).decls[0];
  const t = goalTreeSvg(host, { dead: [{ decl: alt, anchor: 'k1' }] });
  assert.deepEqual(t.problems, []);
  assert.match(t.svg, /fails here: rw \[foo\]/);
  // Steps inside an induction … with block hang under the block's goal.
  const ind = parseStates({ v: 1, steps: [
    { decl: 'I', tactic: 'induction n with\n  | zero => rfl\n  | succ k ih => omega', range: [1, 2, 3, 30], before: [{ mvar: 'g1', hyps: [], target: 'Q n', text: '⊢ Q n' }], after: [] },
    { decl: 'I', tactic: '| zero =>', range: [2, 2, 2, 11], before: [{ mvar: 'g2', case: 'zero', hyps: [], target: 'Q 0', text: 'case zero\n⊢ Q 0' }], after: [] },
    { decl: 'I', tactic: 'rfl', range: [2, 12, 2, 15], before: [{ mvar: 'g2', case: 'zero', hyps: [], target: 'Q 0', text: 'case zero\n⊢ Q 0' }], after: [] },
  ] }).decls[0];
  const it = goalTreeSvg(ind, { layout: 'indented' });
  assert.match(it.svg, /Q 0/);
  assert.match(it.text, /closed by <code>rfl<\/code>/);
});

test('instance-search trees from a pinned trace (open-02-generated-instance-tree)', () => {
  const src = readFileSync(join(REPO, 'chapters', '02-data-you-define', 'demos', 'InstanceSearchTrace.lean'), 'utf8');
  const ts = pinnedTraces(src);
  assert.equal(ts.length, 2);
  const failed = parseTrace(ts[0].trace);
  assert.equal(failed.root.status, 'failed');
  assert.deepEqual(failed.root.applies.map((a) => [a.inst, a.ok]), [['instReprListOfReprAtom', false], ['instReprList', false]]);
  const found = parseTrace(ts[1].trace);
  assert.equal(found.root.status, 'found');
  assert.equal(found.root.result, 'instReprList');
  const fig = instanceTreeSvg(found);
  assert.deepEqual(validateFigure(fig.svg), []);
  assert.match(fig.text, /no instances/);
});

test('generated course figures I38 and I39 pass the figure rules (open-00 §3)', () => {
  const map = courseMapSvg({ paths: ['essentials'], groups: [{ label: 'Part 0', chapters: [{ n: '00', title: 'A chapter', built: true, lessons: [{ id: '00-01', title: 'x', essentials: true, paths: ['essentials'] }, { id: '00-02', title: 'y', essentials: false, paths: [] }] }] }] });
  assert.deepEqual(validateFigure(map.svg), []);
  assert.match(map.svg, /data-p="1"/);
  const spine = spineSvg({ spine: { first: '00', last: '12', chapters: 13, lessons: 75 }, essentials: { lessons: 60, capstone: 'essentials' },
    branches: [{ title: 'Software', first: '20', last: '26', chapters: 7, lessons: 37, capstones: ['stack-vm', 'policy-engine'] }, { title: 'Mathematics', first: '30', last: '36', chapters: 7, lessons: 37, capstones: ['blueprint'] }],
    mastery: { first: '40', last: '46', chapters: 7, lessons: 34, capstones: ['reflect', 'audit-tool'] } });
  assert.deepEqual(validateFigure(spine.svg), []);
  assert.deepEqual(figureWarnings(spine.svg), []);
});

test('Quantifier Game feedback is a sentence shown after the verdict (open-06 item 8)', () => {
  const base = { id: 'a', quantifiers: [{ q: 'forall', var: 'x', k: 2 }, { q: 'exists', var: 'y', k: 2 }], body: 'x = y' };
  assert.deepEqual(checkQuantModel({ v: 1, statements: [{ ...base, feedback: 'y copies x.' }] }).problems, []);
  assert.ok(checkQuantModel({ v: 1, statements: [{ ...base, feedback: '' }] }).problems.length);
});

test('lesson lints: three commits on the fast lane; revisit callouts need no commit (0006 #5, open-10-02 §5)', () => {
  const commit = (id) => ({ id, kind: 'choice', prompt: 'p', choices: [{ key: 'a', label: 'A', correct: true }, { key: 'b', label: 'B', misc: 'M1' }], feedback: { b: 'no' }, bands: {}, values: [], answer: null, line: 1 });
  const dirs = ['a', 'b', 'c'].map((id) => ({ name: 'reveal', args: { pos: [id], kv: {} }, body: '', line: 9 }));
  const o = (lane) => ({ file: 'f', id: '01-00', fm: { lane, explain: 'program', introduces: [], constructs: [], milestone: 0 }, pre: { text: '<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->', line: 1 }, beats: [],
    perBeat: { COMMIT: { commits: ['a', 'b', 'c'].map(commit), directives: [...dirs, { name: 'misconception', args: { pos: ['M3'], kv: {} }, body: '', line: 20 }] } },
    misc: new Set(['M1']), miscData: new Map([['M3', { placements: [{ lesson: '00-01' }, { lesson: '01-00' }] }]]), leanFiles: () => [], exists: () => true, readRepo: () => '' });
  let r = new lint.Report();
  lint.lintLesson(o('math-fast'), r);
  assert.doesNotMatch(r.errors.map((e) => e.msg).join('\n'), /COMMIT needs/);
  assert.doesNotMatch(r.warnings.map((e) => e.msg).join('\n'), /M3 is not tested/);
  r = new lint.Report();
  lint.lintLesson(o('none'), r);
  assert.match(r.errors.map((e) => e.msg).join('\n'), /COMMIT needs one or two commit blocks \(found 3\)/);
});

test('lesson lints: a first-time lesson may have four placement commits, not five (open-35-00-placement-commits)', () => {
  const commit = (id) => ({ id, kind: 'choice', prompt: 'p', choices: [{ key: 'a', label: 'A', correct: true }, { key: 'b', label: 'B', misc: 'M1' }], feedback: { b: 'no' }, bands: {}, values: [], answer: null, line: 1 });
  const o = (ids) => ({ file: 'f', id: '35-00', fm: { lane: 'first-time', explain: 'proof', introduces: [], constructs: [], milestone: 0 }, pre: { text: '<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->', line: 1 }, beats: [],
    perBeat: { COMMIT: { commits: ids.map(commit), directives: ids.map((id) => ({ name: 'reveal', args: { pos: [id], kv: {} }, body: '', line: 9 })) } },
    misc: new Set(['M1']), miscData: new Map(), leanFiles: () => [], exists: () => true, readRepo: () => '' });
  let r = new lint.Report();
  lint.lintLesson(o(['a', 'b', 'c', 'd']), r);
  assert.doesNotMatch(r.errors.map((e) => e.msg).join('\n'), /COMMIT needs/);
  r = new lint.Report();
  lint.lintLesson(o(['a', 'b', 'c', 'd', 'e']), r);
  assert.match(r.errors.map((e) => e.msg).join('\n'), /COMMIT needs one to four commit blocks in a first-time lesson \(found 5\)/);
});
