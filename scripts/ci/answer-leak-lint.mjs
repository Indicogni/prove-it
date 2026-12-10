#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Answers must not ship in comments (DECISIONS/open-CP1-integrator-requests.md §8). A shipped
// `check.toml` under `checkpoints/` sits next to the task, so its comments are learner-visible.
// With --gates the lint also reads the `check.toml` files of chapter gates and their twins, which
// follow the same rule by convention (report only: their findings are warnings). A comment line
// fails when it
//   - names a theorem of the item's `either` pairs together with "true", "false", "statement"
//     or "negation" (which slot of a pair is true is the answer), or
//   - quotes tactic text: a code span that starts with a registered tactic, or `by <tactic>`.
// Every learner-visible `check.toml` (chapters, checkpoints, capstones, drills and labs, in both
// packages; never `solutions/` or the planted selftest courses) also fails, always as an error,
// on a comment that states a reference answer (Phase 5: "Reference answer 29" sat in the learner's
// own folder): the word `Reference`, or `reference`/`references` opening a parenthesis or an item
// label (`(reference 10, 5, 3)`, `04-03-ex1: reference \`intro h\``) and followed by an answer.
// Maintainer notes belong in the protected mirror under `solutions/` (the hidden fragment) or in
// the chapter's AUDIT-LOG.
//
//   node scripts/ci/answer-leak-lint.mjs [--gates]

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, listFiles, readText, Findings, args } from './lib.mjs';

const f = new Findings('answer-leak-lint');
const gates = args().flag('gates');
const tacticNames = new Set();
for (const file of ['generated/tactics.core.json', 'generated/tactics.math.json']) {
  const p = join(ROOT, file);
  if (!existsSync(p)) continue;
  for (const e of JSON.parse(readFileSync(p, 'utf8')).entries || []) if (e.name) tacticNames.add(String(e.name).split(/\s/)[0]);
}
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const tacticAlt = [...tacticNames].filter((t) => /^[\w?!'.]+$/.test(t)).map(esc).join('|');
const BY_TACTIC = tacticAlt ? new RegExp(`\\bby\\s+(${tacticAlt})(?![\\w?!'])`) : null;
const SPAN_TACTIC = tacticAlt ? new RegExp(`\`(${tacticAlt})(?![\\w?!'.])[^\`]*\``) : null;
const VERDICT_WORD = /\b(true|false|statement|negation)\b/i;
const REFERENCE = /\bReference\b|(?:(?<=\()|(?<=\b\d\d-\d\d-ex\d+m?: ))references?\b(?: answers?)?\s*[`\d:(]/;

/** The theorem names in the `either = [[a, b], …]` key, read without a TOML library. */
function eitherNames(text) {
  const m = /^\s*either\s*=\s*(\[[\s\S]*?\]\s*\])\s*$/m.exec(text);
  if (!m) return [];
  return [...m[1].matchAll(/"([^"]+)"/g)].map((x) => x[1]);
}

const isCheckpoint = (p) => /^(math\/)?checkpoints\//.test(p);
const shipped = (p) => /(^|\/)check\.toml$/.test(p) && (isCheckpoint(p) || (gates && /^(math\/)?chapters\/[^/]+\/gate\//.test(p)));
const learnerVisible = (p) => /(^|\/)check\.toml$/.test(p) && /^(math\/)?(chapters|checkpoints|capstones|drills|labs)\//.test(p);
/** The comment text of each line of a TOML file (null where the line has none). */
const comments = (text) => text.split('\n').map((line) => {
  const c = line.indexOf('#');
  if (c < 0 || /^\s*#\s*SPDX-License-Identifier/.test(line)) return null;
  // a `#` inside a quoted value is not a comment
  if ((line.slice(0, c).match(/"/g) || []).length % 2 === 1) return null;
  return line.slice(c + 1);
});
let n = 0, seen = 0;
for (const p of listFiles().filter(learnerVisible)) {
  const text = readText(p);
  if (text === null) continue;
  seen++;
  comments(text).forEach((comment, k) => {
    if (comment !== null && REFERENCE.test(comment)) f.error(p, k + 1, 'a comment states a reference answer in a learner-visible check.toml; move it to the solutions mirror or the chapter\'s AUDIT-LOG');
  });
}
for (const p of listFiles().filter(shipped)) {
  const text = readText(p);
  if (text === null) continue;
  n++;
  const names = eitherNames(text);
  const report = (ln, msg) => (isCheckpoint(p) ? f.error(p, ln, msg) : f.warn(p, ln, msg));
  const nameRx = names.length ? new RegExp(`(^|[^\\w'.])(${names.map(esc).join('|')})(?![\\w'])`) : null;
  text.split('\n').forEach((line, k) => {
    const c = line.indexOf('#');
    if (c < 0 || /^\s*#\s*SPDX-License-Identifier/.test(line)) return;
    // a `#` inside a quoted value is not a comment
    if ((line.slice(0, c).match(/"/g) || []).length % 2 === 1) return;
    const comment = line.slice(c + 1);
    const hit = nameRx && nameRx.exec(comment);
    if (hit && VERDICT_WORD.test(comment)) report(k + 1, `a comment names the either-pair theorem \`${hit[2]}\` beside "true", "false", "statement" or "negation"; move it to the hidden fragment under solutions/`);
    if ((BY_TACTIC && BY_TACTIC.test(comment)) || (SPAN_TACTIC && SPAN_TACTIC.test(comment))) report(k + 1, 'a comment quotes tactic text; move it to the hidden fragment under solutions/');
  });
}
console.log(`answer-leak-lint: ${n} shipped check.toml files; ${seen} learner-visible check.toml files read for reference answers`);
process.exit(f.finish());
