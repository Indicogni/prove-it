// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lab data contracts the site checks before it ships a model (AUTHORING §7.13).
//
// Tactic Predictor, Tier A: generated/labs/tactic-predictor/<key>.json, written by the engine
// (`./prove dev labs`):
//   { v: 1, toolchain, file, decl, mode?: tactic|rewrite|territory,
//     anchors: [{ anchor, prompt?, before: [goal],
//                 candidates: [{ tactic, result: progress|closed|error|no-change|closed-with-sorry, after: [goal],
//                                messages: [{ severity, text }] }] }] }
//   goal = { mvar, case, hyps, target, text } as in generated/states (§9.2).
//
// Truth Table, Tier B: labs/models/truth-table/<key>.json, written by hand and cross-checked
// by Lean in CI (site/tools/truth-table-lean.mjs prints one `decide` example per formula):
//   { v: 1, skin: logic|sets, formulas: [{ id, text, label?, note? }] }   (label: ≤ 24 characters, shown in the selector)
//
// Evaluation Stepper, Tier B: labs/models/evaluation-stepper/<key>.json, written by hand, one format
// for the site and `./prove dev labs` (which elaborates the same checks: DECISIONS/open-01-stepper-
// model-format.md); every
// consecutive pair of frames is proved equal by `rfl` in CI (site/tools/evaluation-stepper-lean.mjs),
// and a stuck trace shows Lean's real failure from generated/out/:
//   { v: 1, source: "<repo path of the .lean file that defines the functions>", defs: [name], open?: "<namespace>",
//     traces: [{ id, title, binders?, type?, frames: [{ expr, why? }],
//                stuck?: { claim, why, out: "<generated/out key>" } }] }
//
// Goal Tree, Tier A: generated/states/<key>.json (§9.2), the same data as Proof Theater.
//
// Spot the Plausible Proof, Tier A: generated/labs/plausible-proof/<key>.json, written by the engine
// (`./prove dev labs`; the site fixture's copy by site/test-fixtures/regen.mjs from real ./prove runs):
//   { v: 1, item, file, claim, lines: [{ n, text }], suspect: [{ lines: [n], why }],
//     tags: [tag], tag, verdicts: [{ tool, says, flag }] }

// Mutation Arena, Tier A: generated/labs/mutation-arena/<key>.json, written by the engine
// (`./prove dev labs` from labs/models/mutation-arena/<key>.json):
//   { v: 1, source, impl, implText, inputs, statements: [{ name, label, text }],
//     mutants: [{ id: S<k>|H<k>, kind: systematic|hand, line?, before?, after?, what?, text, killedBy: [name] }] }

// Name Forge, Tier A: generated/names/<lesson>.json, written by the engine (`./prove dev names` from
// labs/models/name-forge/<lesson>.json; tools/ARCHITECTURE.md, "Name Forge"):
//   { v: 1, toolchain, mathlib, lesson, imports, names: [{ name, kind, type, deprecated? }],
//     prefixes: [{ prefix, names: [same records] }] }
// Every prefix list holds every name of the pinned library that starts with it.
//
// Blueprint Viewer, Tier A: generated/deps/<key>.json, written by the engine (`./prove dev labs` from
// labs/models/blueprint-viewer/<key>.json; tools/ARCHITECTURE.md, "Blueprint Viewer"):
//   { v: 1, toolchain, key, title, stages: [{ v: 1, file, nodes: [{ name, kind, line, statement,
//     status: proved|defined|sorry|blocked, axioms, uses }], edges: [{ from, to }], sorry, blocked, errors }] }

import { parse as parseProp, table as propTable } from './prop.mjs';

