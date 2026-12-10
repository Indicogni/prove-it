// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Unit tests for the site libraries: node --test site/test/

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { brotliDecompressSync } from 'node:zlib';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { highlightLean, glyphs, UNICODE } from '../lib/lean-highlight.mjs';
import { parseFrontMatter, render, parseCommit, splitBeats } from '../lib/md.mjs';
import { parseStates, stepDelta, stepAt } from '../lib/state-parse.mjs';
import { parse, table, show, toLean } from '../lib/prop.mjs';
import { liveLink, decodeLiveLink, liveSource } from '../lib/livelink.mjs';
import { validateFigure, inlineFigure, goalTreeSvg } from '../lib/figgen.mjs';
import { goalHtml, stateHtml, splitLines, sourceHtml } from '../lib/goal.mjs';
import { checkPredictor, checkTruthModel, checkArena } from '../lib/labdata.mjs';
import { checkQuantModel, parseBody, value, bestMove, toLean as quantLean, showStatement } from '../lib/quant.mjs';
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
  // A name keeps its subscript and prime; the subscript carries its reading (open-35-engine-and-site §2).
  const plain = (html) => html.replace(/<span class="(vh|ih)"[^>]*>[^<]*<\/span>/g, '').replace(/<[^>]+>/g, '');
  assert.equal(plain(highlightLean('Nat.dvd_add x₁ h\'')), 'Nat.dvd_add x₁ h\'');
  assert.match(highlightLean('Nat.dvd_add x₁ h\''), /<span class="vh"> one <\/span>/);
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

test('plain lesson-reference lint: prose and commit text, not code, comments or directives', () => {
  const r = new lint.Report();
  lint.lintPlainLessonRefs('f.md', [
    'As lesson 03-01 showed, and {{lesson 03-02}} too.', // 1: error
    'Lessons 05-06 and 12-05 return to this.', // 2: error
    'The tactic `exact` (see `lesson 03-02`) is fine.', // 3: code span
    '<!-- lesson 03-04 is a note -->', // 4: comment
    ':::figure I1 caption="from lesson 03-02"', // 5: directive line
    '```lean', '-- lesson 03-02', '```', // 6-8: lean fence
    '```commit', 'feedback: x | Back to lesson 03-03.', '```', // 9-11: commit text, error on 10
    '<!-- lint-allow: lesson-ref reason=quoted -->', 'A quoted "lesson 03-01".', // 12-13: allowed
  ].join('\n'), 1, r);
  assert.deepEqual(r.errors.map((e) => e.line), [1, 2, 10], r.errors.map((e) => `${e.line} ${e.msg}`).join('\n'));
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
  assert.match(checkPredictor({ ...tp, mode: 'guess' }).join('\n'), /mode "guess" is tactic, rewrite or territory/);
  assert.match(checkPredictor({ ...tp, mode: 'territory' }).join('\n'), /territory mode needs a candidate that closes the goal/);
  assert.deepEqual(checkPredictor({ ...tp, mode: 'rewrite' }), []);
  assert.deepEqual(checkTruthModel(JSON.parse(fixture(`labs/models/truth-table/${CH}/connectives.json`))).problems, []);
  assert.match(checkTruthModel({ v: 1, formulas: [{ id: 'x', text: 'p ∧' }] }).problems[0], /formula x/);
});

