// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the site fixes of the branch round (chapters 20-36, CP3, branch capstones): the
// read-the-error waiver on first-time lessons, Proof Theater's whole-theorem count inside
// induction and cases blocks, the declaration a Proof Theater opens on, and the other site
// requests filed by the branch builders (DECISIONS/open-2x-…, open-3x-…).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import * as lint from '../lib/lint.mjs';
import { parseStates, stepTree, shownGoals, stepDelta, theoremTally } from '../lib/state-parse.mjs';
import { stepsHtml } from '../lib/goal.mjs';

const REPO = join(dirname(fileURLToPath(import.meta.url)), '..', '..');

// A lesson object for lint.lintLesson with one commit, two cards and the given directives.
function lesson(id, fm, extra = {}) {
  const commit = { id: 'a', kind: 'choice', prompt: 'p', choices: [{ key: 'a', label: 'A', correct: true }, { key: 'b', label: 'B', misc: 'M1' }], feedback: { b: 'no' }, bands: {}, values: [], answer: null, line: 3 };
  return {
    file: 'f', id, fm: { lane: 'none', explain: 'program', introduces: [], constructs: [], milestone: 0, ...fm }, pre: { text: '<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->', line: 1 }, beats: [],
    perBeat: { COMMIT: { commits: [commit], directives: [{ name: 'reveal', args: { pos: ['a'], kv: {} }, body: '', line: 9 }, ...(extra.directives || [])], allows: extra.allows || [] } },
    misc: new Set(['M1']), miscData: new Map(), leanFiles: () => [], exists: () => true, readRepo: () => '',
  };
}
const errorsOf = (o) => { const r = new lint.Report(); lint.lintLesson(o, r); return { errors: r.errors.map((e) => e.msg).join('\n'), warnings: r.warnings.map((e) => e.msg).join('\n') }; };

test('read-the-error: a first-time lesson without Lean may waive it with a lint-allow marker; no other lesson may (open-26-00)', () => {
  const marker = [{ line: 30, text: 'lint-allow: read-the-error reason=first-time lesson without Lean (CURRICULUM §4.5)' }];
  assert.match(errorsOf(lesson('26-00', { lane: 'first-time' })).errors, /needs a :::read-the-error block/);
  assert.doesNotMatch(errorsOf(lesson('26-00', { lane: 'first-time' }, { allows: marker })).errors, /read-the-error/);
  // The same marker on a lesson of the main lane is refused, and the rule still applies.
  const main = errorsOf(lesson('26-01', { lane: 'none' }, { allows: marker })).errors;
  assert.match(main, /accepted only on a lane: first-time lesson/);
  assert.match(main, /needs a :::read-the-error block/);
  // A marker without a reason waives nothing.
  assert.match(errorsOf(lesson('26-00', { lane: 'first-time' }, { allows: [{ line: 30, text: 'lint-allow: read-the-error' }] })).errors, /needs a :::read-the-error block/);
  // A lesson that has the block does not need the marker.
  const rte = { name: 'read-the-error', args: { pos: ['k'], kv: {} }, body: '', line: 40 };
  assert.match(errorsOf(lesson('23-00', { lane: 'first-time' }, { allows: marker, directives: [rte] })).warnings, /is not needed/);
});

const statesOf = (key, name) => {
  const r = parseStates(readFileSync(join(REPO, 'generated', 'states', `${key}.json`), 'utf8'));
  const d = r.decls.find((x) => x.decl.endsWith(`.${name}`));
  assert.ok(d, `${key} has ${name}`);
  return d;
};

// The whole-theorem count never says fewer goals are open than the Infoview shows (open-24-theater-alt-steps).
function noFalseLine(d) {
  const tree = stepTree(d.steps);
  const t = theoremTally(d.steps, tree);
  d.steps.forEach((s, k) => {
    if (s.failed || t[k + 1].notRun) return;
    const shown = shownGoals(d.steps, tree, k + 1);
    assert.ok(t[k + 1].open >= shown.length, `${d.decl} step ${k + 1} (${s.tactic.split('\n')[0]}): ${t[k + 1].open} open, ${shown.length} shown`);
  });
  return { tree, t };
}

