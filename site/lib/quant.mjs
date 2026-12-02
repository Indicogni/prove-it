// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Quantifier Game, ∀∃ mode (AUTHORING §7.13, Tier B): a hand-written parser and evaluator for
// prenex statements over small finite domains, shared by the build, the CI cross-check and the
// browser (copied to assets/labs/quant.js). No eval.
//
// A statement is a list of quantifiers { q: "forall" | "exists", var, k } over Fin k (values
// 0 … k-1, k ≤ 6, at most three quantifiers) and a body: natural-number arithmetic
// (+, - truncated at 0, *, /, % as Lean computes them on Nat), comparisons (= ≠ < ≤ > ≥) and
// logic (¬ ∧ ∨ → ↔), with ASCII spellings (!=, <=, >=, ~, /\, \/, ->, <->).
// `toLean` writes the statement Lean decides in CI: `∀ n : Fin 5, ∃ m : Fin 5, (n.val < m.val)`.

const MAX_K = 6;
const MAX_Q = 3;

const OPS = [
  ['<->', '↔'], ['->', '→'], ['/\\', '∧'], ['\\/', '∨'], ['!=', '≠'], ['<=', '≤'], ['>=', '≥'],
  ['↔', '↔'], ['→', '→'], ['∧', '∧'], ['∨', '∨'], ['≠', '≠'], ['≤', '≤'], ['≥', '≥'], ['¬', '¬'], ['~', '¬'],
  ['=', '='], ['<', '<'], ['>', '>'], ['+', '+'], ['-', '-'], ['*', '*'], ['/', '/'], ['%', '%'], ['(', '('], [')', ')'],
];

function tokenize(src) {
  const toks = [];
  let i = 0;
  const s = String(src);
  while (i < s.length) {
    const ch = s[i];
    if (/\s/.test(ch)) { i++; continue; }
    if (/[0-9]/.test(ch)) { let j = i; while (j < s.length && /[0-9]/.test(s[j])) j++; toks.push({ t: 'num', v: Number(s.slice(i, j)) }); i = j; continue; }
    if (/[a-z_]/.test(ch)) { let j = i; while (j < s.length && /[a-z0-9_]/.test(s[j])) j++; toks.push({ t: 'id', v: s.slice(i, j) }); i = j; continue; }
    const op = OPS.find(([a]) => s.startsWith(a, i));
    if (!op) throw new Error(`unexpected "${ch}"`);
    toks.push({ t: 'op', v: op[1] });
    i += op[0].length;
  }
  return toks;
}

const CMP = ['=', '≠', '<', '≤', '>', '≥'];

/** Parse a body. Returns { ok, ast } or { ok: false, error }. */
export function parseBody(src) {
  let toks;
  try { toks = tokenize(src); } catch (e) { return { ok: false, error: e.message }; }
  let p = 0;
  const peek = () => toks[p];
  const isOp = (v) => peek() && peek().t === 'op' && peek().v === v;
  const fail = (m) => { throw new Error(m); };
  // prop levels: iff < imp < or < and < not < cmp
  function iff() { const a = imp(); if (isOp('↔')) { p++; return { k: 'bin', op: '↔', a, b: imp() }; } return a; }
  function imp() { const a = or(); if (isOp('→')) { p++; return { k: 'bin', op: '→', a, b: imp() }; } return a; }
  function or() { const a = and(); if (isOp('∨')) { p++; return { k: 'bin', op: '∨', a, b: or() }; } return a; }
  function and() { const a = not(); if (isOp('∧')) { p++; return { k: 'bin', op: '∧', a, b: and() }; } return a; }
  function not() { if (isOp('¬')) { p++; return { k: 'not', a: not() }; } return cmp(); }
  function cmp() {
    // a parenthesised proposition, or a comparison of two terms
    if (isOp('(')) {
      const save = p;
      p++;
      try { const inner = iff(); if (isOp(')')) { p++; if (!peek() || !(peek().t === 'op' && CMP.includes(peek().v))) { if (inner.k !== 'num' && inner.k !== 'var' && inner.k !== 'arith') return inner; } } } catch { /* a term in parentheses */ }
      p = save;
    }
    const a = term();
    if (!(peek() && peek().t === 'op' && CMP.includes(peek().v))) fail('expected a comparison (= ≠ < ≤ > ≥)');
    const op = peek().v; p++;
    return { k: 'cmp', op, a, b: term() };
  }
  function term() { let a = factor(); while (isOp('+') || isOp('-')) { const op = peek().v; p++; a = { k: 'arith', op, a, b: factor() }; } return a; }
  function factor() { let a = atom(); while (isOp('*') || isOp('/') || isOp('%')) { const op = peek().v; p++; a = { k: 'arith', op, a, b: atom() }; } return a; }
  function atom() {
    const t = peek();
    if (!t) fail('the formula ends too early');
    if (t.t === 'num') { p++; return { k: 'num', v: t.v }; }
    if (t.t === 'id') { p++; return { k: 'var', v: t.v }; }
    if (isOp('(')) { p++; const e = term(); if (!isOp(')')) fail('a ( is not closed'); p++; return e; }
    return fail(`unexpected "${t.v}"`);
  }
  try {
    const ast = iff();
    if (p < toks.length) fail(`unexpected "${toks[p].v}"`);
    return { ok: true, ast };
  } catch (e) { return { ok: false, error: e.message }; }
}

