// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Unit tests for the site libraries: node --test site/test/

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { highlightLean, glyphs } from '../lib/lean-highlight.mjs';
import { parseFrontMatter, render, parseCommit, splitBeats } from '../lib/md.mjs';
import { parseStates, stepDelta, stepAt } from '../lib/state-parse.mjs';
import { parse, table, show, toLean } from '../lib/prop.mjs';
import { liveLink, decodeLiveLink, liveSource } from '../lib/livelink.mjs';
import { validateFigure, inlineFigure, goalTreeSvg } from '../lib/figgen.mjs';
import { goalHtml, stateHtml, splitLines } from '../lib/goal.mjs';
import { checkPredictor, checkTruthModel } from '../lib/labdata.mjs';
import * as lint from '../lib/lint.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const SITE = join(HERE, '..');
const FIX = join(SITE, 'test-fixtures', 'course');
const CH = '98-fixture-every-block';
const fixture = (p) => readFileSync(join(FIX, p), 'utf8');

/* ---------------- highlighter ---------------- */

test('highlight: keywords, tactics, declared names, comments, sorry, glyph readings', () => {
  const html = highlightLean('theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by\n  intro h -- @at s1\n  sorry\n/- a\n  block -/ #eval 1');
  assert.match(html, /<span class="k">theorem<\/span> <span class="d">or_swap<\/span>/);
  assert.match(html, /<span class="t">intro<\/span>/);
  assert.match(html, /<span class="c an">-- @at s1<\/span>/);
  assert.match(html, /<span class="w">sorry<\/span>/);
  assert.match(html, /<span class="k">#eval<\/span> <span class="n">1<\/span>/);
  assert.match(html, /<span class="u"><span aria-hidden="true">∨<\/span><span class="vh"> or <\/span><span class="ih" aria-hidden="true">\\or<\/span><\/span>/);
  assert.match(html, /<span class="vh"> implies, or to <\/span>/);
  assert.doesNotMatch(html, /style=/);
  // Names with dots, primes and subscripts stay whole; ⁻¹ is one glyph.
  assert.match(highlightLean('Nat.dvd_add x₁ h\''), /Nat\.dvd_add x₁ h'/);
  assert.match(glyphs('a⁻¹'), /<span class="vh"> inverse <\/span>/);
  assert.equal(glyphs('a < b & "c"'), 'a &lt; b &amp; &quot;c&quot;');
});

/* ---------------- markdown ---------------- */

test('front matter: subset accepted, everything else rejected', () => {
  const ok = parseFrontMatter('---\nid: 05-02\nminutes: 40   # core\nconstructs: [∨, Or.inl]\ntitle: Fixture: every block\n---\nbody');
  assert.deepEqual(ok.errors, []);
  assert.deepEqual(ok.data, { id: '05-02', minutes: 40, constructs: ['∨', 'Or.inl'], title: 'Fixture: every block' });
  for (const bad of ['---\na:\n  b: 1\n---\n', '---\na: &x 1\n---\n', '---\na: |\n---\n', '---\na: [x, [y]]\n---\n', '---\na: 1\na: 2\n---\n']) {
    assert.ok(parseFrontMatter(bad).errors.length, bad);
  }
});

test('markdown: Prove It directives render; retired and unknown ones are errors', () => {
  const errs = [];
  const ctx = { error: (m) => errs.push(m), misconception: (id) => (id === 'M22' ? { belief: 'Every step needs creativity.', truth: 'Many steps are safe.' } : null) };
  const html = render([
    ':::paper', 'Assume p.', ':::', '',
    ':::not-proved scope=system', 'Nothing about the system.', ':::', '',
    ':::familiar math', 'Proof by cases.', ':::', '',
    ':::from-code', 'Like a match.', ':::', '',
    ':::deeper', 'Or.elim.', ':::', '',
    ':::preview', 'Later.', ':::', '',
    ':::misconception M22 src=x.lean', 'Callout.', ':::', '',
    ':::lean src=chapters/x/demos/D.lean', 'Kernel.', ':::',
  ].join('\n'), ctx);
  for (const want of ['callout paper', 'callout np system', 'class="familiar" data-lens="math"', 'fold side from-code', 'data-lens="code"', 'fold side deeper', 'fold side preview', 'Read, do not write yet', 'callout misc', 'Every step needs creativity.', 'callout lean']) assert.ok(html.includes(want), want);
  assert.deepEqual(errs, []);
  const bad = [];
  render(':::did-not-show\nx\n:::\n\n:::doesnt-buy\ny\n:::\n\n:::nope\n:::\n\n:::math\nno src\n:::\n\n:::fold Write something before opening: q\n:::paper\n:::\n:::\n\n```tla\nx\n```\n\n{{trace k}}\n\n<b>raw</b>', { error: (m) => bad.push(m) });
  for (const want of [/:::did-not-show is retired; use :::not-proved/, /:::doesnt-buy is retired; use :::not-proved scope=system/, /unknown directive :::nope/, /needs src=/, /never nest/, /fence language "tla"/, /unknown substitution/, /raw HTML/]) assert.ok(bad.some((m) => want.test(m)), `${want} in ${bad.join(' | ')}`);
});

test('markdown: two adjacent two-handed blocks form one pair; lone or same-lens blocks are recorded', () => {
  const col = {};
  const html = render(':::two-handed code name="clamp"\nA.\n:::\n\n:::two-handed math name="Euler"\nB.\n:::\n\nText.\n\n:::two-handed math name="lone"\nC.\n:::', { collect: col });
  assert.match(html, /^<div class="pair"><section class="hand" data-lens="code">.*<\/section><section class="hand" data-lens="math">.*<\/section><\/div><p>Text\.<\/p><section class="hand" data-lens="math">/);
  assert.deepEqual(col.pairs.map((p) => p.lenses), [['code', 'math'], ['math']]);
});

test('markdown: substitutions call their providers and reject malformed keys', () => {
  const seen = [];
  const ctx = {
    error: (m) => seen.push(m),
    goals: (k, a) => `[g ${k} ${a}]`, tactic: (t) => (t === 'rcases' ? { href: '/learn/prove-it/reference/#tactic-rcases' } : null),
    name: (c) => (c === 'Or.inl' ? { href: '/learn/prove-it/reference/#name-Or.inl' } : null),
    version: (w) => ({ lean: '4.36.0', mathlib: 'v4.36.0', date: '2026-11-29' })[w], live: (k, d) => `[live ${k} ${d}]`,
  };
  const html = render('{{goals a/B@s2}} {{tactic rcases}} {{name Or.inl}} {{version lean}} {{date build}} {{live a/B#t}}', ctx);
  assert.deepEqual(seen, []);
  assert.match(html, /\[g a\/B s2\] <a class="tactic-ref"[^>]*><code>rcases<\/code><\/a> <a class="name-ref"[^>]*><code>Or\.inl<\/code><\/a> <span class="fact">4\.36\.0<\/span> <span class="fact">2026-11-29<\/span> \[live a\/B t\]/);
  render('{{goals noanchor}} {{tactic nosuch}} {{name Nope.x}} {{version coq}} {{steps k}}', ctx);
  for (const want of [/needs key@anchor/, /unknown tactic/, /unknown constant/, /unknown \{\{version coq\}\}/, /must stand on its own line/]) assert.ok(seen.some((m) => want.test(m)), `${want} in ${seen.join(' | ')}`);
});

test('commit blocks and beats', () => {
  const c = parseCommit('id: a\nkind: choice\nprompt: P?\nchoice: x | No. | misc=M14\nchoice: y | Yes. | correct\nfeedback: x | Because.', 1);
  assert.equal(c.choices.length, 2);
  assert.equal(c.choices[1].correct, true);
  assert.equal(c.choices[0].misc, 'M14');
  const { beats } = splitBeats('## RECALL\nx\n```text\n## not a beat\n```\n## COMMIT\ny\n## YOUR THEOREM\nz');
  assert.deepEqual(beats.map((b) => b.name), ['RECALL', 'COMMIT', 'YOUR THEOREM']);
});

/* ---------------- lints ---------------- */

test('prose lint: banned words, overclaims, hand-typed counts, lint-allow', () => {
  const r = new lint.Report();
  lint.lintProse('f.md', [
    'This simply works.', '',
    'Of course it builds.', '',
    'The tool guarantees correctness.', '',
    'It does not guarantee anything about the deployed code.', '',
    'The proof has 3 goals after rcases.', '',
    'With n := 3 there are 3 cases.', '',
    '<!-- lint-allow: number reason=test -->', 'The demo has 4 steps.', '',
    'Just enough logic. Lean 4 has many theorems.',
  ].join('\n'), 1, r);
  const msgs = r.errors.map((e) => `${e.line} ${e.msg}`);
  assert.ok(msgs.some((m) => /^1 banned word "simply"/.test(m)), msgs.join('\n'));
  assert.ok(msgs.some((m) => /^3 banned phrase "of course"/i.test(m)), msgs.join('\n'));
  assert.ok(msgs.some((m) => /^5 overclaim "guarantees"/.test(m)), msgs.join('\n'));
  assert.ok(!msgs.some((m) => /^7 /.test(m)), 'negated overclaim is allowed');
  assert.ok(msgs.some((m) => /^9 hand-typed number "3"/.test(m)), msgs.join('\n'));
  assert.ok(!msgs.some((m) => /^11 /.test(m)), 'a named constant is allowed');
  assert.ok(!msgs.some((m) => /^14 /.test(m)), 'lint-allow covers the next paragraph');
  assert.ok(!msgs.some((m) => /^16 /.test(m)), '"just enough" and "Lean 4" are fine');
  assert.equal(r.errors.length, 4, msgs.join('\n'));
});

test('hand-typed Lean output lint: goals, axiom lines and messages outside generated blocks', () => {
  const r = new lint.Report();
  lint.lintHandTyped('f.md', ['The goal is `⊢ q ∨ p` now.', '', 'Read `⊢` aloud as "the goal is".', '', '```text', 'p q : Prop', '⊢ q', '```', '', 'It printed: depends on axioms: [propext]', '', '```text', 'F.lean:3:2: error: Type mismatch', '```', '', '```lean', 'example : True := trivial -- ⊢ fine in Lean source', '```'].join('\n'), 1, r);
  const lines = r.errors.map((e) => e.line);
  assert.deepEqual(lines, [1, 7, 10, 13], r.errors.map((e) => `${e.line} ${e.msg}`).join('\n'));
});

test('html and js lints: CSP and asset-path rules', () => {
  const r = new lint.Report();
  lint.lintHtml('p', '<script>x()</script><style>a{}</style><a onclick="x()" href="/other/">x</a><p style="color:red"></p><img src="https://cdn.example/x.png"><iframe src="/learn/prove-it/x"></iframe><script src="/learn/prove-it/assets/ok.js"></script>', r);
  const m = r.errors.map((e) => e.msg).join('\n');
  for (const want of [/inline <script>/, /inline <style>/, /event handler/, /inline style attribute/, /external URL in src/, /root-absolute href outside/, /frames and embeds/]) assert.match(m, want);
  const j = new lint.Report();
  lint.lintJs('x.js', 'el.innerHTML = s; eval(s); localStorage.clear(); el.style.width = "3px";', j);
  assert.equal(j.errors.length, 3, j.errors.map((e) => e.msg).join('\n'));
});

test('tokens: contrast passes, the accent waiver is honoured and required', () => {
  const cfg = JSON.parse(readFileSync(join(SITE, 'site.json'), 'utf8'));
  const css = readFileSync(join(SITE, 'assets', 'course.css'), 'utf8');
  const r = new lint.Report();
  const t = lint.checkTokens(css, cfg, r);
  assert.deepEqual(r.errors, []);
  assert.ok(t.pairs.every((p) => p.ratio >= 4.5));
  assert.ok(t.hue.find((h) => h.other === '#0B6B5C').waiver);
  const r2 = new lint.Report();
  lint.checkTokens(css, { ...cfg, accent_waivers: [] }, r2);
  assert.match(r2.errors.map((e) => e.msg).join('\n'), /accent hue is 10\.\d° from #0B6B5C/);
});

test('library constants do not count toward the construct budget', () => {
  assert.ok(lint.isLibraryConstant('Or.inl'));
  assert.ok(lint.isLibraryConstant('Nat.dvd_add'));
  assert.ok(!lint.isLibraryConstant('h.1'));
  assert.ok(!lint.isLibraryConstant('∨'));
});

/* ---------------- proof states ---------------- */

test('state-parse: reads the generated fixture states and computes step deltas', () => {
  const r = parseStates(fixture(`generated/states/${CH}/examples/OrSwap.json`));
  assert.equal(r.ok, true, r.errors.join('; '));
  const d = r.decls[0];
  assert.equal(d.decl, 'OrSwap.or_swap');
  const s2 = stepAt(r.decls, 's2');
  assert.equal(s2.label, 'safe');
  assert.equal(s2.after.length, 2);
  assert.deepEqual(s2.after.map((g) => g.case), ['inl', 'inr']);
  assert.deepEqual(stepDelta(stepAt(r.decls, 's1')).words, ['new: h', 'target changed']);
  assert.deepEqual(stepDelta(s2).words, ['new: hp', '2 goals from one']);
  assert.deepEqual(stepDelta(stepAt(r.decls, 's6')).words, ['goal closed, no goals left']);
  const bad = parseStates(fixture(`generated/states/${CH}/demos/WrongSide.json`));
  const s4 = stepAt(bad.decls, 's4');
  assert.equal(s4.failed, true);
  assert.match(s4.messages[0].text, /^Type mismatch/);
});

test('state-parse: never throws, caps size, accepts worker documents with message indices', () => {
  let seed = 11;
  const rnd = (n) => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed % n; };
  const pieces = ['{', '}', '[', ']', '"steps"', ':', ',', '"before"', '"text"', '1', 'null', '"x"', 'true', '"after"', '"hyps"', '{"steps":[{"before":[{}]}]}'];
  for (let i = 0; i < 3000; i++) {
    const s = Array.from({ length: rnd(30) }, () => pieces[rnd(pieces.length)]).join('');
    const r = parseStates(s);
    assert.equal(typeof r.ok, 'boolean');
  }
  for (const v of [null, 3, [], [null], { steps: 'x' }, { steps: [null, 1, { before: 'x' }] }, '{"steps":[{"before":[{"hyps":[{"names":[1]}]}]}]}']) assert.equal(typeof parseStates(v).ok, 'boolean');
  assert.match(parseStates('x'.repeat(6 * 1024 * 1024)).errors[0], /larger than 5 MB/);
  const w = parseStates({ v: 1, messages: [{ severity: 'error', text: 'boom' }], steps: [{ decl: 'A.b', tactic: 'exact x', before: [{ mvar: 'g1', case: null, hyps: [], target: 'p', text: '⊢ p' }], after: [], failed: true, messages: [0] }] });
  assert.equal(w.ok, true);
  assert.equal(w.decls[0].steps[0].messages[0].text, 'boom');
  // A goal without its Lean text is marked as synthesised (the build refuses it).
  assert.equal(parseStates({ steps: [{ before: [{ target: 'p', hyps: [] }], after: [] }] }).decls[0].steps[0].before[0].synth, true);
});

test('goal rendering: exact text, case tags, hypothesis names, ✝ names and holes', () => {
  const html = goalHtml({ text: 'case inl\nx✝ : Nat\ninst : Decidable p\nh : p\n⊢ ?_ ∨ q' });
  assert.match(html, /<span class="iv-l iv-case"><span title="[^"]*case tag/);
  assert.match(html, /<span class="iv-dag" title="[^"]*">x<span class="u">/);
  assert.match(html, /<span class="iv-l iv-inst"><span class="iv-hn">inst<\/span>/);
  assert.match(html, /<span class="iv-hole"[^>]*>\?_<\/span>/);
  assert.match(html, /<span class="iv-l iv-tgt">/);
  const r = parseStates(fixture(`generated/states/${CH}/examples/OrSwap.json`));
  const st = stateHtml(stepAt(r.decls, 's2'), { key: 'k', which: 'both', anchor: 's2' });
  assert.match(st, /class="badge safe"/);
  assert.match(st, /2 goals/);
  assert.deepEqual(splitLines('<span class="c">a\nb</span>c'), ['<span class="c">a</span>', '<span class="c">b</span>c']);
});

/* ---------------- Truth Table ---------------- */

test('prop: Lean precedences, verdicts, printing and the decide example', () => {
  const p = parse('(p -> q) /\\ p -> q');
  assert.ok(p.ok);
  assert.equal(show(p.ast), '(p → q) ∧ p → q');
  assert.equal(table(p).verdict, 'tautology');
  assert.equal(table(parse('p ∧ ¬p')).verdict, 'contradiction');
  const c = parse('p ∨ q → p');
  assert.equal(table(c).trues, 3);
  assert.equal(toLean(c, 'contingent'), 'example : (∃ p q : Bool, (p ∨ q → p)) ∧ ¬(∀ p q : Bool, (p ∨ q → p)) := by decide');
  assert.equal(show(parse('p ∧ (q ∧ r)').ast), 'p ∧ q ∧ r');
  assert.equal(show(parse('(p ∧ q) ∧ r').ast), '(p ∧ q) ∧ r');
  assert.equal(show(parse('p → q → r').ast), 'p → q → r');
  assert.equal(show(parse('(p → q) → r').ast), '(p → q) → r');
  for (const bad of ['', 'p q', 'p ∧', '(p', 'a ∧ b ∧ c ∧ d ∧ e', 'p ↔ q ↔ r', 'p $ q']) assert.equal(parse(bad).ok, false, bad);
  let seed = 5;
  const rnd = (n) => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed % n; };
  const alpha = ['p', 'q', 'r', '(', ')', '¬', '∧', '∨', '→', '↔', ' ', 'True', '->', '~', '!', '$'];
  for (let i = 0; i < 3000; i++) {
    const s = Array.from({ length: rnd(14) }, () => alpha[rnd(alpha.length)]).join('');
    const r = parse(s);
    if (r.ok) assert.deepEqual(table(parse(show(r.ast))).rows.map((x) => x.value), table(r).rows.map((x) => x.value), `round trip ${s}`);
  }
});

