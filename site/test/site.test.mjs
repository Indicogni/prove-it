// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Whole-build tests: the fixture course builds with zero lint errors and every block renders;
// broken lessons fail with precise messages; the course repository itself builds.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, cpSync, mkdtempSync, writeFileSync, rmSync, existsSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const SITE = join(HERE, '..');
const REPO = join(SITE, '..');
const CH = '98-fixture-every-block';
const L1 = `chapters/${CH}/lessons/01-every-block.md`;
const PAGE = `learn/prove-it/${CH}/01-every-block/index.html`;

function buildFixture(mutate) {
  const dir = mkdtempSync(join(tmpdir(), 'prove-it-site-'));
  cpSync(join(SITE, 'test-fixtures', 'course'), join(dir, 'course'), { recursive: true });
  if (mutate) mutate(join(dir, 'course'));
  const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--root', join(dir, 'course'), '--out', join(dir, 'dist')], { encoding: 'utf8' });
  return { ...r, dir };
}
const edit = (root, f, fn) => writeFileSync(join(root, f), fn(readFileSync(join(root, f), 'utf8')));

test('build: the fixture builds with zero lint errors, and every block renders', () => {
  const r = buildFixture();
  try {
    assert.equal(r.status, 0, r.stdout + r.stderr);
    assert.match(r.stdout, /lint: 0 errors/);
    const d = join(r.dir, 'dist');
    for (const f of ['_headers', '_redirects', '404.html', 'learn/prove-it/index.html', 'learn/prove-it/sitemap.xml', 'learn/prove-it/404.html', 'learn/prove-it/progress/index.html',
      'learn/prove-it/reference/index.html', 'learn/prove-it/labs/index.html', 'learn/prove-it/review/index.html', 'learn/prove-it/start/index.html', `learn/prove-it/${CH}/index.html`, PAGE,
      'learn/prove-it/assets/course.css', 'learn/prove-it/assets/figures.css', 'learn/prove-it/assets/theme.js', 'learn/prove-it/assets/course.js',
      'learn/prove-it/assets/labs/runtime.js', 'learn/prove-it/assets/labs/state-parse.js', 'learn/prove-it/assets/labs/prop.js', 'learn/prove-it/assets/labs/quant.js', 'learn/prove-it/assets/labs/quantifier-game.js', 'learn/prove-it/assets/labs/mutation-arena.js', 'learn/prove-it/assets/labs/lean-highlight.js',
      `learn/prove-it/assets/data/proof-theater/${CH}/examples/OrSwap.json`, `learn/prove-it/assets/data/tactic-predictor/${CH}/examples/OrSwap.json`,
      `learn/prove-it/assets/data/truth-table/${CH}/connectives.json`, `learn/prove-it/assets/data/quantifier-game/${CH}/order.json`, `learn/prove-it/assets/data/mutation-arena/${CH}/Cap.json`, 'learn/prove-it/assets/data/course.json', 'learn/prove-it/assets/data/cards.json',
      `learn/prove-it/assets/data/evaluation-stepper/${CH}/double.json`, `learn/prove-it/assets/data/plausible-proof/${CH}/demos/SwapClaim.json`,
      'learn/prove-it/assets/labs/goal-tree.js', 'learn/prove-it/assets/labs/evaluation-stepper.js', 'learn/prove-it/assets/labs/plausible-proof.js',
      'learn/prove-it/assets/pages.css', 'learn/prove-it/assets/fonts/prove-it-mono-regular.woff2', 'learn/prove-it/assets/fonts/OFL.txt',
      'learn/prove-it/paths/index.html', 'learn/prove-it/paths/essentials/index.html', 'learn/prove-it/paths/fixture/index.html']) assert.ok(existsSync(join(d, f)), f);
    const html = readFileSync(join(d, PAGE), 'utf8');
    const blocks = [
      'class="commit"', 'data-kind="number"', 'data-answer="2"', 'class="reveal"', 'class="fold"', 'callout math', 'callout lean', 'callout paper', 'callout misc', 'callout np"', 'callout np system',
      'class="rte"', 'class="built-but"', 'class="familiar" data-lens="code"', 'class="familiar" data-lens="math"', 'class="pair"', 'fold side from-code', 'fold side from-math',
      'fold side deeper', 'fold side preview', 'data-lab="proof-theater"', 'data-lab="tactic-predictor"', 'data-lab="truth-table"', 'data-lab="quantifier-game"', 'class="qg-static"', 'data-lab="mutation-arena"', 'class="ma-table"', 'Caps at 11 instead of 10', 'class="state"', 'class="steps"',
      'class="fig goal-tree layered"', 'class="fig goal-tree indented"', 'id="fig-i900"', 'class="misread"', 'class="exercises"', 'class="lens-pair"', 'class="out"', 'class="tactic-ref"', 'class="name-ref"',
      'class="goal-inline"', 'class="live"', 'https://live.lean-lang.org/#project=mathlib-stable&amp;codez=', 'class="lesson"', 'class="strip"', 'Tactics so far',
      'class="badge safe"', 'class="badge choice"', 'data-lang="lean"', 'data-lang="sh"', 'data-lang="toml"', 'data-lang="text"', '<table>', '<blockquote>',
      'data-lab="goal-tree"', 'data-lab="evaluation-stepper"', 'data-lab="plausible-proof"', 'class="badge safe ln-badge"', 'class="fig-card failed dead"',
      'class="tree-wide"', 'class="tree-narrow"', 'class="ex-live"', 'Try it in your browser', 'data-browser-for="98-01-ex2m"', 'class="es-stuck"', 'Tactic `rfl` failed',
    ];
    for (const b of blocks) assert.ok(html.includes(b), b);
    // Facts, versions and generated goals, never hand-typed.
    assert.match(html, /Lean shows <span class="fact"[^>]*>2<\/span> goals/);
    assert.match(html, /Lean <span class="fact">4\.36\.0<\/span>, Mathlib <span class="fact">v4\.36\.0<\/span>, facts from <span class="fact">\d{4}-\d{2}-\d{2}<\/span>/);
    assert.match(html, /<span class="iv-l iv-case"><span title="[^"]*">case inl<\/span><\/span>/);
    assert.match(html, /✗ error<\/span>: Type mismatch/);
    // Course labels are badges: no `-- @at`/`@safe` comment reaches a page, a copy button or the theater's data.
    assert.doesNotMatch(html.replace(/<[^>]+>/g, ''), /--\s*@(at|safe|choice)\b/);
    for (const m of html.matchAll(/data-src="([^"]*)"/g)) assert.doesNotMatch(m[1], /@(at|safe|choice)\b/);
    // Browser versions of Essentials practice: lean4web links that decode to the starter.
    const links = [...html.matchAll(/href="(https:\/\/live\.lean-lang\.org\/[^"]+)"/g)].map((m) => m[1].replace(/&amp;/g, '&'));
    assert.ok(links.length >= 4, `${links.length} live links`);
    // Proof Theater's static fallback: highlighted source lines and every step.
    assert.match(html, /<span class="ln" data-line="12">/);
    assert.equal((html.match(/<li class="step/g) || []).length, 18, 'six steps each in the theater fallback, :::steps and {{steps}}');
    // Lens variants and their order hooks.
    assert.match(html, /<div class="lens-pair"><article class="ex" id="98-01-ex2" data-ex="98-01-ex2" data-lens="code">/);
    // Hints: four levels each.
    assert.equal((html.match(/data-ex="98-01-ex1" data-level="\d"/g) || []).length, 4);
    // CSP, headers, sitemap, redirects.
    assert.match(readFileSync(join(d, '_headers'), 'utf8'), /^\/learn\/prove-it\/\*\n {2}Strict-Transport-Security[\s\S]*script-src 'self'; style-src 'self'[\s\S]*frame-ancestors 'none'/);
    const red = readFileSync(join(d, '_redirects'), 'utf8');
    assert.match(red, /^\/learn\/prove-it\/98-01 \/learn\/prove-it\/98-fixture-every-block\/01-every-block\/ 301$/m);
    // Short URLs are forwarding pages, not _redirects rows (Cloudflare's 2,000-rule limit).
    assert.doesNotMatch(red, /\/x\//);
    assert.match(readFileSync(join(d, 'learn/prove-it/x/98-01-ex2m/index.html'), 'utf8'), /<meta http-equiv="refresh" content="0; url=\/learn\/prove-it\/98-fixture-every-block\/01-every-block\/#98-01-ex2m">/);
    assert.match(readFileSync(join(d, 'learn/prove-it/sitemap.xml'), 'utf8'), /<loc>https:\/\/indicogni\.com\/learn\/prove-it\/98-fixture-every-block\/01-every-block\/<\/loc>/);
    // No inline styles or scripts anywhere; every page loads the blocking theme script.
    for (const f of ['learn/prove-it/index.html', PAGE]) {
      const t = readFileSync(join(d, f), 'utf8');
      assert.doesNotMatch(t, /\sstyle=|<style|<script>(?!<\/script>)/);
      assert.match(t, /<script src="\/learn\/prove-it\/assets\/theme\.js"><\/script>/);
    }
    // The lab data carries the source and the exact goal text.
    const pt = JSON.parse(readFileSync(join(d, `learn/prove-it/assets/data/proof-theater/${CH}/examples/OrSwap.json`), 'utf8'));
    assert.match(pt.source, /theorem or_swap/);
    assert.doesNotMatch(pt.source, /@safe|@at /);
    // Goal Tree data: nodes with Lean's text, a dead branch, the step that made each node.
    const gtFile = readdirSync(join(d, `learn/prove-it/assets/data/goal-tree/${CH}/examples`)).find((f) => f.startsWith('OrSwap'));
    const gt = JSON.parse(readFileSync(join(d, `learn/prove-it/assets/data/goal-tree/${CH}/examples`, gtFile), 'utf8'));
    assert.ok(gt.nodes.some((n) => n.dead) && gt.nodes.every((n) => typeof n.text === 'string' && n.text.includes('⊢')));
    // The Evaluation Stepper ships Lean's real failure for the stuck trace.
    const es = JSON.parse(readFileSync(join(d, `learn/prove-it/assets/data/evaluation-stepper/${CH}/double.json`), 'utf8'));
    assert.match(es.traces.find((t) => t.stuck).stuck.text, /Tactic `rfl` failed/);
    // The front door: way-in form, persona cards, path cards with per-lens times, the path filter.
    const home = readFileSync(join(d, 'learn/prove-it/index.html'), 'utf8');
    for (const b of ['class="way-in"', 'class="persona"', 'class="path-card"', 'class="lt3"', 'data-filter="path"', 'data-paths="essentials fixture"', 'Start in your browser', 'id="way-in"']) assert.ok(home.includes(b), b);
    // {{time NN lens}} in a chapter README (DECISIONS/open-05-readme-times).
    assert.match(readFileSync(join(d, `learn/prove-it/${CH}/index.html`), 'utf8'), /Its core time is <span class="fact" data-time="98 both">\d+ min<\/span>/);
    const pathPage = readFileSync(join(d, 'learn/prove-it/paths/essentials/index.html'), 'utf8');
    assert.match(pathPage, /data-use-path="essentials"/);
    assert.match(pathPage, /98-01/);
    const course = JSON.parse(readFileSync(join(d, 'learn/prove-it/assets/data/course.json'), 'utf8'));
    assert.deepEqual(course.paths.map((p) => p.name), ['essentials', 'fixture']);
    assert.equal(course.paths[0].lens.both.written, 1);
    assert.equal(pt.steps[1].after[0].text, 'case inl\np q : Prop\nhp : p\n⊢ q ∨ p');
  } finally { rmSync(r.dir, { recursive: true, force: true }); }
});

test('build: broken lessons fail with precise errors', () => {
  const r = buildFixture((root) => {
    edit(root, L1, (s) => s
      .replace('{{fact 98-fixture-every-block/examples/OrSwap#s2 goals_after}} goals at that point', '{{fact no/such/key goals_after}} goals at that point')
      .replace(':::reveal b', ':::reveal q')
      .replace('Disjunction elimination:', 'Disjunction elimination, obviously:')
      .replace('introduces: [rcases, left, right]', 'introduces: [rcases, left]')
      .replace('caption="What you\'re looking at: the proof of or_swap', 'caption="Look: the proof of or_swap')
      .replace('> Lean has no opinion about what you meant.', 'After intro the goal is ⊢ q ∨ p, as we typed it.')
      .replace(':::paper', ':::did-not-show')
      .replace(':::state 98-fixture-every-block/examples/OrSwap@s2 after', ':::state 98-fixture-every-block/examples/OrSwap@s9 after')
      .replace('misread="you must open both doors to prove p ∨ q"', '')
      .replace('  rcases h with hp | hq -- @at s2 -- @safe\n```', '  rcases h with hp | hq -- @at s2 -- @safe\n  done\n```'));
  });
  try {
    assert.equal(r.status, 1, r.stdout);
    for (const want of [
      /unknown fact key "no\/such\/key"/, /commit "b" has no :::reveal b/, /:::reveal q has no matching commit/, /banned word "obviously"/,
      /introduces differs from the schedule in chapter\.json: missing \"right\"/, /caption must start with "What you're looking at:"/,
      /hand-typed proof state/, /:::did-not-show is retired; use :::not-proved/, /needs a :::paper block/, /no step with anchor "s9"/,
      /:::figure needs misread=/, /lean fragment is not part of any committed \.lean file/,
    ]) assert.match(r.stdout, want);
  } finally { rmSync(r.dir, { recursive: true, force: true }); }
});

test('build: figure rules and lab data are enforced', () => {
  const r = buildFixture((root) => {
    edit(root, `chapters/${CH}/figures/I900-two-doors.svg`, (s) => s.replace('<rect class="fig-fill" x="8"', '<rect fill="#ff0000" x="8"').replace(/<desc>[\s\S]*?<\/desc>/, ''));
    edit(root, `generated/labs/tactic-predictor/${CH}/examples/OrSwap.json`, (s) => s.replace('"result": "error"', '"result": "maybe"'));
    edit(root, `labs/models/truth-table/${CH}/connectives.json`, (s) => s.replace('"p ∧ ¬p"', '"p ∧ ∧ p"'));
    edit(root, `labs/models/quantifier-game/${CH}/order.json`, (s) => s.replace('"body": "m > n"', '"body": "m > q"'));
    edit(root, `generated/labs/mutation-arena/${CH}/Cap.json`, (s) => { const d = JSON.parse(s); d.mutants.find((m) => m.id === 'H2').killedBy = ['nothing']; return JSON.stringify(d); });
  });
  try {
    assert.equal(r.status, 1, r.stdout);
    for (const want of [/hard-coded colour fill="#ff0000"/, /a <desc> is required/, /has result "maybe"/, /formula excluded: unexpected "∧"/, /statement exists-forall: q is not bound by a quantifier/, /mutant H2: killedBy names statements of this model/]) assert.match(r.stdout, want);
  } finally { rmSync(r.dir, { recursive: true, force: true }); }
});

test('build: the course repository builds; old URLs go to built chapters, or to the course map until they ship', () => {
  const out = mkdtempSync(join(tmpdir(), 'prove-it-repo-'));
  try {
    const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--out', out], { encoding: 'utf8' });
    assert.equal(r.status, 0, r.stdout + r.stderr);
    const red = readFileSync(join(out, '_redirects'), 'utf8');
    const old = JSON.parse(readFileSync(join(REPO, 'site', 'redirects.old.json'), 'utf8'));
    const want = Object.entries(old).filter(([a, b]) => b !== null && a !== b && !a.startsWith('_'));
    const esc = (x) => x.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    let shipped = 0, waiting = 0;
    for (const [from, to] of want) {
      const m = new RegExp(`^${esc(from)} (/learn/prove-it/\\S*) 301$`, 'm').exec(red);
      assert.ok(m, from);
      const page = to.split('#')[0];
      const built = existsSync(join(out, page, 'index.html'));
      // §10.1: a released chapter gets its own page; an unreleased one, its course-map anchor.
      if (built) { shipped++; assert.equal(m[1].split('#')[0], page, from); } else { waiting++; assert.match(m[1], /^\/learn\/prove-it\/(#ch-\d\d)?$/, from); }
    }
    // some old URL waits for its page only while redirects.old.json names a target the build has not written (open-CP4-requests §3)
    const unbuilt = want.filter(([, to]) => !existsSync(join(out, to.split('#')[0], 'index.html'))).length;
    assert.ok(shipped > 0, `${shipped} redirects to built pages`);
    assert.equal(waiting, unbuilt, `${waiting} redirects to the map, for ${unbuilt} targets with no page`);
    // no row loops: the drills page once redirected to itself (Mastery review)
    for (const l of red.split('\n').filter(Boolean)) { const [a, b] = l.split(' '); assert.notEqual(a, b.split('#')[0], l); }
    assert.ok(existsSync(join(out, 'learn/prove-it/drills/index.html')));
    assert.doesNotMatch(red, /^\/learn\/prove-it\/drills\/ /m);
    // old chapter 5 (proofs as programs, goals as stack traces) now lands on the proof-state chapter (Phase 5)
    assert.match(red, /^\/learn\/prove-it\/chapters\/05 \/learn\/prove-it\/04-the-proof-state\/ 301$/m);
    const index = readFileSync(join(out, 'learn/prove-it/index.html'), 'utf8');
    for (const d of readdirSync(join(REPO, 'chapters'))) assert.match(index, new RegExp(`id="ch-${d.slice(0, 2)}"`), d);
    assert.match(index, /Lean checks the proof\. You own the statement\./);
    // {{tactic}} and {{name}} links land on reference entries keyed by the registries' ids (DECISIONS/open-05-04).
    const ref = readFileSync(join(out, 'learn/prove-it/reference/index.html'), 'utf8');
    for (const a of ['tactic-then-all', 'tactic-obtain', 'tactic-cdot', 'name-Iff.mp', 'name-Or.inl', 'name-Nat.dvd_trans', 'name-Classical.em']) assert.match(ref, new RegExp(`id="${a.replace('.', '\\.')}"`), a);
    assert.match(ref, /id="tactic-then-all"><p class="reg-h"><code>&lt;;&gt;<\/code>/);
  } finally { rmSync(out, { recursive: true, force: true }); }
});

test('build: {{tactic}} and {{name}} resolve against engine registries, aliases included, and link to reference anchors', () => {
  const reg = (entries) => JSON.stringify({ v: 1, package: 'core', entries });
  const r = buildFixture((root) => {
    writeFileSync(join(root, 'generated', 'tactics.core.json'), reg([
      { id: 'rcases', kind: 'Lean.Parser.Tactic.rcases', meaning: 'splits a hypothesis', introducedBy: [{ path: '*', lesson: '98-01' }] },
      { id: 'left', kind: 'Lean.Parser.Tactic.left', introducedBy: [{ path: '*', lesson: '98-01' }] },
      { id: 'right', kind: 'Lean.Parser.Tactic.right', introducedBy: [{ path: '*', lesson: '98-01' }] },
      { id: 'then-all', kind: 'Lean.Parser.Tactic.«tactic_<;>_»', introducedBy: [{ path: '*', lesson: '98-01' }] },
    ]));
    writeFileSync(join(root, 'generated', 'constructs.core.json'), reg([
      { id: 'or', constant: null, reading: 'or', introducedBy: [{ path: '*', lesson: '98-01' }] },
      { id: 'Or.inl', constant: 'Or.inl', meaning: 'proves p ∨ q from p', introducedBy: [{ path: '*', lesson: '98-01' }] },
      { id: 'Or.inr', constant: 'Or.inr', introducedBy: [{ path: '*', lesson: '98-01' }] },
    ]));
    edit(root, L1, (s) => s.replace('## REASON\n', '## REASON\n\nThe combinator {{tactic <;>}} and {{name Or.inr}} both resolve.\n'));
  });
  try {
    assert.equal(r.status, 0, r.stdout);
    const html = readFileSync(join(r.dir, 'dist', PAGE), 'utf8');
    assert.match(html, /<a class="tactic-ref" href="\/learn\/prove-it\/reference\/#tactic-then-all"[^>]*><code>&lt;;&gt;<\/code><\/a>/);
    assert.match(html, /<a class="name-ref" href="\/learn\/prove-it\/reference\/#name-Or\.inr"/);
    assert.match(html, /<a class="name-ref" href="[^"]*#name-Or\.inl" title="proves p ∨ q from p">/);
  } finally { rmSync(r.dir, { recursive: true, force: true }); }
});