test('quantifier game: parser, best play and the Lean statement CI decides', () => {
  const { problems, statements } = checkQuantModel(JSON.parse(fixture(`labs/models/quantifier-game/${CH}/order.json`)));
  assert.deepEqual(problems, []);
  assert.deepEqual(statements.map((s) => s.truth), [true, false, false, true, true]);
  const [fe, ef] = statements;
  assert.equal(showStatement(fe.st, fe.ast), '∀ n : Fin 5, ∃ m : Fin 5, n < m ∨ n = 4');
  assert.equal(quantLean(ef.st, ef.ast).example, 'example : ¬ (∃ m : Fin 5, ∀ n : Fin 5, (m.val > n.val)) := by decide');
  // best play: ∀ answers ∃'s m with n = m (nothing is below 0 … m), and ∃ answers ∀'s n with n + 1
  assert.equal(bestMove(ef.st, ef.ast, 1, { m: 2 }), 2);
  assert.equal(bestMove(fe.st, fe.ast, 1, { n: 2 }), 3);
  // Lean's Nat: truncated subtraction, x / 0 = 0, x % 0 = x
  const st = { quantifiers: [{ q: 'forall', var: 'x', k: 3 }, { q: 'exists', var: 'y', k: 1 }] };
  assert.equal(value(st, parseBody('x - 5 = 0 /\\ x / 0 = 0 /\\ x % 0 = x').ast), true);
  assert.match(parseBody('n <').error, /ends too early/);
  const bad = checkQuantModel({ v: 1, statements: [
    { id: 'one', quantifiers: [{ q: 'forall', var: 'n', k: 7 }, { q: 'exists', var: 'm', k: 2 }], body: 'n < m' },
    { id: 'two', quantifiers: [{ q: 'forall', var: 'n', k: 2 }, { q: 'forall', var: 'm', k: 2 }], body: 'n < q' },
    { id: 'Bad', quantifiers: [{ q: 'exists', var: 'n', k: 2 }, { q: 'forall', var: 'n', k: 2 }], body: 'n < ' },
  ] }).problems.join('\n');
  for (const want of [/k is an integer from 1 to 6/, /needs at least one ∀ and one ∃/, /q is not bound/, /bound twice/, /lowercase/, /ends too early/]) assert.match(bad, want);
});