test('lab data contracts: the fixture models pass; broken ones are named', () => {
  const tp = JSON.parse(fixture(`generated/labs/tactic-predictor/${CH}/examples/OrSwap.json`));
  assert.deepEqual(checkPredictor(tp), []);
  assert.deepEqual(tp.anchors[0].candidates.map((c) => c.result), ['progress', 'progress', 'progress', 'progress', 'error', 'error']);
  const broken = structuredClone(tp);
  broken.anchors[0].candidates[4].messages = [];
  broken.anchors[0].candidates[0].result = 'maybe';
  assert.equal(checkPredictor(broken).length, 2);
  assert.deepEqual(checkTruthModel(JSON.parse(fixture(`labs/models/truth-table/${CH}/connectives.json`))).problems, []);
  assert.match(checkTruthModel({ v: 1, formulas: [{ id: 'x', text: 'p ∧' }] }).problems[0], /formula x/);
});

/* ---------------- live links ---------------- */

test('livelink: lean4web-compatible links that round-trip', () => {
  const core = 'theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by\n  intro ⟨hp, hq⟩\n  exact ⟨hq, hp⟩\n\n#eval Lean.versionString\n';
  // The link the R5 prototype built with the lz-string npm package.
  assert.equal(liveLink(core, { project: 'Stable' }), 'https://live.lean-lang.org/#project=Stable&codez=C4Cwpg9gTmC2AEBDAdgEwPoGcDuiAO8AFAQI7wBc8AClBHgJQXwGDkRPGYEmE78bB5AvPABGATwBQ8eAEtkwWvEAX5CDwAaeCBKBL8gnwwAD0QBjYIo1rl2sQGIwAN0QAbeABkwKAHS2wUTFIjIAZTkZAHMxIA');
  const src = fixture(`chapters/${CH}/examples/OrSwap.lean`);
  for (const code of [src, liveSource(src, 'or_swap'), 'example : (1 : Nat) + 1 = 2 := rfl -- ∀ ⟨⟩ ()', '']) {
    const url = liveLink(code);
    assert.match(url, /^https:\/\/live\.lean-lang\.org\/#project=mathlib-stable&codez=[A-Za-z0-9%+/]*$/);
    assert.equal(decodeLiveLink(url).source, code);
  }
  const one = liveSource(src, 'or_swap');
  assert.match(one, /^namespace OrSwap\n\ntheorem or_swap/);
  assert.match(one, /end OrSwap\n$/);
  assert.equal(liveSource(src, 'nope'), null);
});

/* ---------------- figures ---------------- */

test('figures: the quality rules, inlining, and the generated Goal Tree', () => {
  const svg = fixture(`chapters/${CH}/figures/I900-two-doors.svg`);
  assert.deepEqual(validateFigure(svg), []);
  const bad = '<svg viewBox="0 0 1 1"><style>x{}</style><rect style="fill:red" fill="#f00"/><image href="https://x/y.png"/></svg>';
  const p = validateFigure(bad).join('\n');
  for (const want of [/role="img"/, /<title>/, /<desc>/, /style= attributes/, /<style> is not allowed/, /scripts, images/, /external reference/, /hard-coded colour fill="#f00"/]) assert.match(p, want);
  const { svg: inl, title } = inlineFigure(svg, 'I900-1');
  assert.match(inl, /^<svg[^>]* class="fig" aria-labelledby="I900-1-title I900-1-desc"/);
  assert.match(title, /pick one door/);
  const r = parseStates(fixture(`generated/states/${CH}/examples/OrSwap.json`));
  const t = goalTreeSvg(r.decls[0], { id: 't1' });
  assert.deepEqual(t.problems, []);
  assert.deepEqual(validateFigure(t.svg).filter((x) => !/KB/.test(x)), []);
  assert.equal((t.svg.match(/class="fig-card/g) || []).length, 6);
  assert.equal((t.svg.match(/✓ closed by/g) || []).length, 2);
  assert.match(t.svg, /rcases h with hp \| hq/);
  assert.match(t.text, /<ul class="tree-text">/);
});
