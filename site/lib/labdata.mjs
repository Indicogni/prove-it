// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lab data contracts the site checks before it ships a model (AUTHORING §7.13).
//
// Tactic Predictor, Tier A: generated/labs/tactic-predictor/<key>.json, written by the engine
// (`./prove dev labs`):
//   { v: 1, toolchain, file, decl,
//     anchors: [{ anchor, prompt?, before: [goal],
//                 candidates: [{ tactic, result: progress|closed|error|no-change, after: [goal],
//                                messages: [{ severity, text }] }] }] }
//   goal = { mvar, case, hyps, target, text } as in generated/states (§9.2).
//
// Truth Table, Tier B: labs/models/truth-table/<key>.json, written by hand and cross-checked
// by Lean in CI (site/tools/truth-table-lean.mjs prints one `decide` example per formula):
//   { v: 1, skin: logic|sets, formulas: [{ id, text, note? }] }

import { parse as parseProp, table as propTable } from './prop.mjs';

export function checkPredictor(d) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.anchors) || !d.anchors.length) { p.push('tactic-predictor data needs { v: 1, anchors: [...] }'); return p; }
  for (const a of d.anchors) {
    if (!a.anchor) p.push('an anchor entry needs "anchor"');
    if (!Array.isArray(a.before) || !a.before.every((g) => typeof g.text === 'string')) p.push(`anchor ${a.anchor}: "before" must be goals with their Lean text`);
    if (!Array.isArray(a.candidates) || a.candidates.length < 2) p.push(`anchor ${a.anchor}: at least two candidates`);
    for (const c of a.candidates || []) {
      if (!['progress', 'closed', 'error', 'no-change'].includes(c.result)) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" has result "${c.result}" (progress, closed, error or no-change)`);
      if (!Array.isArray(c.after) || !c.after.every((g) => typeof g.text === 'string')) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" needs "after" goals with their Lean text`);
      if (c.result === 'error' && !(c.messages || []).some((m) => m.severity === 'error')) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" is an error without Lean's message`);
    }
  }
  return p;
}

export function checkTruthModel(d) {
  const problems = [];
  const tables = [];
  if (!d || d.v !== 1 || !Array.isArray(d.formulas) || !d.formulas.length) { problems.push('truth-table model needs { v: 1, formulas: [...] }'); return { problems, tables }; }
  if (d.skin && !['logic', 'sets'].includes(d.skin)) problems.push('skin is logic or sets');
  for (const f of d.formulas) {
    const parsed = parseProp(f.text);
    if (!parsed.ok) { problems.push(`formula ${f.id}: ${parsed.error}`); continue; }
    tables.push({ f, parsed, t: propTable(parsed) });
  }
  return { problems, tables };
}

