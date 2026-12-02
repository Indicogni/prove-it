// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Proof-state documents: one parser for the site build (Node), the tests and the Proof
// Theater worker in the browser (copied to assets/labs/state-parse.js). It never throws and
// never evaluates anything; the browser renders its results with textContent only (§10.4).
//
// Accepted inputs:
//   - generated/states/<key>.json (AUTHORING §9.2): { v: 1, toolchain, mathlib, file, decl, steps }
//   - `./prove goals <file> --json` output (.prove-out/proof-states.json): the same shape, an
//     array of them, or a worker document { v, messages: [...], steps: [{ decl, …, messages: [indices] }] }
//
// parseStates(input) -> { ok, decls: [{ decl, file, toolchain, steps }], errors: [string] }
// stepDelta(step)    -> { newHyps, targetChanged, closed, opened, words }

export const MAX_BYTES = 5 * 1024 * 1024;
const MAX_STEPS = 4000;
const MAX_GOALS = 64;
const MAX_TEXT = 20000;

const isObj = (x) => x !== null && typeof x === 'object' && !Array.isArray(x);
const str = (x, max = MAX_TEXT) => (typeof x === 'string' ? x.slice(0, max) : null);
const nat = (x) => (Number.isInteger(x) && x >= 0 ? x : null);

function goalText(g) {
  const lines = [];
  if (g.case) lines.push(`case ${g.case}`);
  for (const h of g.hyps) lines.push(`${h.names.join(' ')} : ${h.type}${h.value !== null ? ` := ${h.value}` : ''}`);
  lines.push(`⊢ ${g.target}`);
  return lines.join('\n');
}

function normGoal(g, k, errors, where) {
  if (!isObj(g)) { errors.push(`${where}: goal ${k + 1} is not an object`); return null; }
  const hyps = Array.isArray(g.hyps) ? g.hyps.slice(0, 500).filter(isObj).map((h) => ({
    names: Array.isArray(h.names) ? h.names.map((n) => str(n, 200)).filter((n) => n !== null) : [],
    type: str(h.type) ?? '',
    value: str(h.value),
  })) : [];
  const out = { mvar: str(g.mvar, 64) ?? `${where}#${k}`, case: str(g.case, 200), hyps, target: str(g.target) ?? '', text: str(g.text), synth: false };
  if (out.text === null) { out.text = goalText(out); out.synth = true; }
  return out;
}

function normMessage(m, pool) {
  if (Number.isInteger(m) && pool && isObj(pool[m])) m = pool[m];
  if (typeof m === 'string') return { severity: 'error', text: m.slice(0, MAX_TEXT) };
  if (!isObj(m)) return null;
  const sev = ['error', 'warning', 'information'].includes(m.severity) ? m.severity : 'information';
  return { severity: sev, text: str(m.text) ?? '' };
}

function normStep(s, k, errors, pool) {
  const where = `step ${k + 1}`;
  if (!isObj(s)) { errors.push(`${where} is not an object`); return null; }
  const goals = (xs, name) => {
    if (!Array.isArray(xs)) { errors.push(`${where}: "${name}" is not a list of goals`); return []; }
    if (xs.length > MAX_GOALS) errors.push(`${where}: more than ${MAX_GOALS} goals in "${name}"; the rest are left out`);
    return xs.slice(0, MAX_GOALS).map((g, j) => normGoal(g, j, errors, `${where} ${name}`)).filter(Boolean);
  };
  const range = Array.isArray(s.range) && s.range.length === 4 && s.range.every((x) => nat(x) !== null) ? s.range.slice() : null;
  const label = s.label === 'safe' || s.label === 'choice' ? s.label : null;
  const step = {
    n: nat(s.n) ?? k + 1,
    decl: str(s.decl, 400),
    anchor: str(s.anchor, 64),
    label,
    tactic: str(s.tactic, 2000) ?? '',
    kind: str(s.kind, 200),
    range,
    before: goals(s.before, 'before'),
    after: goals(s.after ?? [], 'after'),
    failed: s.failed === true,
    closed: Array.isArray(s.closed) ? s.closed.map((x) => str(x, 64)).filter(Boolean) : null,
    new: Array.isArray(s.new) ? s.new.map((x) => str(x, 64)).filter(Boolean) : null,
    messages: Array.isArray(s.messages) ? s.messages.slice(0, 50).map((m) => normMessage(m, pool)).filter(Boolean) : [],
  };
  if (step.closed === null || step.new === null) {
    const b = new Set(step.before.map((g) => g.mvar)), a = new Set(step.after.map((g) => g.mvar));
    if (step.closed === null) step.closed = step.failed ? [] : [...b].filter((m) => !a.has(m));
    if (step.new === null) step.new = [...a].filter((m) => !b.has(m));
  }
  return step;
}