export function checkPredictor(d) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.anchors) || !d.anchors.length) { p.push('tactic-predictor data needs { v: 1, anchors: [...] }'); return p; }
  if (d.mode !== undefined && !['tactic', 'rewrite', 'territory'].includes(d.mode)) p.push(`mode "${d.mode}" is tactic, rewrite or territory`);
  if (d.mode === 'territory') for (const a of d.anchors) if (!(a.candidates || []).some((c) => c.result === 'closed')) p.push(`anchor ${a.anchor}: territory mode needs a candidate that closes the goal`);
  for (const a of d.anchors) {
    if (!a.anchor) p.push('an anchor entry needs "anchor"');
    if (!Array.isArray(a.before) || !a.before.every((g) => typeof g.text === 'string')) p.push(`anchor ${a.anchor}: "before" must be goals with their Lean text`);
    if (!Array.isArray(a.candidates) || a.candidates.length < 2) p.push(`anchor ${a.anchor}: at least two candidates`);
    for (const c of a.candidates || []) {
      // `dead-end` comes from the model, laid over a recorded `progress` by the build (open-40-site-requests §1)
      if (!['progress', 'closed', 'error', 'no-change', 'closed-with-sorry', 'dead-end'].includes(c.result)) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" has result "${c.result}" (progress, closed, error, no-change, closed-with-sorry or dead-end)`);
      if (c.result === 'dead-end' && !(typeof c.why === 'string' && c.why.trim())) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" is a dead end without the sentence that says why`);
      if (!Array.isArray(c.after) || !c.after.every((g) => typeof g.text === 'string')) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" needs "after" goals with their Lean text`);
      if (c.result === 'error' && !(c.messages || []).some((m) => m.severity === 'error')) p.push(`anchor ${a.anchor}: candidate "${c.tactic}" is an error without Lean's message`);
    }
  }
  return p;
}

export const TT_LABEL_MAX = 24;

export function checkTruthModel(d) {
  const problems = [];
  const tables = [];
  if (!d || d.v !== 1 || !Array.isArray(d.formulas) || !d.formulas.length) { problems.push('truth-table model needs { v: 1, formulas: [...] }'); return { problems, tables }; }
  if (d.skin && !['logic', 'sets'].includes(d.skin)) problems.push('skin is logic or sets');
  for (const f of d.formulas) {
    // An optional short label for the selector, where a long formula would be cut at phone width (open-23-site-truth-table-labels).
    if (f.label !== undefined && (typeof f.label !== 'string' || !f.label.trim() || f.label.length > TT_LABEL_MAX)) problems.push(`formula ${f.id}: label is a short name of at most ${TT_LABEL_MAX} characters`);
    const parsed = parseProp(f.text);
    if (!parsed.ok) { problems.push(`formula ${f.id}: ${parsed.error}`); continue; }
    tables.push({ f, parsed, t: propTable(parsed) });
  }
  return { problems, tables };
}


const STEP_ID = /^[a-z0-9][a-z0-9-]*$/;

