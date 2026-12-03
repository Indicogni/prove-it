// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Quantifier Game, ε–N mode (AUTHORING §7.13, Tier B; DECISIONS/open-35-engine-and-site §1): exact
// rational arithmetic on a sequence given by a closed formula in n, for the build, the tests and the
// browser (copied to assets/labs/epsn.js). No eval.
//
// A model is { v: 1, mode: "eps-n", fixtures: [{ id, title, seq, limit, claim: "true"|"false",
// proof: "<repository path>#<theorem>", eps?: ["1/10", …], note?, feedback? }] }. The learner plays
// the threshold side: the course names a tolerance ε, the learner answers with N, and the lab looks
// for an n ≥ N with |a(n) − L| ≥ ε. The lab only searches; each fixture's claim is a theorem in a
// committed course file that the engine elaborates.
//
// Formulas: whole numbers, n, + - * /, ^ with a whole exponent (at most 64, or any exponent on
// -1, 0 and 1), parentheses and unary minus: "1/(n+1)", "(1000 + 120*n)/(n+1)", "(-1)^n".

const gcd = (a, b) => { a = a < 0n ? -a : a; b = b < 0n ? -b : b; while (b) [a, b] = [b, a % b]; return a; };
export function rat(p, q = 1n) {
  if (q === 0n) throw new Error('division by zero');
  if (q < 0n) { p = -p; q = -q; }
  const g = gcd(p, q) || 1n;
  return { p: p / g, q: q / g };
}
const add = (a, b) => rat(a.p * b.q + b.p * a.q, a.q * b.q);
const sub = (a, b) => rat(a.p * b.q - b.p * a.q, a.q * b.q);
const mul = (a, b) => rat(a.p * b.p, a.q * b.q);
const div = (a, b) => { if (b.p === 0n) throw new Error('division by zero'); return rat(a.p * b.q, a.q * b.p); };
const abs = (a) => rat(a.p < 0n ? -a.p : a.p, a.q);
/** a < b on rationals. */
export const lt = (a, b) => a.p * b.q < b.p * a.q;
export const show = (a) => (a.q === 1n ? String(a.p) : `${a.p}/${a.q}`);

function pow(b, e) {
  if (e.q !== 1n) throw new Error('an exponent is a whole number');
  let k = e.p;
  if (k < 0n) throw new Error('an exponent is a whole number');
  if (b.q === 1n && (b.p === 1n || b.p === 0n)) return k === 0n ? rat(1n) : b;
  if (b.q === 1n && b.p === -1n) return k % 2n === 0n ? rat(1n) : rat(-1n);
  if (k > 64n) throw new Error('an exponent above 64 on a base other than -1, 0 or 1');
  let r = rat(1n);
  for (; k > 0n; k--) r = mul(r, b);
  return r;
}

function tokens(src) {
  const out = [];
  const s = String(src);
  for (let i = 0; i < s.length;) {
    const c = s[i];
    if (/\s/.test(c)) { i++; continue; }
    if (/[0-9]/.test(c)) { let j = i; while (j < s.length && /[0-9]/.test(s[j])) j++; out.push({ t: 'num', v: BigInt(s.slice(i, j)) }); i = j; continue; }
    if (c === 'n') { out.push({ t: 'n' }); i++; continue; }
    if ('+-*/^()'.includes(c)) { out.push({ t: c }); i++; continue; }
    throw new Error(`unexpected "${c}"`);
  }
  return out;
}

/** Parse a formula in n: { ok, ast } or { ok: false, error }. */
export function parseSeq(src) {
  let ts;
  try { ts = tokens(src); } catch (e) { return { ok: false, error: e.message }; }
  let p = 0;
  const is = (t) => ts[p] && ts[p].t === t;
  const fail = (m) => { throw new Error(m); };
  function sum() { let a = prod(); while (is('+') || is('-')) { const op = ts[p++].t; a = { k: op, a, b: prod() }; } return a; }
  function prod() { let a = unary(); while (is('*') || is('/')) { const op = ts[p++].t; a = { k: op, a, b: unary() }; } return a; }
  function unary() { if (is('-')) { p++; return { k: 'neg', a: unary() }; } return power(); }
  function power() { const a = atom(); if (is('^')) { p++; return { k: '^', a, b: unary() }; } return a; }
  function atom() {
    if (is('num')) return { k: 'num', v: ts[p++].v };
    if (is('n')) { p++; return { k: 'n' }; }
    if (is('(')) { p++; const e = sum(); if (!is(')')) fail('a "(" is not closed'); p++; return e; }
    return fail(ts[p] ? `unexpected "${ts[p].t}"` : 'the formula ends too early');
  }
  try {
    if (!ts.length) return { ok: false, error: 'the formula is empty' };
    const ast = sum();
    if (p < ts.length) fail(`unexpected "${ts[p].t}"`);
    return { ok: true, ast };
  } catch (e) { return { ok: false, error: e.message }; }
}