test('Proof Theater: an induction block shows the cases it opens, and the count follows them (TakeExactLemmas.takeExact_sound)', () => {
  const d = statesOf('24-round-trips/examples/TakeExactLemmas', 'takeExact_sound');
  const { tree, t } = noFalseLine(d);
  const k = d.steps.findIndex((s) => s.kind === 'induction');
  assert.equal(tree[k].block, true);
  const cases = shownGoals(d.steps, tree, k + 1);
  assert.deepEqual(cases.map((g) => g.case), ['zero', 'succ']);
  assert.match(cases[1].text, /\bih : ∀/);
  assert.equal(t[k + 1].open, 2);
  assert.deepEqual(stepDelta(d.steps[k], tree[k]).words, ['this block closes the goal; its cases follow']);
  assert.doesNotMatch(stepDelta(d.steps[k], tree[k]).words.join(), /no goals left/);
  // The | succ n ih => step shows the state the case starts from and changes nothing.
  const alt = d.steps.findIndex((s) => s.kind === 'alt' && /succ/.test(s.tactic));
  assert.equal(shownGoals(d.steps, tree, alt + 1)[0].case, 'succ');
  assert.equal(t[alt + 1].open, t[alt].open);
  assert.match(stepDelta(d.steps[alt], tree[alt]).words[0], /^case succ starts here$/);
  // Closing the zero case leaves the succ case open; the last step leaves nothing.
  const zeroDone = d.steps.findIndex((s, j) => j > k && s.after.length === 0 && s.kind !== 'alt' && !tree[j].inner.length);
  assert.equal(t[zeroDone + 1].open, 1);
  // The last case's closing step leaves nothing; the `by` inside it is replayed after it.
  const last = d.steps.findIndex((s) => /^exact ⟨by rw/.test(s.tactic));
  assert.equal(t[last + 1].open, 0);
  assert.deepEqual(stepDelta(d.steps[last], tree[last]).words, ['goal closed, no goals left', 'the steps inside it follow']);
  // The static steps: the induction step lists its cases, never "no goals left".
  const html = stepsHtml(d, { theorem: true });
  const item = (j) => html.slice(html.indexOf(`data-k="${j}"`), html.indexOf(`data-k="${j + 1}"`));
  assert.match(item(k), /this block closes the goal; its cases follow/);
  assert.match(item(k), /Cases<\/span> <span class="badge count">2 goals/);
  assert.doesNotMatch(item(k), /no goals left|No goals/);
});

test('Proof Theater: fun_induction and nested cases keep the whole-theorem count (BsearchComplete.bsearch_sound, LeaseChecker.replay_reach)', () => {
  const b = statesOf('22-hoare-triples/examples/BsearchComplete', 'bsearch_sound');
  const rb = noFalseLine(b);
  assert.equal(rb.tree[0].block, true);
  assert.equal(rb.t[1].open, shownGoals(b.steps, rb.tree, 1).length);
  assert.ok(rb.t[1].open >= 2);
  assert.equal(rb.t[rb.t.length - 1].open, 0);
  const l = statesOf('26-state-machines/examples/LeaseChecker', 'replay_reach');
  const rl = noFalseLine(l);
  assert.equal(rl.t[1].open, 2);
  // The nil case closes with one case still open: never "0 goals open" while a case is waiting.
  const nilDone = l.steps.findIndex((s, j) => j > 0 && !s.after.length && s.kind !== 'alt' && !rl.tree[j].inner.length);
  assert.equal(rl.t[nilDone + 1].open, 1);
  assert.equal(rl.t[rl.t.length - 1].open, 0);
});

test('Proof Theater: no lab of the course shows fewer goals open than it shows on screen', () => {
  const md = readFileSync(join(REPO, 'chapters', '24-round-trips', 'lessons', '03-proving-codec-lemmas.md'), 'utf8');
  assert.doesNotMatch(md, /sums up the whole block/);
  for (const key of ['26-state-machines/examples/FencedStore', '25-refinement/examples/Compaction', '22-hoare-triples/demos/RetryInvariant', '08-induction/examples/DoubleInduction', '24-round-trips/examples/StreamRoundTrip']) {
    for (const d of parseStates(readFileSync(join(REPO, 'generated', 'states', `${key}.json`), 'utf8')).decls) noFalseLine(d);
  }
});

