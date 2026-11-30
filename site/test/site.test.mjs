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
      'learn/prove-it/assets/labs/runtime.js', 'learn/prove-it/assets/labs/state-parse.js', 'learn/prove-it/assets/labs/prop.js', 'learn/prove-it/assets/labs/lean-highlight.js',
      `learn/prove-it/assets/data/proof-theater/${CH}/examples/OrSwap.json`, `learn/prove-it/assets/data/tactic-predictor/${CH}/examples/OrSwap.json`,
      `learn/prove-it/assets/data/truth-table/${CH}/connectives.json`, 'learn/prove-it/assets/data/course.json', 'learn/prove-it/assets/data/cards.json']) assert.ok(existsSync(join(d, f)), f);
    const html = readFileSync(join(d, PAGE), 'utf8');
    const blocks = [
      'class="commit"', 'data-kind="number"', 'data-answer="2"', 'class="reveal"', 'class="fold"', 'callout math', 'callout lean', 'callout paper', 'callout misc', 'callout np"', 'callout np system',
      'class="rte"', 'class="built-but"', 'class="familiar" data-lens="code"', 'class="familiar" data-lens="math"', 'class="pair"', 'fold side from-code', 'fold side from-math',
      'fold side deeper', 'fold side preview', 'data-lab="proof-theater"', 'data-lab="tactic-predictor"', 'data-lab="truth-table"', 'class="state"', 'class="steps"',
      'class="fig goal-tree"', 'id="fig-i900"', 'class="misread"', 'class="exercises"', 'class="lens-pair"', 'class="out"', 'class="tactic-ref"', 'class="name-ref"',
      'class="goal-inline"', 'class="live"', 'https://live.lean-lang.org/#project=mathlib-stable&amp;codez=', 'class="lesson"', 'class="strip"', 'Tactics so far',
      'class="badge safe"', 'class="badge choice"', 'data-lang="lean"', 'data-lang="sh"', 'data-lang="toml"', 'data-lang="text"', '<table>', '<blockquote>',
    ];
    for (const b of blocks) assert.ok(html.includes(b), b);
    // Facts, versions and generated goals, never hand-typed.
    assert.match(html, /Lean shows <span class="fact"[^>]*>2<\/span> goals/);
    assert.match(html, /Lean <span class="fact">4\.36\.0<\/span>, Mathlib <span class="fact">v4\.36\.0<\/span>, facts from <span class="fact">\d{4}-\d{2}-\d{2}<\/span>/);
    assert.match(html, /<span class="iv-l iv-case"><span title="[^"]*">case inl<\/span><\/span>/);
    assert.match(html, /✗ error<\/span>: Type mismatch/);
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
    assert.match(red, /^\/learn\/prove-it\/x\/98-01-ex2m \/learn\/prove-it\/98-fixture-every-block\/01-every-block\/#98-01-ex2m 301$/m);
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
      /introduces \[rcases, left\] differs from the schedule in chapter\.json/, /caption must start with "What you're looking at:"/,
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
  });
  try {
    assert.equal(r.status, 1, r.stdout);
    for (const want of [/hard-coded colour fill="#ff0000"/, /a <desc> is required/, /has result "maybe"/, /formula excluded: unexpected "∧"/]) assert.match(r.stdout, want);
  } finally { rmSync(r.dir, { recursive: true, force: true }); }
});

test('build: the course repository builds, old URLs redirect to the course map until chapters ship', () => {
  const out = mkdtempSync(join(tmpdir(), 'prove-it-repo-'));
  try {
    const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--out', out], { encoding: 'utf8' });
    assert.equal(r.status, 0, r.stdout + r.stderr);
    const red = readFileSync(join(out, '_redirects'), 'utf8');
    const old = JSON.parse(readFileSync(join(REPO, 'site', 'redirects.old.json'), 'utf8'));
    const want = Object.entries(old).filter(([a, b]) => b !== null && a !== b && !a.startsWith('_'));
    for (const [from] of want) assert.match(red, new RegExp(`^${from.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')} /learn/prove-it/\\S* 301$`, 'm'), from);
    assert.match(red, /^\/learn\/prove-it\/chapters\/05 \/learn\/prove-it\/#ch-05 301$/m);
    const index = readFileSync(join(out, 'learn/prove-it/index.html'), 'utf8');
    for (const d of readdirSync(join(REPO, 'chapters'))) assert.match(index, new RegExp(`id="ch-${d.slice(0, 2)}"`), d);
    assert.match(index, /Lean checks the proof\. You own the statement\./);
  } finally { rmSync(out, { recursive: true, force: true }); }
});