/** The value of a formula at a whole number n (a BigInt or a number), as an exact rational. */
export function evalSeq(ast, n) {
  const N = rat(BigInt(n));
  const go = (e) => {
    switch (e.k) {
      case 'num': return rat(e.v);
      case 'n': return N;
      case 'neg': { const a = go(e.a); return rat(-a.p, a.q); }
      case '+': return add(go(e.a), go(e.b));
      case '-': return sub(go(e.a), go(e.b));
      case '*': return mul(go(e.a), go(e.b));
      case '/': return div(go(e.a), go(e.b));
      case '^': return pow(go(e.a), go(e.b));
      default: throw new Error('unknown node');
    }
  };
  return go(ast);
}

/** A rational written as "p", "-p" or "p/q". */
export function parseRat(s) {
  const m = /^\s*(-?\d+)\s*(?:\/\s*(\d+))?\s*$/.exec(String(s));
  if (!m || m[2] === '0') return null;
  return rat(BigInt(m[1]), BigInt(m[2] || 1));
}

/**
 * Look for an n ≥ N with |a(n) − L| ≥ ε: every n from N to N + window, then N·2^j and the powers of
 * 2 and of 10 above N, up to about 10^18. Returns { n, value, gap } for the first one found, or null
 * (nothing found: no proof that none exists, which is the course theorem's job).
 */
export function findFailure(ast, limit, eps, N, window = 2000) {
  const start = BigInt(N);
  const test = (n) => {
    let v;
    try { v = evalSeq(ast, n); } catch { return null; }
    const gap = abs(sub(v, limit));
    return lt(gap, eps) ? null : { n, value: v, gap };
  };
  for (let n = start; n <= start + BigInt(window); n++) { const r = test(n); if (r) return r; }
  const probes = new Set();
  const top = 10n ** 18n;
  for (let x = start * 2n || 1n; x <= top; x *= 2n) probes.add(x);
  for (let x = 1n; x <= top; x *= 2n) if (x > start + BigInt(window)) probes.add(x);
  for (let x = 1n; x <= top; x *= 10n) if (x > start + BigInt(window)) probes.add(x);
  for (const n of [...probes].sort((a, b) => (a < b ? -1 : 1))) { const r = test(n); if (r) return r; }
  return null;
}

export const DEFAULT_EPS = ['1/10', '1/100', '1/1000'];

/** The ε–N model: shape, formulas and tolerances (the claims are theorems the engine checks). */
export function checkEpsModel(d) {
  const problems = [];
  const fixtures = [];
  if (!d || d.v !== 1 || d.mode !== 'eps-n' || !Array.isArray(d.fixtures) || !d.fixtures.length) { problems.push('an ε–N model is { v: 1, mode: "eps-n", fixtures: [...] }'); return { problems, fixtures }; }
  const ids = new Set();
  for (const f of d.fixtures) {
    const where = `fixture ${f && f.id}`;
    if (!f || !/^[a-z0-9][a-z0-9-]*$/.test(f.id || '')) { problems.push(`${where}: id must be lowercase letters, digits and hyphens`); continue; }
    if (ids.has(f.id)) problems.push(`${where} is repeated`);
    ids.add(f.id);
    if (typeof f.title !== 'string' || !f.title.trim()) problems.push(`${where}: needs a title`);
    const seq = parseSeq(f.seq);
    if (!seq.ok) { problems.push(`${where}: seq: ${seq.error}`); continue; }
    const limit = parseRat(f.limit);
    if (!limit) problems.push(`${where}: limit is a rational, "p" or "p/q"`);
    if (!['true', 'false'].includes(String(f.claim))) problems.push(`${where}: claim is "true" or "false"`);
    if (!/^[\w./-]+\.lean#[\w.']+$/.test(f.proof || '')) problems.push(`${where}: proof is "<repository path>.lean#<theorem>"`);
    const eps = (f.eps || DEFAULT_EPS).map(parseRat);
    if (!eps.length || eps.some((e) => !e || e.p <= 0n)) problems.push(`${where}: eps lists positive rationals`);
    for (const k of [0, 1, 2]) { try { evalSeq(seq.ast, k); } catch (e) { problems.push(`${where}: a(${k}): ${e.message}`); } }
    if (f.feedback !== undefined && (typeof f.feedback !== 'string' || !f.feedback.trim())) problems.push(`${where}: feedback is a sentence shown after the verdict`);
    if (!problems.length) fixtures.push({ f, ast: seq.ast, limit, eps });
  }
  return { problems, fixtures };
}
