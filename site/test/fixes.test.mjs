// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tests for the site fixes of the spine review (AUDIT-LOG/site.md, open-site-fixer §1-25): the
// Quantifier Game's closing advice, number-commit bands no guess can reach, the SAFE-circle figure
// rule, the misconception placement lint and the reference anchors of `?` tactics.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { closingAdvice } from '../lib/quant.mjs';
import { bandReachable, render } from '../lib/md.mjs';
import { validateFigure, courseMapSvg } from '../lib/figgen.mjs';
import * as lint from '../lib/lint.mjs';

test('Quantifier Game: the closing advice follows the prediction, not only the game (§10)', () => {
  // A right prediction ("true", statement true) that lost to a weak move is not blamed on the prediction.
  assert.match(closingAdvice('exists', true, false), /^Your prediction was right; this move was not/);
  assert.match(closingAdvice('forall', false, false), /^Your prediction was right/);
  // A wrong prediction keeps the old advice; a right one that won suggests the other side.
  assert.match(closingAdvice('exists', false, false), /backed the side that loses with best play/);
  assert.match(closingAdvice('forall', true, true), /backed the side that loses/);
  assert.match(closingAdvice('exists', true, true), /^Try the other side/);
});

test('number commits: a band no whole number can reach is not shown; the rest wait behind "Other answers" (§16)', () => {
  assert.equal(bandReachable('close', 2), false);
  assert.equal(bandReachable('close', 9), false);
  assert.equal(bandReachable('close', 10), true);
  assert.equal(bandReachable('other', 0), false);
  assert.equal(bandReachable('other', 2), true);
  const html = render('```commit\nid: a\nkind: number\nprompt: p\nanswer: 2\nband: exact | Right.\nband: close | Near.\nband: low | l | misc=M1\nband: high | h | misc=M1\nband: other | o\n```\n', {});
  assert.doesNotMatch(html, /data-for="close"/);
  assert.match(html, /<dl class="feedback"><div data-for="exact">/);
  assert.match(html, /<details class="fold other-bands">[\s\S]*data-for="low"[\s\S]*data-for="other"/);
  assert.match(html, /<dl class="feedback band-hit"><\/dl>/);
  const r = new lint.Report();
  const commit = { id: 'a', kind: 'number', prompt: 'p', choices: [], feedback: {}, answer: '2', rawAnswer: '{{fact k verdict}}', exact: false, values: [], line: 3,
    bands: { exact: { text: 'x' }, close: { text: 'c', line: 5 }, low: { text: 'l', misc: 'M1' }, high: { text: 'h', misc: 'M1' }, other: { text: 'o' } } };
  lint.lintLesson({ file: 'f', id: '98-01', fm: { explain: 'program', introduces: [], constructs: [], milestone: 0 }, pre: { text: '', line: 1 }, beats: [], cfg: { labs: [] },
    perBeat: { COMMIT: { commits: [commit], directives: [{ name: 'reveal', args: { pos: ['a'], kv: {} }, body: '', line: 9 }] } }, misc: new Set(['M1']), miscData: new Map([['M1', { placements: [{ lesson: '98-01' }] }]]), leanFiles: () => [], exists: () => true, readRepo: () => '' }, r);
  assert.match(r.warnings.map((w) => w.msg).join('\n'), /band "close" cannot fire/);
});

test('misconceptions: a commit that tests a registry misconception needs a placement in that lesson (§7)', () => {
  const commit = { id: 'a', kind: 'choice', prompt: 'p', choices: [{ key: 'a', label: 'A', correct: true }, { key: 'b', label: 'B', misc: 'M32', line: 4 }], feedback: { b: 'no' }, bands: {}, values: [], answer: null, line: 3 };
  const o = (placements) => ({ file: 'f', id: '02-02', fm: { explain: 'program', introduces: [], constructs: [], milestone: 0 }, pre: { text: '', line: 1 }, beats: [], cfg: { labs: [] },
    perBeat: { COMMIT: { commits: [commit], directives: [{ name: 'reveal', args: { pos: ['a'], kv: {} }, body: '', line: 9 }] } }, misc: new Set(['M32']), miscData: new Map([['M32', { placements }]]), leanFiles: () => [], exists: () => true, readRepo: () => '' });
  let r = new lint.Report();
  lint.lintLesson(o([{ lesson: '02-00' }, { lesson: '07-01' }]), r);
  assert.match(r.errors.map((e) => e.msg).join('\n'), /misc=M32 is tested here, but site\/misconceptions\/M32\.json has no placement for 02-02/);
  r = new lint.Report();
  lint.lintLesson(o([{ lesson: '02-00' }, { lesson: '02-02', note: 'preview' }]), r);
  assert.doesNotMatch(r.errors.map((e) => e.msg).join('\n'), /no placement/);
});