import { checkNamesData, checkDepsData, checkTruthModel } from '../lib/labdata.mjs';
import { layers, blockedBy, links } from '../lib/blueprint.mjs';
import { parseSeq, evalSeq, findFailure, checkEpsModel, parseRat, show as showRat } from '../lib/epsn.mjs';
import { bandOf, bandReachable, render, renderInline } from '../lib/md.mjs';
import { tallClass, courseMapSvg, goalTreeSvg } from '../lib/figgen.mjs';
import { emojiWords, readingAt, UNICODE, highlightLean } from '../lib/lean-highlight.mjs';
import { pinnedCheckCards } from '../lib/registry.mjs';

const json = (p) => JSON.parse(readFileSync(join(REPO, p), 'utf8'));

test('Name Forge and Blueprint Viewer data: the engine output passes; broken records are named (open-engine-branches §4)', () => {
  assert.deepEqual(checkNamesData(json('generated/names/30-03.json')), []);
  assert.match(checkNamesData({ v: 1, toolchain: 't', lesson: '30-03', names: [{ name: 'x', type: 'T', kind: 'lemma' }], prefixes: [] }).join('\n'), /needs name, type and kind/);
  assert.match(checkNamesData({ v: 1, toolchain: 't', lesson: '30-03', names: [{ name: 'a', type: 'T', kind: 'theorem' }], prefixes: [{ prefix: 'b_', names: [{ name: 'c_d', type: 'T', kind: 'theorem' }] }] }).join('\n'), /does not start with it/);
  const deps = json('generated/deps/36-structures-and-blueprints-PrimeCyclic.json');
  assert.deepEqual(checkDepsData(deps), []);
  const bad = structuredClone(deps);
  bad.stages[0].sorry = 0;
  bad.stages[1].edges.push({ from: 'X.a', to: 'X.b' });
  const p = checkDepsData(bad).join('\n');
  assert.match(p, /sorry is 0, but 6 nodes/);
  assert.match(p, /names a node the stage does not have/);
  // The leaves stage: the main theorem is blocked by the sorry in zpowers_eq_top, through a use.
  const st = deps.stages[1];
  const main = st.nodes.find((n) => n.status === 'blocked').name;
  assert.deepEqual(blockedBy(st, main).map((n) => n.split('.').pop()), ['zpowers_eq_top']);
  // The finished file: the main theorem sits on top, the leaves at the bottom.
  const ls = layers(deps.stages[2]);
  assert.equal(ls[0].length, 1);
  assert.match(ls[0][0].name, /isCyclic_of_card_prime$/);
  assert.ok(ls[ls.length - 1].every((n) => !links(deps.stages[2]).uses.get(n.name).size));
  assert.deepEqual(checkDepsData(json('generated/deps/capstone-blueprint-primes.json')), []);
});

test('Quantifier Game ε–N mode: exact rationals, a failing n beyond a weak N, and the chapter 35 fixtures (open-35 §1)', () => {
  const recip = parseSeq('1/(n+1)');
  assert.ok(recip.ok);
  assert.equal(showRat(evalSeq(recip.ast, 9)), '1/10');
  assert.equal(showRat(evalSeq(parseSeq('(-1)^n').ast, 7)), '-1');
  assert.equal(showRat(evalSeq(parseSeq('(1000 + 120*n)/(n+1)').ast, 0)), '1000');
  assert.equal(parseSeq('2^n').ok, true);
  assert.throws(() => evalSeq(parseSeq('2^n').ast, 100), /exponent above 64/);
  assert.equal(parseSeq('n +').ok, false);
  assert.equal(parseSeq('eval(1)').ok, false);
  const eps = parseRat('1/100');
  assert.equal(findFailure(recip.ast, parseRat('0'), eps, 10).n, 10n);
  assert.equal(findFailure(recip.ast, parseRat('0'), eps, 100), null);
  assert.equal(findFailure(parseSeq('(-1)^n').ast, parseRat('0'), parseRat('1/2'), 123456).n, 123456n);
  const m = json('labs/models/quantifier-game/35-limits/eps-n.json');
  const r = checkEpsModel(m);
  assert.deepEqual(r.problems, []);
  // Each claim is a theorem of the file it names, negated exactly when the claim is false.
  for (const f of m.fixtures) {
    const [file, thm] = f.proof.split('#');
    const at = new RegExp(`^theorem\\s+${thm}\\b([\\s\\S]*?):=`, 'm').exec(readFileSync(join(REPO, file), 'utf8'));
    assert.ok(at, `${file} has theorem ${thm}`);
    assert.equal(/:\s*¬/.test(at[1]), f.claim === 'false', f.id);
  }
  assert.match(checkEpsModel({ v: 1, mode: 'eps-n', fixtures: [{ id: 'x', title: 't', seq: '1/n', limit: '0', claim: 'true', proof: 'a.lean#b' }] }).problems.join('\n'), /a\(0\): division by zero/);
});

