// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Propositional formulas for the Truth Table lab (AUTHORING §7.13, Tier B). One file for the
// build, the tests, the CI cross-check and the browser (copied to assets/labs/prop.js).
// A hand-written parser: no eval, at most four atoms, never throws out of parse().
//
// Grammar, loosest first, following Lean's notations (↔ infix 20, so it does not chain; → 25,
// ∨ 30 and ∧ 35 are right-associative; ¬ binds tightest):
//   iff  := imp ('↔' imp)?            imp := or ('→' imp)?
//   or   := and ('∨' or)?             and := not ('∧' and)?
//   not  := '¬' not | atom | 'True' | 'False' | '(' iff ')'
// ASCII spellings: <-> -> \/ /\ ~ ! & |, and the Lean abbreviations \iff \to \or \and \not.

export const MAX_ATOMS = 4;

const ALIASES = [
  ['<->', '↔'], ['\\iff', '↔'], ['->', '→'], ['\\to', '→'], ['\\/', '∨'], ['\\or', '∨'], ['||', '∨'], ['|', '∨'],
  ['/\\', '∧'], ['\\and', '∧'], ['&&', '∧'], ['&', '∧'], ['\\not', '¬'], ['~', '¬'], ['!', '¬'],
];

export class PropError extends Error {}

function tokenize(src) {
  const toks = [];
  let i = 0;
  const s = String(src);
  if (s.length > 400) throw new PropError('the formula is longer than 400 characters');
  outer: while (i < s.length) {
    const c = s[i];
    if (/\s/.test(c)) { i++; continue; }
    for (const [a, g] of ALIASES) if (s.startsWith(a, i)) { toks.push({ t: g, at: i }); i += a.length; continue outer; }
    if ('↔→∨∧¬()'.includes(c)) { toks.push({ t: c, at: i }); i++; continue; }
    const m = /^[A-Za-z][A-Za-z0-9_]*/.exec(s.slice(i));
    if (m) { toks.push({ t: m[0] === 'True' || m[0] === 'False' ? m[0] : 'atom', v: m[0], at: i }); i += m[0].length; continue; }
    throw new PropError(`unexpected "${c}" at position ${i + 1}`);
  }
  return toks;
}

/** Parse a formula. Returns { ok: true, ast, atoms } or { ok: false, error }. */
export function parse(src) {
  try {
    const toks = tokenize(src);
    let k = 0;
    const peek = () => toks[k]?.t;
    const take = (t) => { if (peek() !== t) throw new PropError(`expected "${t}"${toks[k] ? ` at position ${toks[k].at + 1}` : ' at the end'}`); return toks[k++]; };
    let depth = 0;
    const iff = () => {
      const l = imp();
      if (peek() !== '↔') return l;
      k++;
      const e = { op: 'iff', l, r: imp() };
      if (peek() === '↔') throw new PropError('↔ does not chain in Lean; add parentheses');
      return e;
    };
    const imp = () => { const l = or(); if (peek() === '→') { k++; return { op: 'imp', l, r: imp() }; } return l; };
    const or = () => { const l = and(); if (peek() === '∨') { k++; return { op: 'or', l, r: or() }; } return l; };
    const and = () => { const l = not(); if (peek() === '∧') { k++; return { op: 'and', l, r: and() }; } return l; };
    const not = () => {
      if (++depth > 60) throw new PropError('the formula is nested too deeply');
      try {
        const t = peek();
        if (t === '¬') { k++; return { op: 'not', a: not() }; }
        if (t === 'True' || t === 'False') { k++; return { op: 'const', v: t === 'True' }; }
        if (t === 'atom') return { op: 'atom', name: toks[k++].v };
        if (t === '(') { k++; const e = iff(); take(')'); return e; }
        throw new PropError(t ? `unexpected "${t}" at position ${toks[k].at + 1}` : 'the formula ends too early');
      } finally { depth--; }
    };
    if (!toks.length) throw new PropError('the formula is empty');
    const ast = iff();
    if (k < toks.length) throw new PropError(`unexpected "${toks[k].t === 'atom' ? toks[k].v : toks[k].t}" at position ${toks[k].at + 1}`);
    const atoms = [];
    const walk = (n) => { if (n.op === 'atom' && !atoms.includes(n.name)) atoms.push(n.name); for (const c of [n.a, n.l, n.r]) if (c) walk(c); };
    walk(ast);
    if (atoms.length > MAX_ATOMS) throw new PropError(`at most ${MAX_ATOMS} atoms (found ${atoms.length})`);
    return { ok: true, ast, atoms };
  } catch (e) {
    if (e instanceof PropError) return { ok: false, error: e.message };
    return { ok: false, error: 'could not read the formula' };
  }
}

export function evaluate(n, env) {
  switch (n.op) {
    case 'const': return n.v;
    case 'atom': return !!env[n.name];
    case 'not': return !evaluate(n.a, env);
    case 'and': return evaluate(n.l, env) && evaluate(n.r, env);
    case 'or': return evaluate(n.l, env) || evaluate(n.r, env);
    case 'imp': return !evaluate(n.l, env) || evaluate(n.r, env);
    case 'iff': return evaluate(n.l, env) === evaluate(n.r, env);
    default: return false;
  }
}

const PREC = { iff: 1, imp: 2, or: 3, and: 4, not: 5, atom: 6, const: 6 };
const SYM = { iff: '↔', imp: '→', or: '∨', and: '∧' };

/** Print with the fewest parentheses Lean needs (same precedences as the parser). */
export function show(n, parent = 0, side = '') {
  let s;
  if (n.op === 'atom') s = n.name;
  else if (n.op === 'const') s = n.v ? 'True' : 'False';
  else if (n.op === 'not') s = `¬${show(n.a, PREC.not)}`;
  else {
    const p = PREC[n.op];
    // →, ∨ and ∧ are right-associative; ↔ does not chain, so both its sides need a tighter operator.
    const lp = p + 1, rp = n.op === 'iff' ? p + 1 : p;
    s = `${show(n.l, lp, 'l')} ${SYM[n.op]} ${show(n.r, rp, 'r')}`;
  }
  void side;
  return PREC[n.op] < parent ? `(${s})` : s;
}

/** Every row of the truth table: atoms in order, true first (as printed on paper). */
export function table(parsed) {
  const { ast, atoms } = parsed;
  const rows = [];
  const n = atoms.length;
  for (let m = 0; m < 1 << n; m++) {
    const env = {};
    atoms.forEach((a, k) => { env[a] = !((m >> (n - 1 - k)) & 1); });
    rows.push({ env, value: evaluate(ast, env) });
  }
  const trues = rows.filter((r) => r.value).length;
  const verdict = trues === rows.length ? 'tautology' : trues === 0 ? 'contradiction' : 'contingent';
  return { atoms, rows, trues, verdict };
}

/**
 * The Lean `example` that checks the verdict with `decide`, quantifying the atoms over Bool
 * (`∀ p q : Bool, …` decides on Lean 4.36; CI elaborates every shipped formula this way).
 */
export function toLean(parsed, verdict) {
  const body = show(parsed.ast);
  const bind = parsed.atoms.length ? `${parsed.atoms.join(' ')} : Bool` : null;
  const all = bind ? `∀ ${bind}, (${body})` : `(${body})`;
  const some = bind ? `∃ ${bind}, (${body})` : `(${body})`;
  if (verdict === 'tautology') return `example : ${all} := by decide`;
  if (verdict === 'contradiction') return `example : ${bind ? `∀ ${bind}, ¬(${body})` : `¬(${body})`} := by decide`;
  return `example : (${some}) ∧ ¬(${all}) := by decide`;
}
