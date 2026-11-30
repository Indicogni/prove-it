#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Regenerates the fixture course's generated/ data with the course engine on the pinned
// toolchain, so the site tests exercise genuine goal text and messages, never hand-typed ones.
//
//   node site/test-fixtures/regen.mjs        (from the repository root; needs `lake` on PATH)
//
// 1. `./prove --root <fixture> dev facts` writes generated/facts/98.json, generated/states/ (the
//    §9.2 documents Proof Theater, :::state, :::steps and :::tree read) and generated/out/.
// 2. Tactic Predictor outcomes: each candidate tactic is elaborated at an anchor with
//    `./prove --root <fixture> goals <file> --json`, the same states writer learners use.
//    `./prove dev labs` replaces this step when it lands.
// 3. Spot the Plausible Proof: the lines of demos/SwapClaim.lean and the verdicts Lean and
//    `./prove axioms` give on it; the flagged line and the tag are the fixture's own answer.

import { readFileSync, writeFileSync, mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { execFileSync, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const COURSE = join(HERE, 'course');
const CH = '98-fixture-every-block';
// PROVE=<path to a prove shim> runs another engine build (for example one built from a clean checkout).
const PROVE = process.env.PROVE || join(REPO, 'prove');

const write = (p, s) => { mkdirSync(dirname(p), { recursive: true }); writeFileSync(p, s); };
const json = (x) => JSON.stringify(x, null, 1) + '\n';
const prove = (...args) => spawnSync(PROVE, ['--root', COURSE, '--no-color', ...args], { encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' } });

// 1. Facts, states and outputs
const facts = prove('dev', 'facts');
process.stdout.write(facts.stdout);
if (facts.status !== 0) { process.stderr.write(facts.stderr); process.exit(1); }

// 2. Tactic Predictor: every candidate elaborated at anchor s2 (after `intro h`).
const states = (rel) => JSON.parse(readFileSync(join(COURSE, 'generated', 'states', `${rel}.json`), 'utf8'));
function goalsOf(file) {
  const r = prove('goals', file, '--json');
  if (r.status !== 0) throw new Error(`./prove goals ${file} failed:\n${r.stdout}${r.stderr}`);
  return JSON.parse(readFileSync(join(COURSE, '.prove-out', 'proof-states.json'), 'utf8'));
}
const rel = `${CH}/examples/OrSwap`;
const doc = states(rel);
const src = readFileSync(join(COURSE, 'chapters', `${rel}.lean`), 'utf8');
const s1 = doc.steps.find((s) => s.anchor === 's1');
const s2 = doc.steps.find((s) => s.anchor === 's2');
const cands = ['rcases h with hp | hq', 'left', 'right', 'constructor', 'exact h', 'assumption'];
const tmp = mkdtempSync(join(tmpdir(), 'pi-tp-'));
const head = src.split('\n').slice(0, s1.range[0]).join('\n');
const anon = (g) => ({ ...g, mvar: null });
const candidates = cands.map((c) => {
  const f = join(tmp, 'Cand.lean');
  writeFileSync(f, `${head}\n  ${c}\n  all_goals sorry\n\nend OrSwap\n`);
  const line = s1.range[0] + 1;
  const st = goalsOf(f).steps.find((x) => x.range[0] === line);
  const msgs = st.messages.filter((m) => m.range[0] === line).map((m) => ({ severity: m.severity, text: m.text }));
  const err = st.failed || msgs.some((m) => m.severity === 'error');
  const after = err ? [] : st.after.map(anon);
  const same = !err && after.length === st.before.length && after.every((g, k) => g.text === st.before[k].text);
  return { tactic: c, result: err ? 'error' : !after.length ? 'closed' : same ? 'no-change' : 'progress', after, messages: msgs };
});
rmSync(tmp, { recursive: true, force: true });
write(join(COURSE, 'generated', 'labs', 'tactic-predictor', CH, 'examples', 'OrSwap.json'), json({
  v: 1, toolchain: doc.toolchain, file: rel, decl: doc.decl,
  anchors: [{ anchor: 's2', prompt: 'you have h : p ∨ q and must prove q ∨ p', before: s2.before, candidates }],
}));
const version = execFileSync('lean', ['--version'], { encoding: 'utf8' }).trim();
console.log(`wrote ${candidates.length} predictor outcomes with ./prove goals --json; ${version}`);

// 3. Spot the Plausible Proof
const spot = `${CH}/demos/SwapClaim`;
const spotFile = join(COURSE, 'chapters', `${spot}.lean`);
const spotLines = readFileSync(spotFile, 'utf8').split('\n');
const from = spotLines.findIndex((l) => /^theorem /.test(l));
const to = spotLines.findIndex((l, k) => k > from && !l.trim());
const lines = spotLines.slice(from, to).map((text, k) => ({ n: from + k + 1, text }));
const sorryLine = lines.find((l) => /\bsorry\b/.test(l.text)).n;
const leanSays = readFileSync(join(COURSE, 'generated', 'out', `${spot}.txt`), 'utf8').split('\n').filter((l) => /: (warning|error):/.test(l)).map((l) => l.replace(/^.*?chapters\//, 'chapters/')).join('\n');
const ax = prove('axioms', spotFile);
write(join(COURSE, 'generated', 'labs', 'plausible-proof', `${spot}.json`), json({
  v: 1, toolchain: doc.toolchain, item: null, file: `chapters/${spot}.lean`,
  claim: 'The assistant says: "Here is a complete proof that ∨ is symmetric."',
  lines,
  suspect: [{ lines: [sorryLine], why: 'The second case is never proved: `sorry` stands in for it. Lean accepts the file with a warning, so the build looks green.' }],
  tags: ['correct', 'sorry-hidden', 'statement-weakened', 'hallucinated-lemma'],
  tag: 'sorry-hidden',
  verdicts: [
    { tool: 'Lean (the build)', says: leanSays, flag: /sorry/.test(leanSays) },
    { tool: './prove axioms', says: ax.stdout.trim().replace(/^.*?(theorem )/m, '$1'), flag: /sorryAx/.test(ax.stdout) },
  ],
}));
console.log(`wrote the Spot the Plausible Proof data for ${spot} from Lean's output and ./prove axioms`);