test('number commits: a negative answer is judged by distance (open-33-02 §3)', () => {
  assert.equal(bandOf(-5, -5), 'exact');
  assert.equal(bandOf(-4, -5), 'other');
  assert.equal(bandOf(-3, -5), 'other');
  assert.equal(bandOf(-8, -5), 'low');
  assert.equal(bandOf(1, -5), 'high');
  assert.equal(bandOf(-45, -50), 'close');
  assert.equal(bandReachable('other', -5), true);
  // Positive answers keep the old bands: low under half, high over double.
  assert.equal(bandOf(4, 10), 'low');
  assert.equal(bandOf(21, 10), 'high');
  assert.equal(bandOf(15, 10), 'other');
  const html = render('```commit\nid: a\nkind: number\nprompt: p\nanswer: -5\nband: exact | Right.\nband: low | l | misc=M1\nband: high | h | misc=M1\nband: other | o\n```\n', {});
  assert.match(html, /Below it by more than half its size/);
});

test('figures: a figure taller than 1.6 times its width keeps its text size (open-23-figure-height)', () => {
  assert.equal(tallClass('<svg viewBox="0 0 300 687">'), ' fig-tall');
  assert.equal(tallClass('<svg viewBox="0 0 300 470">'), '');
  assert.equal(tallClass('<svg>'), '');
});

test('course map: planned lessons are dashed and faint, with a legend; a long heading wraps (site-qa-branches)', () => {
  const lesson = (id, written) => ({ id, title: id, essentials: false, paths: [], written });
  const svg = courseMapSvg({ paths: [], groups: [{ label: 'Part III · Induction, automation, honest statements, and what a proof does not establish', chapters: [{ n: '20', title: 'T', built: true, lessons: [lesson('20-01', true), lesson('20-02', false)] }] }] }).svg;
  assert.match(svg, /planned lesson/);
  assert.match(svg, /class="fig-map-dot plan"/);
  assert.match(svg, /class="fig-map-dot" data-p/);
  assert.doesNotMatch(svg, /…/);
  assert.match(svg, /<tspan x="8"/);
});

test('Goal Tree on a phone: long step names wrap instead of being cut (open-36 §12.1)', () => {
  const g = (mvar, target) => ({ mvar, hyps: [], target, text: `⊢ ${target}` });
  const decl = { decl: 'T.t', steps: [
    { n: 1, tactic: 'obtain ⟨g, hg⟩ := exists_ne_one_of_card_prime hp hG', before: [g('g1', 'IsCyclic G')], after: [g('g2', 'IsCyclic G')], closed: ['g1'], new: ['g2'], failed: false, messages: [] },
    { n: 2, tactic: 'exact ⟨g, fun x => zpowers_eq_top_of_card_prime hp hG hg ▸ Subgroup.mem_top x⟩', before: [g('g2', 'IsCyclic G')], after: [], closed: ['g2'], new: [], failed: false, messages: [] },
  ] };
  const { svg } = goalTreeSvg(decl, { layout: 'indented' });
  assert.doesNotMatch(svg, /…/);
  assert.match(svg, /exists_ne_one_of_card_prime/);
  assert.match(svg, /<tspan x="[\d.]+" dy="14">[^<]*zpowers_eq_top/);
});