function normDoc(d, errors, pool) {
  if (!Array.isArray(d.steps)) { errors.push('the document has no "steps" list'); return []; }
  if (d.steps.length > MAX_STEPS) errors.push(`more than ${MAX_STEPS} steps; the rest are left out`);
  const steps = d.steps.slice(0, MAX_STEPS).map((s, k) => normStep(s, k, errors, pool)).filter(Boolean);
  const byDecl = new Map();
  for (const s of steps) {
    const name = s.decl ?? str(d.decl, 400) ?? '(unnamed)';
    if (!byDecl.has(name)) byDecl.set(name, []);
    byDecl.get(name).push(s);
  }
  return [...byDecl].map(([decl, ss]) => ({ decl, file: str(d.file, 1000), toolchain: str(d.toolchain, 100), steps: ss }));
}

/** Parse a proof-state document (a string or a parsed value). Never throws. */
export function parseStates(input, opts = {}) {
  const errors = [];
  const max = opts.maxBytes ?? MAX_BYTES;
  try {
    let j = input;
    if (typeof input === 'string') {
      if (input.length > max) return { ok: false, decls: [], errors: [`the file is larger than ${Math.round(max / 1048576)} MB`] };
      try { j = JSON.parse(input); } catch { return { ok: false, decls: [], errors: ['the file is not valid JSON'] }; }
    }
    const docs = Array.isArray(j) ? j : [j];
    const decls = [];
    for (const d of docs.slice(0, 200)) {
      if (!isObj(d)) { errors.push('expected an object with a "steps" list'); continue; }
      if (d.v !== undefined && d.v !== 1) errors.push(`document version ${String(d.v).slice(0, 10)} is not 1; reading it anyway`);
      decls.push(...normDoc(d, errors, Array.isArray(d.messages) ? d.messages : null));
    }
    const ok = decls.some((x) => x.steps.length > 0);
    if (!ok && !errors.length) errors.push('no proof steps found');
    return { ok, decls, errors };
  } catch (e) {
    return { ok: false, decls: [], errors: [`could not read the document (${String(e && e.message || e).slice(0, 100)})`] };
  }
}

const hypNames = (g) => new Set(g ? g.hyps.flatMap((h) => h.names) : []);

/** What changed in one step, in words (Proof Theater and the static fallback share it). */
export function stepDelta(step) {
  const b = step.before[0] || null;
  const a = step.after.find((g) => b && g.case === b.case) || step.after[0] || null;
  const before = hypNames(b);
  const newHyps = a ? [...hypNames(a)].filter((n) => !before.has(n)) : [];
  const targetChanged = !!(a && b && a.target !== b.target && step.new.length <= 1);
  const goalsClosed = step.failed ? 0 : Math.max(0, step.before.length - step.after.length + (step.new.length > 1 ? step.new.length - 1 : 0));
  const opened = Math.max(0, step.new.length - 1);
  const words = [];
  if (step.failed) words.push('failed');
  if (newHyps.length) words.push(`new: ${newHyps.join(', ')}`);
  if (targetChanged) words.push('target changed');
  if (opened) words.push(`${opened + 1} goals from one`);
  if (goalsClosed && !step.after.length) words.push('goal closed, no goals left');
  else if (goalsClosed) words.push(goalsClosed === 1 ? 'goal closed' : `${goalsClosed} goals closed`);
  return { newHyps, targetChanged, closed: goalsClosed, opened, words };
}

const inside = (a, b) => a.range && b.range && a !== b &&
  (a.range[0] > b.range[0] || (a.range[0] === b.range[0] && a.range[1] >= b.range[1])) &&
  (a.range[2] < b.range[2] || (a.range[2] === b.range[2] && a.range[3] <= b.range[3]));

/**
 * The whole declaration around a focused state (DECISIONS/open-00-proof-theater-failed-decl,
 * open-11-theater-after-error). Generated states hold the focused goals only: inside a `·` block
 * the Infoview shows that case, not the theorem. For each position k (0 = before the first step,
 * k = after step k) this counts the theorem's goals still open and the cases whose step failed.
 * A step whose goal descends from a failed one never ran (`notRun`). A step nested in another
 * (a rewrite's single rule) does not count twice.
 * Returns [{ open, failed, notRun }] of length steps.length + 1.
 */
export function theoremTally(steps) {
  const open = new Set((steps[0]?.before || []).map((g) => g.mvar));
  const dead = new Set();
  const failedSteps = [];
  const out = [{ open: open.size, failed: 0, notRun: false }];
  steps.forEach((s, k) => {
    const on = s.before.map((g) => g.mvar);
    const nested = steps.some((p) => p !== s && inside(s, p));
    const notRun = on.length > 0 && on.every((m) => dead.has(m));
    if (s.failed && !notRun && !failedSteps.some((p) => inside(s, p) || inside(p, s))) failedSteps.push(s);
    if (!nested && !notRun && on.length && on.every((m) => open.has(m))) {
      if (s.failed) for (const m of on.slice(0, 1)) { open.delete(m); dead.add(m); }
      else { for (const m of s.closed) open.delete(m); for (const m of s.new) open.add(m); }
    } else if (notRun) for (const g of s.after) dead.add(g.mvar);
    out.push({ open: open.size, failed: failedSteps.filter((f) => steps.indexOf(f) <= k).length, notRun });
  });
  return out;
}

/** Find a step by its anchor in a parsed document. */
export function stepAt(decls, anchor) {
  for (const d of decls) for (const s of d.steps) if (s.anchor === anchor) return s;
  return null;
}