function evalTerm(e, env) {
  if (e.k === 'num') return e.v;
  if (e.k === 'var') return env[e.v];
  const a = evalTerm(e.a, env), b = evalTerm(e.b, env);
  switch (e.op) {
    case '+': return a + b;
    case '-': return Math.max(0, a - b);
    case '*': return a * b;
    case '/': return b === 0 ? 0 : Math.floor(a / b);
    case '%': return b === 0 ? a : a % b;
    default: throw new Error(e.op);
  }
}

/** The body's truth under `env` (variable → value). */
export function evalBody(e, env) {
  switch (e.k) {
    case 'not': return !evalBody(e.a, env);
    case 'cmp': {
      const a = evalTerm(e.a, env), b = evalTerm(e.b, env);
      return { '=': a === b, '≠': a !== b, '<': a < b, '≤': a <= b, '>': a > b, '≥': a >= b }[e.op];
    }
    case 'bin': {
      const a = evalBody(e.a, env), b = evalBody(e.b, env);
      return { '∧': a && b, '∨': a || b, '→': !a || b, '↔': a === b }[e.op];
    }
    default: throw new Error(`not a proposition: ${e.k}`);
  }
}

function vars(e, out = new Set()) {
  if (e.k === 'var') out.add(e.v);
  for (const c of [e.a, e.b]) if (c) vars(c, out);
  return out;
}

/** The value of quantifiers i… under env: the game's outcome with best play on both sides. */
export function value(st, ast, i = 0, env = {}) {
  if (i === st.quantifiers.length) return evalBody(ast, env);
  const q = st.quantifiers[i];
  const vals = [...Array(q.k).keys()];
  const sub = (v) => value(st, ast, i + 1, { ...env, [q.var]: v });
  return q.q === 'forall' ? vals.every(sub) : vals.some(sub);
}

/** The computer's move at quantifier i: ∀ picks a value that makes the rest false if it can, ∃
 * one that makes it true if it can (else the smallest). */
export function bestMove(st, ast, i, env) {
  const q = st.quantifiers[i];
  const vals = [...Array(q.k).keys()];
  const want = q.q === 'exists';
  const good = vals.find((v) => value(st, ast, i + 1, { ...env, [q.var]: v }) === want);
  return good === undefined ? 0 : good;
}

function show(e, lean, top = true) {
  const v = (x) => (lean ? `${x}.val` : x);
  switch (e.k) {
    case 'num': return String(e.v);
    case 'var': return v(e.v);
    case 'arith': { const s = `${show(e.a, lean, false)} ${e.op} ${show(e.b, lean, false)}`; return top ? s : `(${s})`; }
    case 'cmp': return `${show(e.a, lean, true)} ${e.op} ${show(e.b, lean, true)}`;
    case 'not': return `¬(${show(e.a, lean)})`;
    case 'bin': { const s = `${show(e.a, lean, false)} ${e.op} ${show(e.b, lean, false)}`; return top ? s : `(${s})`; }
    default: return '?';
  }
}