test('mutation arena: the data contract', () => {
  const d = JSON.parse(fixture(`generated/labs/mutation-arena/${CH}/Cap.json`));
  assert.deepEqual(checkArena(d), []);
  assert.ok(d.mutants.some((m) => m.kind === 'hand') && d.mutants.some((m) => m.kind === 'systematic'));
  const bad = structuredClone(d);
  bad.mutants[0].killedBy = ['nope'];
  delete bad.mutants[0].after;
  bad.statements = bad.statements.slice(0, 1);
  const p = checkArena(bad).join('\n');
  for (const want of [/at least two statements/, /shows the line before and after/, /killedBy names statements/]) assert.match(p, want);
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

/* ---------------- registries: {{tactic}}, {{name}} and the reference anchors ---------------- */

test('registry: engine ids, display names, aliases and forms; the schedule stands in when no registry exists', async () => {
  const { tacticIndex, constructIndex, introducedBy, kindToken } = await import('../lib/registry.mjs');
  const reg = { file: 'generated/tactics.core.json', data: { package: 'core', entries: [
    { id: 'rcases', kind: 'Lean.Parser.Tactic.rcases', meaning: 'splits a hypothesis', introducedBy: [{ path: '*', lesson: '05-02' }] },
    { id: 'then-all', kind: 'Lean.Parser.Tactic.«tactic_<;>_»', meaning: 'runs a tactic on every goal', introducedBy: [{ path: '*', lesson: '05-04' }] },
    { id: 'cdot', kind: 'Lean.cdot', introducedBy: [{ path: '*', lesson: '04-02' }] },
    { id: 'rw', kind: 'Lean.Parser.Tactic.rwSeq', introducedBy: [{ path: '*', lesson: '07-02' }] },
    { id: 'rw-at', kind: 'Lean.Parser.Tactic.rwSeq', introducedBy: [{ path: '*', lesson: '07-03' }] },
  ] } };
  const sched = { file: 'generated/schedule.tactics.json', data: { entries: [
    { key: '<;>', name: '<;>', form: null, introduced_in: [{ lesson: '05-04' }] },
    { key: '·', name: '·', form: null, introduced_in: [{ lesson: '04-02' }] },
    { key: 'rw (at-location)', name: 'rw', form: 'at-location', introduced_in: [{ lesson: '07-03' }] },
  ] } };
  assert.equal(kindToken('Lean.Parser.Tactic.«tactic_<;>_»'), '<;>');
  const t = tacticIndex({ regs: [reg], schedule: sched });
  assert.equal(t.resolve('<;>').id, 'then-all');
  assert.equal(t.resolve('<;>').display, '<;>');
  assert.equal(t.resolve('·').id, 'cdot');
  assert.equal(t.resolve('rcases').meaning, 'splits a hypothesis');
  assert.equal(t.resolve('rw-at').display, 'rw (at-location)');
  assert.equal(t.resolve('rw').id, 'rw');
  assert.equal(t.resolve('simp'), null);
  assert.ok(introducedBy(t.resolve('rcases'), '05-02') && !introducedBy(t.resolve('rcases'), '05-01'));
  // Constants are keyed by `constant`; notation by id.
  const c = constructIndex({ regs: [{ file: 'generated/constructs.core.json', data: { package: 'core', entries: [
    { id: 'Iff.mp', constant: 'Iff.mp', meaning: 'the forward direction', introducedBy: [{ path: '*', lesson: '05-04' }] },
    { id: 'iff', constant: null, reading: 'if and only if', introducedBy: [{ path: '*', lesson: '05-04' }] },
  ] } }], schedule: null });
  assert.equal(c.resolve('Iff.mp').meaning, 'the forward direction');
  assert.equal(c.resolve('iff'), null);
  assert.equal(c.notation[0].reading, 'if and only if');
  // The fixture has only the schedule seeds.
  const fx = (f) => ({ file: f, data: JSON.parse(fixture(`generated/${f}`)) });
  assert.ok(tacticIndex({ schedule: fx('schedule.tactics.json') }).resolve('rcases'));
  assert.ok(constructIndex({ schedule: fx('schedule.constructs.json') }).resolve('Or.inl'));
});

/* ---------------- course labels: badges, never comments, never copied ---------------- */

test('course labels: -- @at s1 -- @safe becomes a badge; the copy text and live links never carry it', async () => {
  const { stripLabels, highlightLabelled } = await import('../lib/lean-highlight.mjs');
  const src = 'theorem t (p : Prop) (h : p) : p := by\n  intro x -- @at s1 -- @safe\n  apply h -- @choice\n  exact h -- @at s3\n  rfl -- GAP';
  const s = stripLabels(src);
  assert.equal(s.text, 'theorem t (p : Prop) (h : p) : p := by\n  intro x\n  apply h\n  exact h\n  rfl -- GAP');
  assert.deepEqual(s.labels[1], { anchor: 's1', label: 'safe' });
  assert.deepEqual(s.labels[2], { anchor: null, label: 'choice' });
  assert.deepEqual(s.labels[3], { anchor: 's3', label: null });
  const hl = highlightLabelled(src);
  assert.equal((hl.html.match(/class="badge safe ln-badge"/g) || []).length, 1);
  assert.equal((hl.html.match(/class="badge choice ln-badge"/g) || []).length, 1);
  assert.doesNotMatch(hl.html, /@at|@safe|@choice/);
  const html = render('```lean\n' + src + '\n```', {});
  assert.match(html, /data-src="theorem t[^"]*rfl -- GAP"/);
  assert.doesNotMatch(html.match(/data-src="[^"]*"/)[0], /@/);
  // Proof Theater's source pane: badges, original line numbers, #guard_msgs pins left out.
  const pane = sourceHtml(src, 1, { hide: new Set([4]), hideNote: '-- left out' });
  assert.match(pane, /<span class="ln" data-line="2">.*class="badge safe ln-badge"/);
  assert.match(pane, /<span class="ln elided" data-elided="4">/);
  assert.doesNotMatch(pane, /data-line="4"|@safe/);
});

/* ---------------- Goal Tree: hypothesis deltas, dead ends, phone layout ---------------- */

test('goal tree: hypothesis deltas on nodes, a grafted dead end, and an indented layout for phones', async () => {
  const { hypDelta, deltaText, figureWarnings } = await import('../lib/figgen.mjs');
  const g = (hyps, target) => ({ hyps: hyps.map(([n, t]) => ({ names: [n], type: t })), target });
  assert.equal(deltaText(hypDelta(g([['h', 'p ∧ q']], 'q ∧ p'), g([['hp', 'p'], ['hq', 'q']], 'q ∧ p'))), '+ hp : p, + hq : q, − h');
  const ok = parseStates(fixture(`generated/states/${CH}/examples/OrSwap.json`)).decls[0];
  const wrong = parseStates(fixture(`generated/states/${CH}/demos/WrongSide.json`)).decls[0];
  for (const layout of ['layered', 'indented']) {
    const t = goalTreeSvg(ok, { id: `t-${layout}`, dead: [{ decl: wrong, anchor: 's3' }], layout });
    assert.deepEqual(t.problems, [], layout);
    assert.deepEqual(validateFigure(t.svg).filter((x) => !/KB/.test(x)), [], layout);
    assert.match(t.svg, new RegExp(`class="fig goal-tree ${layout}"`));
    assert.match(t.svg, /class="fig-card failed dead"/);
    assert.match(t.svg, /class="fig-arrow dead"/);
    assert.match(t.svg, /class="fig-delta"[^>]*>\+ hp : p, − h</);
    assert.ok(t.nodes.some((n) => n.dead));
  }
  const narrow = goalTreeSvg(ok, { id: 'n', layout: 'indented' });
  assert.ok(Number(/viewBox="0 0 (\d+)/.exec(narrow.svg)[1]) <= 360, 'the indented tree fits a phone');
  assert.match(goalTreeSvg(ok, { id: 'x', dead: [{ decl: wrong, anchor: 'nope' }] }).problems[0], /no step with anchor "nope"/);
  // Overprinting text lines are reported (warnings, DECISIONS/open-05-06-engine-and-site §4.1).
  assert.equal(figureWarnings('<svg><text x="10" y="284">first line here</text><text x="10" y="288">second line</text></svg>').length, 1);
  assert.deepEqual(figureWarnings('<svg><text x="10" y="284">one</text><text x="10" y="300">two</text></svg>'), []);
  assert.deepEqual(figureWarnings(fixture(`chapters/${CH}/figures/I900-two-doors.svg`)), []);
});

/* ---------------- lints added for chapter 05 ---------------- */

test('lints: fold bodies are off the core clock but still linted; copied Lean output must be generated; variant figure IDs', () => {
  const { blocks } = lint.extractProse('Core words here.\n\n:::deeper A title\nFold body words.\n:::\n\nMore core.');
  assert.deepEqual(blocks.map((b) => b.kind || 'core'), ['core', 'fold', 'fold', 'core']);
  const r = new lint.Report();
  lint.lintProse('f.md', ':::deeper\nThis simply works.\n:::', 1, r);
  assert.match(r.errors[0].msg, /banned word "simply"/);
  const outs = [lint.normOutput('F.lean:3:2: error: Type mismatch\n  h\nhas type\n  p\n')];
  const c = new lint.Report();
  lint.lintCopiedOutput('CONCEPTS.md', '```text\nerror: Type mismatch\n  h\nhas type\n  p\n```\n\n```text\nerror: Type mismatch\n  k\n```\n\n```text\nplain words\n```', outs, c);
  assert.equal(c.errors.length, 1);
  assert.equal(c.errors[0].line, 8);
  assert.ok(lint.FIGURE_ID.test('I19b') && lint.FIGURE_ID.test('I10') && !lint.FIGURE_ID.test('I10a'));
});

/* ---------------- Evaluation Stepper and Spot the Plausible Proof data ---------------- */

test('lab data: Evaluation Stepper models and Spot the Plausible Proof data', async () => {
  const { checkStepperModel, checkPlausible, defBlock } = await import('../lib/labdata.mjs');
  const model = JSON.parse(fixture(`labs/models/evaluation-stepper/${CH}/double.json`));
  const source = fixture(model.source);
  assert.deepEqual(checkStepperModel(model, { source }), []);
  assert.match(defBlock(source, 'sumTo'), /^def sumTo : Nat → Nat\n {2}\| 0 => 0/);
  const wf = 'def f : Nat → Nat\n  | 0 => 0\n  | n + 1 => f n\ntermination_by n => n\n';
  assert.match(checkStepperModel({ ...model, defs: ['f'] }, { source: wf }).join('\n'), /well-founded recursion/);
  assert.match(checkStepperModel({ ...model, traces: [{ id: 'X', frames: [{ expr: 'sorry' }] }] }).join('\n'), /lowercase|title|without sorry/);
  const cfg = JSON.parse(readFileSync(join(SITE, 'site.json'), 'utf8'));
  const pp = JSON.parse(fixture(`generated/labs/plausible-proof/${CH}/demos/SwapClaim.json`));
  assert.deepEqual(checkPlausible(pp, cfg.ai_tags), []);
  assert.match(checkPlausible({ ...pp, tag: 'correct' }, cfg.ai_tags).join('\n'), /correct item has no suspect lines/);
  assert.match(checkPlausible({ ...pp, tags: ['made-up', 'sorry-hidden'] }, cfg.ai_tags).join('\n'), /not in the AI taxonomy/);
  assert.ok(pp.verdicts.every((v) => v.says.length > 0), 'every verdict quotes a real tool run');
});

/* ---------------- paths and lenses ---------------- */

test('paths: expansion follows the engine; lens routes take the fast lane and the first-time lessons', async () => {
  const { expandPath, replaceLane, lensRoute, onLens } = await import('../lib/paths.mjs');
  assert.deepEqual(replaceLane(['a', '01-01', '01-02', '01-06', '02-01', 'b'], ['01-01', '01-02', '02-01'], ['01-00', '02-00']), ['a', '01-00', '01-06', '02-00', 'b']);
  const chapters = [
    { n: '01', lessons: [{ id: '01-00', lane: 'math-fast' }, { id: '01-01', lane: 'none' }, { id: '01-02', lane: 'none' }] },
    { n: '23', lessons: [{ id: '23-00', lane: 'first-time', branch: 'software' }, { id: '23-01', lane: 'none', branch: 'software' }] },
    { n: '35', lessons: [{ id: '35-00', lane: 'first-time', branch: 'math' }, { id: '35-01', lane: 'none', branch: 'math' }] },
  ];
  const pj = {
    essentials_lessons: ['01-01', '01-02'], math_fast_lane: { replaces: ['01-01', '01-02'], with: ['01-00'] }, checkpoints: { CP1: { after: '01' } },
    paths: {
      e: { steps: [{ lessons: '@essentials_lessons', alternative: 'math_fast_lane' }, { checkpoint: 'CP1' }, { capstone: 'essentials' }] },
      s: { steps: [{ chapters: ['01', '23'], exclude_lanes: ['math-fast'], lens_lessons: ['23-00'] }] },
      m: { steps: [{ chapters: ['35'], lens_lessons: ['35-00'] }] },
      x: { steps: [{ path: 's' }, { drills: true }] },
    },
  };
  const e = expandPath(pj, chapters, 'e');
  assert.deepEqual(e.lessons, ['01-01', '01-02']);
  assert.deepEqual(e.fast, ['01-00']);
  assert.deepEqual(e.steps.map((x) => x.kind), ['lesson', 'lesson', 'checkpoint', 'capstone']);
  const byId = new Map(chapters.flatMap((c) => c.lessons.map((l) => [l.id, l])));
  assert.deepEqual(lensRoute(e, 'math', byId), ['01-00']);
  assert.deepEqual(lensRoute(e, 'code', byId), ['01-01', '01-02']);
  const s = expandPath(pj, chapters, 's');
  assert.deepEqual(lensRoute(s, 'code', byId), ['01-01', '01-02', '23-01'], 'software first-time lessons are not on the Code lens');
  assert.deepEqual(lensRoute(s, 'math', byId), ['01-01', '01-02', '23-00', '23-01']);
  assert.deepEqual(lensRoute(expandPath(pj, chapters, 'm'), 'math', byId), ['35-01'], 'math first-time lessons are not on the Math lens');
  assert.deepEqual(expandPath(pj, chapters, 'x').steps.map((x) => x.id), ['01-01', '01-02', '23-00', '23-01', 'drills']);
  assert.ok(onLens({ lane: 'first-time', branch: 'software' }, 'both'));
});

test('paths: a path_choice makes one variant per choice, each closed over `requires` as the engine does', async () => {
  const { expandPath, closeRequires } = await import('../lib/paths.mjs');
  const chapters = [
    { n: '01', lessons: [{ id: '01-00', lane: 'math-fast' }, { id: '01-01', lane: 'none' }, { id: '01-02', lane: 'none', requires: [] }] },
    { n: '09', lessons: [{ id: '09-01', lane: 'none' }, { id: '09-06', lane: 'none' }] },
    { n: '44', lessons: [{ id: '44-01', lane: 'none', requires: ['09-06'] }] },
  ];
  const pj = {
    math_fast_lane: { replaces: ['01-01'], with: ['01-00'] }, checkpoints: { CP4: { after: '44' } },
    paths: {
      full: { steps: [{ chapters: ['01', '09'], alternative: 'math_fast_lane' }, { capstone: 'b' }] },
      express: { steps: [{ lessons: ['01-00', '01-02', '09-01'] }, { capstone: 'b' }] },
      mm: { steps: [{ path_choice: ['full', 'express'], closure: true }, { chapters: ['44'] }, { checkpoint: 'CP4' }, { drills: true }] },
    },
  };
  const m = expandPath(pj, chapters, 'mm');
  assert.deepEqual(m.variants.map((v) => v.via), ['full', 'express']);
  // the first variant is the path's own lists, and keeps the chosen path's fast lane (the engine's variant 2)
  assert.deepEqual(m.lessons, ['01-01', '01-02', '09-01', '09-06', '44-01']);
  assert.deepEqual(m.fast, ['01-00', '01-02', '09-01', '09-06', '44-01']);
  // through express, the closure supplies 09-06 before the first Mastery lesson, marked as such
  const x = m.variants[1];
  assert.deepEqual(x.steps.map((s) => s.id), ['01-00', '01-02', '09-01', 'b', '09-06', '44-01', 'CP4', 'drills']);
  assert.deepEqual(x.steps.filter((s) => s.closure).map((s) => s.id), ['09-06']);
  assert.equal(x.fast, null);
  assert.equal(expandPath(pj, chapters, 'full').variants, null);
  // closeRequires follows requires transitively and never repeats a lesson the variant has
  assert.deepEqual(closeRequires([{ kind: 'lesson', id: '09-06' }, { kind: 'lesson', id: '44-01' }], chapters).map((s) => s.id), ['09-06', '44-01']);
});

/* ---------------- the code font ---------------- */

/** The cmap of a WOFF2 file: the code points it maps (enough of the format to read one table). */
function woff2Cmap(buf) {
  let o = 48;
  const num = buf.readUInt16BE(12);
  const b128 = () => { let v = 0; for (let k = 0; k < 5; k++) { const b = buf[o++]; v = v * 128 + (b & 127); if (!(b & 128)) return v; } return v; };
  const TAGS = ['cmap', 'head', 'hhea', 'hmtx', 'maxp', 'name', 'OS/2', 'post', 'cvt ', 'fpgm', 'glyf', 'loca', 'prep'];
  const dir = [];
  for (let k = 0; k < num; k++) {
    const flags = buf[o++];
    let tag = TAGS[flags & 63] || '?';
    if ((flags & 63) === 63) { tag = buf.toString('latin1', o, o + 4); o += 4; }
    const orig = b128();
    const tv = flags >> 6;
    const transformed = tag === 'glyf' || tag === 'loca' ? tv === 0 : tv !== 0;
    dir.push({ tag, len: transformed ? b128() : orig });
  }
  const data = brotliDecompressSync(buf.subarray(o, o + buf.readUInt32BE(20)));
  let at = 0;
  for (const d of dir) { if (d.tag === 'cmap') break; at += d.len; }
  const cm = data.subarray(at);
  const cps = new Set();
  for (let k = 0; k < cm.readUInt16BE(2); k++) {
    const sub = cm.subarray(cm.readUInt32BE(4 + k * 8 + 4));
    const fmt = sub.readUInt16BE(0);
    if (fmt === 4) {
      const seg = sub.readUInt16BE(6) / 2;
      for (let s = 0; s < seg; s++) { const end = sub.readUInt16BE(14 + s * 2), start = sub.readUInt16BE(16 + seg * 2 + s * 2); for (let c = start; c <= end && c < 0xffff; c++) cps.add(c); }
    } else if (fmt === 12) {
      for (let g = 0; g < sub.readUInt32BE(12); g++) { const a = sub.readUInt32BE(16 + g * 12), b = sub.readUInt32BE(20 + g * 12); for (let c = a; c <= b; c++) cps.add(c); }
    }
  }
  return cps;
}

test('font: Prove It Mono covers every glyph of the reading table, and ⟨ ⟩ come from it', () => {
  for (const f of ['prove-it-mono-regular.woff2', 'prove-it-mono-semibold.woff2']) {
    const buf = readFileSync(join(SITE, 'assets', 'fonts', f));
    assert.equal(buf.toString('latin1', 0, 4), 'wOF2');
    assert.ok(buf.length <= 64 * 1024, `${f} is ${buf.length} bytes`);
    const cps = woff2Cmap(buf);
    const missing = UNICODE.flatMap(([g]) => [...g]).filter((ch) => !cps.has(ch.codePointAt(0)));
    assert.deepEqual(missing, [], f);
    for (const ch of '⟨⟩∀∃→↔∧∨¬⊢ℕℝ✓✗◆●') assert.ok(cps.has(ch.codePointAt(0)), `${ch} in ${f}`);
  }
  assert.match(readFileSync(join(SITE, 'assets', 'fonts', 'OFL.txt'), 'utf8'), /SIL OPEN FONT LICENSE Version 1\.1/);
  assert.match(readFileSync(join(SITE, 'assets', 'course.css'), 'utf8'), /--mono: "Prove It Mono"/);
});

test('livelink: a #url= link for long sources', async () => {
  const { liveUrlLink } = await import('../lib/livelink.mjs');
  const u = liveUrlLink('https://raw.githubusercontent.com/x/y/main/a (b).lean');
  assert.equal(u, 'https://live.lean-lang.org/#project=mathlib-stable&url=https%3A%2F%2Fraw.githubusercontent.com%2Fx%2Fy%2Fmain%2Fa%20%28b%29.lean');
  assert.equal(decodeLiveLink(u).url, 'https://raw.githubusercontent.com/x/y/main/a (b).lean');
});

test('lints: a document may say a ./prove command is missing only while the engine lacks it', () => {
  const engine = { stubs: new Set(['sandbox']), sets: true };
  const run = (src, opts) => { const r = new lint.Report(); lint.lintCommandClaims('x.md', src, r, { engine, ...opts }); return r.errors; };
  // the essentials capstone's documents, round 1: every one of these lines must fail
  const stale = [
    'The capstone\'s grader, `./prove check --capstone essentials`, is not available in this build of the engine yet: it stops.',
    '| `sort/` | option (a) | `./prove check --capstone essentials` (not available yet) |',
    'That grader is not available yet (capstone README). Until it lands, `./prove axioms` on this file is the check you can run.',
  ];
  for (const s of stale) assert.equal(run(s, { setId: 'capstone-essentials' }).length, 1, s);
  // in a chapter, only a line that names a ./prove command counts
  assert.equal(run('`./prove axioms` is not implemented yet.').length, 1);
  assert.equal(run('This option is not available yet at CP1.').length, 0);
  // a quoted message, a stub command, a pending set, a code fence and a lint-allow marker are left alone
  assert.equal(run('a function body that throws "not implemented"; `./prove axioms` catches it').length, 0);
  assert.equal(run('`./prove check --sandbox` is not implemented yet.').length, 0);
  assert.equal(run('Until it lands, check a copy.', { setId: 'CP2', pending: ['CP2'] }).length, 0);
  assert.equal(run('```\n./prove check is not available yet\n```').length, 0);
  assert.equal(run('<!-- lint-allow: command-claim reason=quoting-old-text -->\n`./prove check` was not available yet in v1.').length, 0);
  // without an engine (the fixture course) the lint is off
  const r = new lint.Report(); lint.lintCommandClaims('x.md', '`./prove check` is not available yet', r, {}); assert.equal(r.errors.length, 0);
  // the course itself: engine facts and set IDs
  const e = lint.engineCommands(join(SITE, '..'));
  // `--sandbox` landed in the Mastery pre-flight (2026-12-08): no learner command is a stub now
  assert.ok(e && e.sets && !e.stubs.has('sandbox'));
  assert.equal(lint.setOfDoc('capstones/essentials/sort/README.md'), 'capstone-essentials');
  assert.equal(lint.setOfDoc('checkpoints/CP2-after-12/README.md'), 'CP2');
  assert.equal(lint.setOfDoc('chapters/03-statements-are-types/README.md'), null);
});

test('lint: a spine chapter from 03 to 12 needs a Mathlib live link inside a :::from-math fold (§2.7)', () => {
  const run = (n, dirs) => { const r = new lint.Report(); lint.lintChapterLessons({ chapter: n, folder: `chapters/${n}-x` }, [dirs], r); return r.errors.filter((e) => /Mathlib live link/.test(e.msg)).length; };
  const fm = (body) => ({ name: 'from-math', args: { pos: [], kv: {} }, body });
  assert.equal(run('06', [fm('words only')]), 1);
  assert.equal(run('06', [fm('a practice link {{live 06-x/exercises/01-ex1-a/A}}')]), 1);
  assert.equal(run('06', [{ name: 'deeper', args: { pos: [], kv: {} }, body: '{{live 06-x/live/A}}' }]), 1);
  assert.equal(run('06', [fm('optional: {{live 06-x/live/SquareNotUniform#square_not_uniform}}')]), 0);
  assert.equal(run('02', [fm('words only')]), 0);
  assert.equal(run('13', [fm('words only')]), 0);
});

/* ---------------- reading-time floor (AUDIT-LOG/09, fixer round 4) ---------------- */

test('readingFloor counts on-clock words, code included, and skips folds, cards, feedback, bands and commit keys', () => {
  const words = (n, w = 'word') => Array.from({ length: n }, () => w).join(' ');
  const beats = [
    { name: 'COMMIT', text: `\`\`\`commit\nid: a\nkind: choice\nprompt: ${words(10)}\nchoice: x | ${words(3)} | misc=M25\nchoice: y | ${words(2)} | correct\nfeedback: x | ${words(50)}\n\`\`\`\n` +
      `\`\`\`commit\nid: b\nkind: number\nprompt: ${words(4)}\nanswer: {{fact k#a goals_after}}\nband: exact | ${words(20)}\nband: low | ${words(20)} | misc=M1\n\`\`\`\n` },
    { name: 'LAB', text: ':::lab proof-theater model=x\n' },
    { name: 'REASON', text: `${words(150)}\n\n\`\`\`lean\n${words(40, 'theorem')}\n\`\`\`\n\n:::fold Open me\n${words(500)}\n:::\n` },
    { name: 'EXPLAIN IT', text: 'Write.' },
    { name: 'CARDS', text: words(300) },
  ];
  const ex = [
    { id: '09-06-ex1', tier: 'warm-up', minutes: 5 },
    { id: '09-06-ex2', tier: 'core', minutes: 10 },
    { id: '09-06-ex2m', tier: 'core', minutes: 8 },
    { id: '09-06-st', tier: 'read-state', minutes: 8 },
  ];
  const t = lint.readingFloor(beats, ex);
  // The prompts (10 + 4) and the choices' text (3 + 2), never keys, tags, feedback or bands, + prose
  // 150 + code 40 + "Write." 1 = 210 words (the directive line `:::lab …` has no quoted text), 2
  // minutes at 200 a minute.
  assert.equal(t.words, 210);
  assert.equal(t.read, 2);
  assert.equal(t.commits, 2);
  assert.equal(t.labs, 1);
  assert.equal(t.practice, 13); // warm-up 5 + the shorter of the lens pair 8; read-state is off the clock
  assert.equal(t.explain, lint.FLOOR_COST.explain);
  assert.equal(t.floor, 2 + 2 * lint.FLOOR_COST.commit + lint.FLOOR_COST.lab + 13 + lint.FLOOR_COST.explain);
});

test('lintRouteRefs: a back-reference off some route needs an alternative or a qualifier (AUDIT-LOG/07)', () => {
  const routes = [
    { name: 'core', ids: ['01-05', '02-03', '07-01', '08-05', '08-06'] },
    { name: 'fast lane', ids: ['01-05', '02-00', '07-01', '08-06'] },
  ];
  const run = (body, id = '07-01') => { const r = new lint.Report(); lint.lintRouteRefs('f.md', body, 1, id, routes, r); return r.errors; };
  // Off the fast lane, with nothing to stand in for it.
  assert.equal(run('The rows of `MyNat.add` in {{lesson 02-03}}.').length, 1);
  // A plain "lesson NN-LL" counts too, and a code span is not prose.
  assert.equal(run('Lesson 02-03 called it a row.').length, 1);
  assert.equal(run('Run `lesson 02-03` here.').length, 0);
  // An alternative joined by "or", or a qualifier anywhere in the paragraph, is enough.
  assert.equal(run('The rows in {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane).').length, 0);
  assert.equal(run('The rows in {{lesson 02-03}} or {{lesson 02-00}}.').length, 0);
  assert.equal(run('Strong induction (on the core paths, {{lesson 08-05}}) works.', '08-06').length, 0);
  // A range or an unrelated lesson in the same sentence is not an alternative.
  assert.equal(run('That is the work of {{lesson 01-05}} to {{lesson 02-03}}.').length, 1);
  // Forward pointers and lessons on every route are not flagged; neither is code in a fence.
  assert.equal(run('See {{lesson 08-06}} later.').length, 0);
  assert.equal(run('```\n{{lesson 02-03}}\n```').length, 0);
});

/* ---------------- {{time CPn}} (DECISIONS/open-CP3M-requests §9) ---------------- */

test('md: {{time CPn}} quotes a checkpoint time; {{time NN lens}} keeps its form', () => {
  const calls = [];
  const errs = [];
  const ctx = { time: (k, lens) => { calls.push([k, lens]); return k === 'CP3-M' ? '2 h 49 min' : '1 h'; }, error: (m) => errs.push(m) };
  const html = render('About {{time CP3-M}}, and {{time 30 math}}.', ctx);
  assert.match(html, /data-time="CP3-M">2 h 49 min/);
  assert.match(html, /data-time="30 math">1 h/);
  assert.deepEqual(calls, [['CP3-M', null], ['30', 'math']]);
  assert.equal(errs.length, 0);
  render('{{time 30}} and {{time CP3-X}}.', ctx);
  assert.equal(errs.length, 2, 'a chapter number alone, or a malformed checkpoint ID, fails');
});