test('glyphs: the new readings and inputs match the Lean editor table; | and \'\' are read only by context (open-32 §8, open-35 §2)', () => {
  const ab = new Map(UNICODE.map(([g, a]) => [g, a]));
  assert.equal(ab.get('⊆'), '\\subseteq');
  assert.equal(ab.get('ᶜ'), '\\compl');
  assert.equal(ab.get('≈'), '\\approx');
  assert.equal(ab.get('≡'), '\\==');
  assert.equal(ab.get('⨆'), '\\supr');
  assert.equal(ab.get('ᶠ'), '\\^f');
  assert.equal(ab.get('₁'), '\\1');
  const at = (s, g) => readingAt(s, s.indexOf(g), true);
  assert.equal(at('|a n - L| < ε', '|'), 'the absolute value of');
  assert.equal(at('  | succ n ih => rfl', '|'), null);
  assert.equal(at('rcases h with h | h', '|'), null);
  assert.equal(at('a || b', '|'), null);
  assert.equal(at('the input \\|- of the turnstile', '|'), null);
  assert.equal(at("f '' s", "''"), 'image of');
  assert.equal(at("have h'' := h", "''"), null);
  assert.equal(at("f ⁻¹' s", "⁻¹'"), 'inverse image of');
  assert.equal(at('g⁻¹', '⁻¹'), 'inverse');
  assert.match(highlightLean("f ⁻¹' s"), /inverse image of/);
});

test('Lean emoji show as words for display; the copied text keeps them (open-30 §16.2)', () => {
  assert.equal(emojiWords('[apply] \u{1F389}\u{FE0F} exact h'), '[apply] <span class="emo-w" title="Lean prints an emoji here">[closed]</span> exact h');
  assert.match(emojiWords('✅️ Semifield ℝ'), /\[ok\]/);
  const html = render('```lean src=x.lean\n-- [apply] \u{1F389}\u{FE0F} exact h\n```\n', {});
  assert.match(html, /\[closed\]/);
  assert.match(html, /data-src="[^"]*\u{1F389}/u);
  // An excerpt of a pinned file: an empty body with lines=, read through the build.
  const ex = render('```lean src=x.lean lines=2-3\n```\n', { excerpt: (src, a, b) => ['l1', 'theorem t : True := trivial', 'l3'].slice(a - 1, b).join('\n') });
  assert.match(ex, /data-src="theorem t : True := trivial\nl3"/);
  const errs = [];
  render('```lean src=x.lean lines=3-2\n```\n', { excerpt: () => '', error: (m) => errs.push(m) });
  assert.match(errs.join('\n'), /lines=3-2/);
});

test('cards quote generated output; {{name}} reads a pinned #check card (open-24-engine-messages §5, open-30 §4)', () => {
  const html = renderInline('Lean says {{output k}} here.', { outputInline: (key) => `<code class="msg-inline">${key}</code>` });
  assert.match(html, /<code class="msg-inline">k<\/code>/);
  const pins = pinnedCheckCards(readFileSync(join(REPO, 'math/chapters/31-numbers-and-casts/demos/CastLemmas.lean'), 'utf8'));
  assert.match(pins.get('Nat.cast_add').info, /↑\(m \+ n\) = ↑m \+ ↑n/);
  assert.ok(pins.get('Nat.cast_add').line > 1);
});

test('Truth Table: an optional short label stands in for a long formula in the menu (open-23-site-truth-table-labels)', () => {
  const m = json('labs/models/truth-table/23-bits/sat-from-zero.json');
  assert.deepEqual(checkTruthModel(m).problems, []);
  assert.deepEqual(m.formulas.map((f) => f.label), ['1: four clauses', '2: without ¬r', '3: resolve on p', '4: resolve on q', '5: the empty clause']);
  assert.match(checkTruthModel({ v: 1, formulas: [{ id: 'a', text: 'p', label: 'x'.repeat(30) }] }).problems.join(), /at most 24 characters/);
});