/** Evaluation Stepper model: shape only; the frames' truth is Lean's job (the CI tool). */
export function checkStepperModel(d, opts = {}) {
  const p = [];
  if (!d || d.v !== 1 || typeof d.source !== 'string' || !Array.isArray(d.traces) || !d.traces.length) { p.push('evaluation-stepper model needs { v: 1, source, traces: [...] }'); return p; }
  if (!Array.isArray(d.defs) || !d.defs.length) p.push('evaluation-stepper model needs defs: the functions its frames unfold');
  if (d.open !== undefined && !/^[A-Z][\w.]*$/.test(String(d.open))) p.push('open is one namespace name, for example "Double"');
  const ids = new Set();
  for (const t of d.traces) {
    if (!t.id || !STEP_ID.test(t.id)) p.push(`trace "${t.id}": id must be lowercase letters, digits and hyphens`);
    if (ids.has(t.id)) p.push(`trace "${t.id}" is repeated`);
    ids.add(t.id);
    if (!t.title) p.push(`trace "${t.id}" needs a title`);
    if (!Array.isArray(t.frames) || !t.frames.length || !t.frames.every((f) => f && typeof f.expr === 'string' && f.expr.trim())) p.push(`trace "${t.id}": frames must be [{ expr, why? }] with a Lean expression each`);
    else if (t.frames.length < 2 && !t.stuck) p.push(`trace "${t.id}": a trace that is not stuck needs at least two frames`);
    for (const f of t.frames || []) if (/\bsorry\b|native_decide|\n/.test(f.expr || '')) p.push(`trace "${t.id}": a frame is one line of plain Lean, without sorry`);
    if (t.stuck && (!t.stuck.claim || !t.stuck.why || !t.stuck.out)) p.push(`trace "${t.id}": stuck needs claim, why and out (the generated/out key with Lean's rfl failure)`);
  }
  // §7.13: no well-founded recursion; its definitions do not unfold by rfl.
  if (opts.source !== undefined) {
    for (const name of d.defs || []) {
      const body = defBlock(opts.source, name);
      if (body === null) p.push(`defs: no definition of ${name} in ${d.source}`);
      else if (/\b(termination_by|decreasing_by)\b/.test(body)) p.push(`defs: ${name} is defined by well-founded recursion (termination_by/decreasing_by); the Stepper takes only structural recursion (§7.13)`);
      else if (/^\s*partial\s+def\b|@\[implemented_by/m.test(body)) p.push(`defs: ${name} is partial or implemented_by; its frames would not be the definition Lean reduces`);
    }
  }
  return p;
}

/** The text of one top-level definition, from its keyword line to the next top-level command. */
export function defBlock(src, name) {
  const lines = String(src).replace(/\r\n?/g, '\n').split('\n');
  const esc = name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const start = lines.findIndex((l) => new RegExp(`^(@\\[[^\\]]*\\]\\s*)?((private|protected|noncomputable|partial|unsafe)\\s+)*(def|abbrev|instance)\\s+${esc}\\b`).test(l));
  if (start < 0) return null;
  let end = start + 1;
  while (end < lines.length && !/^(\/--|@\[|(private |protected |noncomputable |partial )*(def|abbrev|theorem|lemma|example|instance|structure|inductive|end|namespace|section|#)\b)/.test(lines[end])) end++;
  return lines.slice(start, end).join('\n');
}

/** Spot the Plausible Proof data (Tier A). */
export function checkPlausible(d, tags = []) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.lines) || !d.lines.length) { p.push('plausible-proof data needs { v: 1, lines: [...] }'); return p; }
  if (!d.claim) p.push('plausible-proof data needs the claim the fixture makes');
  if (!d.lines.every((l) => Number.isInteger(l.n) && typeof l.text === 'string')) p.push('lines must be [{ n, text }]');
  const ns = new Set(d.lines.map((l) => l.n));
  if (!Array.isArray(d.suspect)) p.push('suspect must be a list (empty for a correct item)');
  for (const s of d.suspect || []) {
    if (!Array.isArray(s.lines) || !s.lines.length || !s.lines.every((n) => ns.has(n))) p.push('each suspect entry names shown line numbers');
    if (!s.why) p.push('each suspect entry says why');
  }
  if (!Array.isArray(d.tags) || d.tags.length < 2 || !d.tags.includes(d.tag)) p.push('tags must offer at least two tags, one of them the answer tag');
  for (const t of d.tags || []) if (tags.length && !tags.includes(t)) p.push(`tag "${t}" is not in the AI taxonomy (site.json ai_tags)`);
  if (d.tag === 'correct' && (d.suspect || []).length) p.push('a correct item has no suspect lines');
  if (!Array.isArray(d.verdicts) || !d.verdicts.length || !d.verdicts.every((v) => v.tool && typeof v.says === 'string' && typeof v.flag === 'boolean')) p.push('verdicts must be [{ tool, says, flag }], each from a real tool run');
  return p;
}

/** Mutation Arena data: shape only; every kill was decided by Lean in `./prove dev labs`. */
export function checkArena(d) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.statements) || !Array.isArray(d.mutants)) { p.push('mutation-arena data needs { v: 1, statements: [...], mutants: [...] }'); return p; }
  if (typeof d.implText !== 'string' || !d.impl) p.push('mutation-arena data needs impl and implText');
  if (d.statements.length < 2) p.push('mutation-arena data needs at least two statements');
  const names = new Set(d.statements.map((s) => s.name));
  for (const s of d.statements) if (!s.name || typeof s.text !== 'string') p.push('each statement needs name and text');
  if (!d.mutants.length) p.push('mutation-arena data needs at least one mutant');
  for (const m of d.mutants) {
    if (!/^[SH]\d+$/.test(m.id || '') || !['systematic', 'hand'].includes(m.kind)) p.push(`mutant ${m.id}: id S<k> or H<k>, kind systematic or hand`);
    if (m.kind === 'systematic' && (typeof m.before !== 'string' || typeof m.after !== 'string')) p.push(`mutant ${m.id}: a systematic mutant shows the line before and after`);
    if (m.kind === 'hand' && !m.what) p.push(`mutant ${m.id}: a hand mutant says what it changes`);
    if (!Array.isArray(m.killedBy) || !m.killedBy.every((n) => names.has(n))) p.push(`mutant ${m.id}: killedBy names statements of this model`);
  }
  return p;
}

