// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the Phase 5 docs fixes (AUDIT-LOG/site.md, "Phase 5 docs owner"): exercise READMEs are
// read as plain Markdown, so a site placeholder is an error there; README.md and START.md never say
// the course is being built once it is released.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import * as lint from '../lib/lint.mjs';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..');

test('exercise README: a site placeholder is an error; code spans and fences are left alone', () => {
  const r = new lint.Report();
  lint.lintExerciseReadmePlain('ex/README.md', 'Uses the table of {{lesson 43-02}}.\nAnd {{name Nat.dvd_add}} too.\n', 5, r);
  assert.equal(r.errors.length, 2);
  assert.equal(r.errors[0].line, 5);
  assert.match(r.errors[0].msg, /\{\{lesson 43-02\}\}/);
  assert.equal(r.errors[1].line, 6);
  const ok = new lint.Report();
  lint.lintExerciseReadmePlain('ex/README.md', 'Plain lesson 43-02 and `{{x}}` in code.\n\n```lean\nexample := {{a}}\n```\n\nDone when: `./prove check 43-02-ex1` prints "goal met".\n', 1, ok);
  assert.deepEqual(ok.errors, []);
});

test('every exercise README in the course is free of site placeholders', () => {
  const bad = [];
  for (const base of ['chapters', 'math/chapters']) {
    if (!existsSync(join(ROOT, base))) continue;
    for (const ch of readdirSync(join(ROOT, base))) {
      const ex = join(ROOT, base, ch, 'exercises');
      if (!existsSync(ex)) continue;
      for (const d of readdirSync(ex)) {
        const f = join(ex, d, 'README.md');
        if (!existsSync(f)) continue;
        const r = new lint.Report();
        lint.lintExerciseReadmePlain(`${base}/${ch}/exercises/${d}/README.md`, readFileSync(f, 'utf8'), 1, r);
        bad.push(...r.errors.map((e) => `${e.file}:${e.line}`));
      }
    }
  }
  assert.deepEqual(bad, []);
});

test('released docs: build-phase words fail unless site.json says release_state "build"', () => {
  const text = '# Prove It\n\n> **The course is being rebuilt (version 2).**\n<!-- build-phase -->\nSome steps are being built.\n';
  const r = new lint.Report();
  lint.lintReleasedDoc('README.md', text, 'preview', r);
  assert.deepEqual(r.errors.map((e) => e.line), [3, 4, 5]);
  const during = new lint.Report();
  lint.lintReleasedDoc('README.md', text, 'build', during);
  assert.deepEqual(during.errors, []);
});

test('README.md and START.md carry no build-phase note while the course is released', () => {
  const cfg = JSON.parse(readFileSync(join(ROOT, 'site', 'site.json'), 'utf8'));
  for (const doc of ['README.md', 'START.md']) {
    const r = new lint.Report();
    lint.lintReleasedDoc(doc, readFileSync(join(ROOT, doc), 'utf8'), cfg.release_state, r);
    assert.deepEqual(r.errors.map((e) => `${e.file}:${e.line} ${e.msg}`), []);
  }
});

test('START.md: every way in begins at step 0, getting the course and opening a terminal at its root', () => {
  const start = readFileSync(join(ROOT, 'START.md'), 'utf8');
  for (const opt of ['Option 2', 'Option 3']) {
    const sec = start.split(/^## /m).find((s) => s.startsWith(opt));
    assert.ok(sec, `${opt} section`);
    assert.match(sec, /Get the course|Step 0/i, `${opt} has a step 0`);
  }
  assert.match(start, /git clone https:\/\/github\.com\/Indicogni\/prove-it\.git/);
  assert.match(start, /Download ZIP/);
  assert.match(start, /xcode-select --install/);
  assert.match(start, /-ExecutionPolicy Bypass -File scripts\\get-tools\.ps1/);
  assert.match(start, /\.\\prove\.cmd doctor/);
  assert.doesNotMatch(start, /prove\.ps1/, 'prove.cmd is the one Windows entry');
  assert.match(start, /running scripts is disabled/);
  assert.match(start, /'lake' is not recognized/);
  assert.match(start, /core\.longpaths true/);
  assert.match(start, /\[README\.md\]\(https:\/\/github\.com\/Indicogni\/prove-it\/blob\/main\/README\.md\)/);
  assert.match(start, /## Updating the course/);
  assert.match(start, /## Where your work is saved/);
});