/** The body as people read it, and as Lean reads it (variables as `x.val`). */
export const showBody = (ast) => show(ast, false);
export const leanBody = (ast) => show(ast, true);

export function showStatement(st, ast) {
  const qs = st.quantifiers.map((q) => `${q.q === 'forall' ? '∀' : '∃'} ${q.var} : Fin ${q.k},`).join(' ');
  return `${qs} ${showBody(ast)}`;
}

/** The Lean statement and the `example` that CI elaborates (closed by `decide`). */
export function toLean(st, ast) {
  const qs = st.quantifiers.map((q) => `${q.q === 'forall' ? '∀' : '∃'} ${q.var} : Fin ${q.k},`).join(' ');
  const stmt = `${qs} (${leanBody(ast)})`;
  return { stmt, example: value(st, ast) ? `example : ${stmt} := by decide` : `example : ¬ (${stmt}) := by decide` };
}

/**
 * The Quantifier Game's closing advice after one game. `side` is the side the learner's prediction
 * backed ('exists' for "true", 'forall' for "false"), `truth` the statement's value, `won` whether
 * that side won this game. A right prediction can still lose to a weak move; the advice then says
 * so, instead of blaming the prediction.
 */
export function closingAdvice(side, truth, won) {
  const predictedRight = (side === 'exists') === truth;
  if (predictedRight && won) return 'Try the other side: predict the opposite and see how the course plays.';
  if (predictedRight) return 'Your prediction was right; this move was not. Play again and look for a better answer.';
  return 'Your prediction backed the side that loses with best play. Predict again and play the other side.';
}

/** Check a model; returns { problems, statements: [{ st, ast, truth }] }. */
export function checkQuantModel(d) {
  const problems = [];
  const statements = [];
  if (!d || d.v !== 1 || !Array.isArray(d.statements) || !d.statements.length) { problems.push('quantifier-game model needs { v: 1, statements: [...] }'); return { problems, statements }; }
  const ids = new Set();
  for (const st of d.statements) {
    const where = `statement ${st.id}`;
    if (!st.id || !/^[a-z0-9][a-z0-9-]*$/.test(st.id)) problems.push(`${where}: id must be lowercase letters, digits and hyphens`);
    if (ids.has(st.id)) problems.push(`${where} is repeated`);
    ids.add(st.id);
    if (!Array.isArray(st.quantifiers) || !st.quantifiers.length || st.quantifiers.length > MAX_Q) { problems.push(`${where}: one to ${MAX_Q} quantifiers`); continue; }
    const names = new Set();
    for (const q of st.quantifiers) {
      if (!['forall', 'exists'].includes(q.q)) problems.push(`${where}: a quantifier is "forall" or "exists"`);
      if (!/^[a-z]$|^[a-z][a-z0-9]$/.test(q.var || '')) problems.push(`${where}: a variable is one or two lowercase characters`);
      if (names.has(q.var)) problems.push(`${where}: variable ${q.var} is bound twice`);
      names.add(q.var);
      if (!Number.isInteger(q.k) || q.k < 1 || q.k > MAX_K) problems.push(`${where}: k is an integer from 1 to ${MAX_K} (the domain is 0 … k-1)`);
    }
    if (!st.quantifiers.some((q) => q.q === 'forall') || !st.quantifiers.some((q) => q.q === 'exists')) problems.push(`${where}: ∀∃ mode needs at least one ∀ and one ∃`);
    // `note` shows before play; `feedback` only after the learner's verdict (open-06-integrator-requests item 8).
    if (st.feedback !== undefined && (typeof st.feedback !== 'string' || !st.feedback.trim())) problems.push(`${where}: feedback is a sentence shown after the verdict`);
    const parsed = parseBody(st.body);
    if (!parsed.ok) { problems.push(`${where}: ${parsed.error}`); continue; }
    for (const v of vars(parsed.ast)) if (!names.has(v)) problems.push(`${where}: ${v} is not bound by a quantifier`);
    if (problems.length) continue;
    statements.push({ st, ast: parsed.ast, truth: value(st, parsed.ast) });
  }
  return { problems, statements };
}