const NAME_KINDS = ['theorem', 'def', 'inductive', 'other'];
const nameRecord = (r) => r && typeof r.name === 'string' && r.name && typeof r.type === 'string' && NAME_KINDS.includes(r.kind) &&
  (r.deprecated === undefined || (typeof r.deprecated === 'string' && r.deprecated.length > 0));

/** Name Forge data: shape only; every name and type was read from the pinned library by the engine. */
export function checkNamesData(d) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.names) || !Array.isArray(d.prefixes)) { p.push('name-forge data needs { v: 1, names: [...], prefixes: [...] }'); return p; }
  if (!d.toolchain || !d.lesson) p.push('name-forge data needs toolchain and lesson (it comes from ./prove dev names)');
  if (!d.names.length) p.push('name-forge data needs at least one exact name to guess');
  for (const r of d.names) if (!nameRecord(r)) p.push(`name record ${JSON.stringify(r && r.name)}: needs name, type and kind (${NAME_KINDS.join(', ')})`);
  for (const f of d.prefixes) {
    if (!f || typeof f.prefix !== 'string' || !f.prefix || !Array.isArray(f.names)) { p.push('each prefix entry is { prefix, names: [...] }'); continue; }
    for (const r of f.names) {
      if (!nameRecord(r)) p.push(`prefix ${f.prefix}: name record ${JSON.stringify(r && r.name)} needs name, type and kind`);
      else if (!r.name.startsWith(f.prefix) && !r.name.startsWith(`${f.prefix}.`)) p.push(`prefix ${f.prefix}: ${r.name} does not start with it`);
    }
  }
  return p;
}

const DEP_STATUS = ['proved', 'defined', 'sorry', 'blocked'];

/** Blueprint Viewer data: every stage elaborated, its counts matching its nodes, every edge between nodes of the stage. */
export function checkDepsData(d) {
  const p = [];
  if (!d || d.v !== 1 || !Array.isArray(d.stages) || !d.stages.length) { p.push('blueprint data needs { v: 1, stages: [...] }'); return p; }
  if (!d.title) p.push('blueprint data needs a title');
  d.stages.forEach((st, k) => {
    const at = `stage ${k + 1}`;
    if (!st || !Array.isArray(st.nodes) || !st.nodes.length) { p.push(`${at}: needs nodes`); return; }
    if (typeof st.file !== 'string' || !st.file) p.push(`${at}: needs the file it was read from`);
    if (st.errors) p.push(`${at}: ${st.file} has ${st.errors} error(s); a blueprint stage elaborates`);
    const names = new Set();
    for (const n of st.nodes) {
      if (!n || typeof n.name !== 'string' || !n.name) { p.push(`${at}: a node needs a name`); continue; }
      if (names.has(n.name)) p.push(`${at}: node ${n.name} appears twice`);
      names.add(n.name);
      if (!DEP_STATUS.includes(n.status)) p.push(`${at}: node ${n.name} has status "${n.status}" (${DEP_STATUS.join(', ')})`);
      if (typeof n.statement !== 'string') p.push(`${at}: node ${n.name} needs its statement`);
      if (!Array.isArray(n.uses)) p.push(`${at}: node ${n.name} needs a uses list`);
    }
    for (const e of st.edges || []) if (!names.has(e.from) || !names.has(e.to)) p.push(`${at}: edge ${e.from} → ${e.to} names a node the stage does not have`);
    const count = (s) => st.nodes.filter((n) => n.status === s).length;
    if (st.sorry !== count('sorry')) p.push(`${at}: sorry is ${st.sorry}, but ${count('sorry')} nodes have status sorry`);
    if (st.blocked !== count('blocked')) p.push(`${at}: blocked is ${st.blocked}, but ${count('blocked')} nodes have status blocked`);
  });
  return p;
}