test('figures: the SAFE circle needs the word SAFE; a neutral dot or a check mark does not (§4)', () => {
  const svg = (body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10" role="img"><title>t</title><desc>d</desc>${body}</svg>`;
  assert.match(validateFigure(svg('<circle class="fig-safe-shape" cx="5" cy="5" r="2"/><text x="1" y="9">kept</text>')).join('\n'), /without the word SAFE/);
  assert.deepEqual(validateFigure(svg('<circle class="fig-safe-shape" cx="5" cy="5" r="2"/><text x="1" y="9">SAFE</text>')), []);
  assert.deepEqual(validateFigure(svg('<circle class="fig-dot" cx="5" cy="5" r="2"/><text class="fig-closed" x="1" y="9">✓ closed</text>')), []);
});

test('course map: long titles wrap instead of being cut; rows link to the list on the home page (§23)', () => {
  const model = { paths: [], groups: [{ label: 'Part I', chapters: [{ n: '09', title: 'Recursion, termination and specifications that say what you mean', built: true, lessons: [{ id: '09-01', essentials: false, paths: [] }] }] }] };
  const { svg } = courseMapSvg(model, { links: true });
  // Phase 5 (axe nested-interactive): a map of links is a labelled group, each link named.
  assert.match(svg, /<a href="#ch-09" aria-label="Chapter 09: Recursion, termination and specifications that say what you mean">/);
  assert.match(svg, /^<svg[^>]* role="group"/);
  assert.match(svg, /<tspan x="30" dy="\d+">/);
  assert.doesNotMatch(svg, /…/);
  assert.deepEqual(validateFigure(svg), []);
});

test('commits: one letter holding most of a chapter\'s correct answers is flagged (open-21-integration §6)', () => {
  const warns = [];
  const report = { warn: (f, l, m) => warns.push(m), error: (f, l, m) => warns.push(m) };
  const at = (i) => ({ kind: 'choice', choices: [0, 1, 2].map((k) => ({ correct: k === i })) });
  lint.lintAnswerPositions('x/README.md', [at(1), at(1), at(1), at(0), at(2)], report);
  assert.equal(warns.length, 1);
  assert.match(warns[0], /3 of the chapter's 5 choice commits have the correct answer at B/);
  warns.length = 0;
  lint.lintAnswerPositions('x/README.md', [at(1), at(1), at(0), at(2)], report);
  assert.equal(warns.length, 0);
});

test('taxonomy: one source; capstone tag tables are generated from it and their markers render as nothing', async () => {
  const { parseTaxonomy, fillTables, taxonomyProblems } = await import('../lib/taxonomy.mjs');
  const src = '## Proof content\n\n### sorry-hidden\nMeaning: a `sorry` a proof depends on\nExample: 03-ai1.\n\n## No flaw\n\n### correct\nMeaning: no flaw: accept\nExample: 05-ai1.\n';
  const es = parseTaxonomy(src);
  assert.deepEqual(es.map((e) => [e.tag, e.group]), [['sorry-hidden', 'Proof content'], ['correct', 'No flaw']]);
  assert.deepEqual(taxonomyProblems(es, ['sorry-hidden', 'correct']), []);
  assert.equal(taxonomyProblems(es, ['correct', 'sorry-hidden']).length, 1);
  const md = '1. Step\n\n   <!-- taxonomy: correct sorry-hidden -->\n   | Tag | Meaning |\n   |---|---|\n   | `correct` | old words |\n   <!-- /taxonomy -->\n';
  const { text, problems } = fillTables(md, es);
  assert.deepEqual(problems, []);
  assert.match(text, /\n   \| `correct` \| no flaw: accept \|\n   \| `sorry-hidden` \| a `sorry` a proof depends on \|\n   <!-- \/taxonomy -->/);
  const html = render(text, {}, { file: 'x.md', line: 1 });
  assert.doesNotMatch(String(html.html ?? html), /taxonomy/);
});
