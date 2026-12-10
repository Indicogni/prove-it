#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The AI taxonomy has one source, ai/TAXONOMY.md (AUTHORING §4.11;
// DECISIONS/open-capstone-policy-engine-requests.md §6). This script checks it against
// site/site.json `ai_tags` and regenerates every `<!-- taxonomy: tag … -->` … `<!-- /taxonomy -->`
// table in the capstones' Markdown files and the chapters' gate READMEs, so no capstone or gate
// defines a tag in its own words.
//
//   node scripts/ci/taxonomy.mjs            rewrite the tables
//   node scripts/ci/taxonomy.mjs --check    exit 1 if a table is stale or the taxonomy disagrees

import { readFileSync, writeFileSync, existsSync, readdirSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT, Findings, args } from './lib.mjs';
import { parseTaxonomy, taxonomyProblems, fillTables } from '../../site/lib/taxonomy.mjs';

const a = args();
const check = a.flag('check');
const f = new Findings('taxonomy');
const src = join(ROOT, 'ai', 'TAXONOMY.md');
if (!existsSync(src)) { f.error('ai/TAXONOMY.md', 0, 'missing'); process.exit(f.finish()); }
const entries = parseTaxonomy(readFileSync(src, 'utf8'));
const site = JSON.parse(readFileSync(join(ROOT, 'site', 'site.json'), 'utf8'));
for (const p of taxonomyProblems(entries, site.ai_tags || [])) f.error('ai/TAXONOMY.md', 0, p);

const walk = (d) => readdirSync(d).flatMap((n) => {
  const p = join(d, n);
  if (n.startsWith('.') || n === 'node_modules') return [];
  return statSync(p).isDirectory() ? walk(p) : n.endsWith('.md') ? [p] : [];
});
let files = 0;
// the capstones, and the gate and twin READMEs of every chapter (Gate 45 audits agent packages with
// the same tags; open-45-gate-requests §3)
const gateReadmes = (pre) => existsSync(join(ROOT, pre, 'chapters')) ? readdirSync(join(ROOT, pre, 'chapters')).flatMap((ch) =>
  ['gate', join('gate', 'twin')].map((g) => join(ROOT, pre, 'chapters', ch, g, 'README.md')).filter((p) => existsSync(p))) : [];
for (const base of ['capstones', join('math', 'capstones'), 'gates']) {
  if (base !== 'gates' && !existsSync(join(ROOT, base))) continue;
  for (const p of (base === 'gates' ? [...gateReadmes(''), ...gateReadmes('math')] : walk(join(ROOT, base)))) {
    const text = readFileSync(p, 'utf8');
    if (!text.includes('<!-- taxonomy:')) continue;
    files++;
    const rel = relative(ROOT, p);
    const { text: next, problems } = fillTables(text, entries);
    for (const pr of problems) f.error(rel, 0, pr);
    if (next === text) continue;
    if (check) f.error(rel, 0, 'a tag table differs from ai/TAXONOMY.md; run node scripts/ci/taxonomy.mjs');
    else { writeFileSync(p, next); console.log(`wrote ${rel}`); }
  }
}
console.log(`taxonomy: ${entries.length} tags, ${files} files with generated tables`);
process.exit(f.finish());
