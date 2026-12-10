// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Figures (AUTHORING §3.6, §7.14).
//   validateFigure(svg)            the quality rules for a hand-authored concept figure
//   inlineFigure(svg, id)          prefix ids, add aria wiring, strip the prolog, for inlining
//   goalTreeSvg(decl, opts)        the generated Goal Tree (:::tree), from generated/states only
// Every colour comes from a CSS class bound to the course tokens (figures.css), so one SVG
// works in light and dark themes. No style attributes, no <style>.

import { escapeHtml } from './lean-highlight.mjs';

export const FIGURE_MAX_BYTES = 30 * 1024;
const COLOUR_ATTRS = /\s(fill|stroke|stop-color|color|flood-color|lighting-color)\s*=\s*"([^"]*)"/gi;

/** Returns a list of problems; an empty list means the figure follows §3.6. */
export function validateFigure(svg) {
  const p = [];
  const s = String(svg);
  const size = Buffer.byteLength(s, 'utf8');
  if (size > FIGURE_MAX_BYTES) p.push(`figure is ${(size / 1024).toFixed(1)} KB (budget 30 KB)`);
  const root = /<svg\b[^>]*>/i.exec(s);
  if (!root) { p.push('not an SVG document'); return p; }
  // A figure whose parts are links (the home page's course map) is a group of links, not one image:
  // role="img" would hide focusable links inside an image (axe nested-interactive, Phase 5).
  const linked = /<a\b[^>]*\shref=/.test(s);
  if (!/\srole="img"/.test(root[0]) && !(linked && /\srole="group"/.test(root[0]))) p.push(linked ? 'the <svg> element needs role="img", or role="group" when its parts are links' : 'the <svg> element needs role="img"');
  if (linked && /\srole="img"/.test(root[0])) p.push('an <svg> with links inside needs role="group", not role="img" (the links would be hidden inside an image)');
  if (!/\sviewBox="/.test(root[0])) p.push('the <svg> element needs a viewBox (it must scale to 360 px wide)');
  if (!/<title\b[^>]*>[^<]+<\/title>/.test(s)) p.push('a <title> stating the claim is required');
  if (!/<desc\b[^>]*>[^<]+<\/desc>/.test(s)) p.push('a <desc> is required');
  if (/\sstyle\s*=/i.test(s)) p.push('style= attributes are not allowed (use classes from figures.css)');
  if (/<style\b/i.test(s)) p.push('<style> is not allowed (use classes from figures.css)');
  if (/<(script|foreignObject|image|iframe)\b/i.test(s)) p.push('scripts, images and foreign objects are not allowed');
  if (/\son[a-z]+\s*=/i.test(s)) p.push('event handlers are not allowed');
  for (const m of s.matchAll(/\s(?:xlink:)?href\s*=\s*"([^"]*)"/gi)) if (!m[1].startsWith('#')) p.push(`external reference ${m[1]}`);
  if (/url\(\s*['"]?(?!#)/i.test(s)) p.push('url() may point only inside the figure');
  for (const m of s.matchAll(COLOUR_ATTRS)) {
    if (!/^(none|currentColor|url\(#[^)]+\)|inherit|transparent)$/i.test(m[2].trim())) p.push(`hard-coded colour ${m[1]}="${m[2]}" (use a class bound to a token, or currentColor)`);
  }
  if (/\b(rgba?|hsla?)\(/i.test(s.replace(/<title[\s\S]*?<\/title>|<desc[\s\S]*?<\/desc>/g, ''))) p.push('hard-coded colour function');
  // §3.5: the circle means SAFE and only with the word SAFE (beside it, or as the figure's legend);
  // a generic "good" mark is a check mark (fig-closed) or a neutral dot (fig-dot) (open-site-fixer §4).
  const body = s.replace(/<title[\s\S]*?<\/title>|<desc[\s\S]*?<\/desc>/g, '');
  if (/class="[^"]*\bfig-safe-shape\b/.test(body) && !/<text\b[^>]*>[^<]*\bSAFE\b/.test(body)) p.push('fig-safe-shape (the SAFE circle) without the word SAFE in a <text>; use ✓ (fig-closed) or a neutral dot (fig-dot) for other marks (§3.5)');
  return p;
}

const num = (s, d = 0) => { const v = parseFloat(s); return Number.isFinite(v) ? v : d; };
const attr = (tag, name) => (new RegExp(`\\s${name}\\s*=\\s*"([^"]*)"`).exec(tag) || [])[1];
const MONO_ADVANCE = 0.6; // an em fraction; the figure font is the course mono stack

/**
 * Text lines that overprint (DECISIONS/open-05-06-engine-and-site §4.1): two lines whose
 * horizontal extents overlap and whose baselines are closer than the font size. Positions follow
 * `translate(…)` on enclosing groups; widths are estimated for a monospace font. Warnings only.
 */
export function figureWarnings(svg) {
  const s = String(svg).replace(/<!--[\s\S]*?-->/g, '').replace(/<(title|desc)\b[\s\S]*?<\/\1>/g, '');
  const lines = [];
  const stack = [[0, 0, 11]];
  let text = null; // the open <text>: { x, y, size, anchor, parts }
  for (const m of s.matchAll(/<(\/?)([a-zA-Z]+)\b([^>]*?)(\/?)>|([^<]+)/g)) {
    const [, close, name, rest, self, chars] = m;
    const top = stack[stack.length - 1];
    if (chars !== undefined) { if (text && chars.trim()) text.cur.chars += chars.replace(/&[a-z#0-9]+;/gi, 'x'); continue; }
    const tag = `<${name}${rest}>`;
    if (name === 'g' || name === 'svg') {
      if (close) { stack.pop(); continue; }
      const t = /translate\(\s*([-\d.]+)[\s,]*([-\d.]+)?\s*\)/.exec(attr(tag, 'transform') || '');
      const size = num(attr(tag, 'font-size'), top[2]);
      if (!self) stack.push([top[0] + (t ? num(t[1]) : 0), top[1] + (t ? num(t[2]) : 0), size]);
      continue;
    }
    if (name === 'text') {
      if (close) { if (text) { lines.push(...text.parts.filter((p) => p.chars.trim())); text = null; } continue; }
      const size = num(attr(tag, 'font-size'), top[2]);
      const first = { x: top[0] + num(attr(tag, 'x')), y: top[1] + num(attr(tag, 'y')), size, anchor: attr(tag, 'text-anchor') || 'start', chars: '' };
      text = { parts: [first], cur: first };
      if (self) text = null;
      continue;
    }
    if (name === 'tspan' && text && !close) {
      const x = attr(tag, 'x'), y = attr(tag, 'y'), dy = attr(tag, 'dy');
      const size = num(attr(tag, 'font-size'), text.cur.size);
      if (x !== undefined || y !== undefined || dy !== undefined) {
        const prev = text.parts[text.parts.length - 1];
        const part = { x: x !== undefined ? top[0] + num(x) : prev.x, y: y !== undefined ? top[1] + num(y) : prev.y + num(dy), size, anchor: attr(tag, 'text-anchor') || prev.anchor, chars: '' };
        text.parts.push(part);
        text.cur = part;
      } else text.cur.size = Math.max(text.cur.size, size);
    }
  }
  const extent = (l) => {
    const w = [...l.chars.trim()].length * l.size * MONO_ADVANCE;
    const x0 = l.anchor === 'middle' ? l.x - w / 2 : l.anchor === 'end' ? l.x - w : l.x;
    return [x0, x0 + w];
  };
  const out = [];
  for (let i = 0; i < lines.length; i++) {
    for (let j = i + 1; j < lines.length; j++) {
      const a = lines[i], b = lines[j];
      const [a0, a1] = extent(a), [b0, b1] = extent(b);
      if (Math.min(a1, b1) - Math.max(a0, b0) <= 1) continue;
      if (Math.abs(a.y - b.y) < Math.min(a.size, b.size) - 0.01) out.push(`text lines may overprint: "${a.chars.trim().slice(0, 30)}" (y ${a.y}) and "${b.chars.trim().slice(0, 30)}" (y ${b.y}) are closer than the font size`);
    }
  }
  return out;
}

/** Prepare a valid figure for inlining: unique ids, aria wiring, no prolog or comments. */
export function inlineFigure(svg, id) {
  let s = String(svg).replace(/<\?xml[\s\S]*?\?>/, '').replace(/<!DOCTYPE[\s\S]*?>/i, '').replace(/<!--[\s\S]*?-->/g, '').trim();
  const pre = `${id}-`;
  s = s.replace(/\sid="([^"]+)"/g, (all, x) => ` id="${pre}${x}"`)
    .replace(/(\s(?:xlink:)?href=")#([^"]+)"/g, (all, a, x) => `${a}#${pre}${x}"`)
    .replace(/url\(#([^)]+)\)/g, (all, x) => `url(#${pre}${x})`);
  // Give title and desc ids, then point aria-labelledby at both.
  if (!/<title\b[^>]*\sid=/.test(s)) s = s.replace(/<title\b/, `<title id="${pre}title"`);
  if (!/<desc\b[^>]*\sid=/.test(s)) s = s.replace(/<desc\b/, `<desc id="${pre}desc"`);
  const tid = /<title\b[^>]*\sid="([^"]+)"/.exec(s)[1];
  const did = /<desc\b[^>]*\sid="([^"]+)"/.exec(s)[1];
  s = s.replace(/<svg\b([^>]*)>/, (all, attrs) => {
    let a = attrs.replace(/\saria-labelledby="[^"]*"/, '').replace(/\s(width|height)="[^"]*"/g, '');
    // The shared figure classes in figures.css hang off svg.fig.
    a = /\sclass="/.test(a) ? a.replace(/\sclass="([^"]*)"/, (m, c) => ` class="fig ${c}"`) : `${a} class="fig"`;
    return `<svg${a} aria-labelledby="${tid} ${did}" focusable="false">`;
  });
  const title = /<title\b[^>]*>([^<]*)<\/title>/.exec(s)[1];
  return { svg: s, title };
}

/* ------------------------------------------------------------------ */
/* Goal Tree                                                           */
/* ------------------------------------------------------------------ */

const W = 190, GX = 26, GY = 66, PAD = 12;
const CH = 6.6; // average advance of an 11 px mono glyph
// Goal Tree text is 13 px (figures.css), so its cards measure with a 13 px advance; a card grows
// with its goal up to W_MAX before the goal wraps, and wraps before it is cut (open-site-fixer §19).
const CH_T = 7.8, W_MAX = 340, TREE_LINES = 3;
const clip = (s, n) => (s.length > n ? s.slice(0, n - 1) + '…' : s);
const first = (t) => String(t).split('\n')[0];
const hypList = (g) => (g ? g.hyps.flatMap((h) => h.names.map((n) => ({ name: n, type: h.type }))) : []);

/** What a step did to the hypotheses: { added: ["hp : p"], removed: ["h"] } (DECISIONS/open-05-tree-hypotheses). */
export function hypDelta(parent, goal) {
  if (!parent || !goal) return { added: [], removed: [] };
  const before = new Map(hypList(parent).map((h) => [h.name, h.type]));
  const after = new Map(hypList(goal).map((h) => [h.name, h.type]));
  const added = [...after].filter(([n, t]) => before.get(n) !== t).map(([n, t]) => `${n} : ${t}`);
  const removed = [...before.keys()].filter((n) => !after.has(n));
  return { added, removed };
}
export const deltaText = (d) => [...d.added.map((x) => `+ ${x}`), ...d.removed.map((x) => `− ${x}`)].join(', ');

const holds = (outer, inner) => outer.range && inner.range && outer !== inner &&
  (inner.range[0] > outer.range[0] || (inner.range[0] === outer.range[0] && inner.range[1] >= outer.range[1])) &&
  (inner.range[2] < outer.range[2] || (inner.range[2] === outer.range[2] && inner.range[3] <= outer.range[3]));
/** `| ctor … =>`, `case … =>` and `next =>` focus a goal; they do not prove it. */
const FOCUS = /^\s*(\||case\b|next\b)/;
const REWRITE = /^\s*(rw|rewrite|rwa|erw|nth_rewrite|nth_rw|simp_rw|rw_mod_cast)\b/;

function grow(decl, node, stepBase = 0, has = () => false) {
  let root = null;
  const at = new Map(); // step -> the node it acted on
  decl.steps.forEach((s, k) => {
    const g = s.before[0];
    if (!g) return;
    // One rule of a rewrite is part of its rewrite step, not a step of its own.
    if (decl.steps.slice(0, k).some((p) => holds(p, s) && REWRITE.test(p.tactic))) return;
    const fresh = !has(g);
    const n = node(g);
    if (!root) root = n;
    at.set(s, n);
    // A goal that first appears inside a block (`induction … with | … =>`, `case … =>`) hangs
    // under the goal of the step whose source holds it (DECISIONS/open-08-03-goal-tree-case).
    if (fresh && n !== root && !n.via) {
      const outer = decl.steps.slice(0, k).reverse().find((p) => holds(p, s) && at.has(p) && at.get(p) !== n);
      if (outer) {
        const p = at.get(outer);
        n.via = outer; n.born = stepBase + k; n.delta = hypDelta(p.goal, g);
        p.kids.push(n);
        if (p.closedBy === outer) { p.closedBy = null; p.closedAt = null; p.sorry = false; }
      }
    }
    if (s.failed) { n.failedBy = s.tactic; n.failedAt = stepBase + k + 1; return; }
    if (FOCUS.test(s.tactic)) return;
    const born = s.after.filter((x) => s.new.includes(x.mvar));
    for (const b of born) {
      if (b.mvar === n.id) continue;
      const c = node(b);
      if (!c.via) { c.via = s; c.born = stepBase + k + 1; c.delta = hypDelta(g, b); n.kids.push(c); }
    }
    if (born.length && n.closedBy) { n.closedBy = null; n.closedAt = null; n.sorry = false; }
    if (!born.length && s.closed.includes(g.mvar) && !n.kids.length) { n.closedBy = s; n.closedAt = stepBase + k + 1; n.sorry = /^sorry\b/.test(s.tactic.trim()); }
  });
  return root;
}

/**
 * The tree of goals: a node per goal, an edge per tactic that turned one goal into others.
 * `dead`: [{ decl, anchor }]: a wrong choice from another proof, grafted at the goal it acted on
 * (matched by its exact text) and marked as a dead end (DECISIONS/open-05-tree-dead-end).
 */
export function goalTree(decl, { dead = [] } = {}) {
  const nodes = new Map();
  const node = (g, prefix = '') => {
    const id = prefix + g.mvar;
    if (!nodes.has(id)) nodes.set(id, { id, goal: g, kids: [], via: null, born: 0, delta: { added: [], removed: [] }, closedBy: null, closedAt: null, failedBy: null, failedAt: null, sorry: false, dead: false });
    return nodes.get(id);
  };
  const root = grow(decl, (g) => node(g), 0, (g) => nodes.has(g.mvar));
  const problems = [];
  dead.forEach((d, j) => {
    const k = d.decl.steps.findIndex((s) => s.anchor === d.anchor);
    if (k < 0) { problems.push(`dead branch: no step with anchor "${d.anchor}"`); return; }
    const at = d.decl.steps[k];
    const text = at.before[0]?.text;
    const host = [...nodes.values()].find((n) => !n.dead && n.goal.text === text);
    if (!host) { problems.push(`dead branch ${d.anchor}: the goal it acts on is not in this tree`); return; }
    // The host's own move in the main proof decides when the alternative appears.
    const sib = host.kids[0]?.born || host.closedAt || host.failedAt || 0;
    // A step that fails (an error, or a pinned one that leaves the same goal and no new one) is
    // drawn as a dead-end leaf under its goal: "fails here" (DECISIONS/open-07-site-requests §1).
    if (at.failed || (!at.new.length && at.after.some((g) => g.mvar === at.before[0].mvar))) {
      const leaf = node({ ...at.before[0], mvar: `fail-${j}` }, `d${j}:`);
      Object.assign(leaf, { via: at, born: sib, dead: true, failedBy: at.tactic, failedAt: sib, failsHere: true });
      host.kids.push(leaf);
      return;
    }
    const sub = new Map();
    const dnode = (g) => { const n = node(g, `d${j}:`); sub.set(n.id, n); return n; };
    grow({ steps: d.decl.steps.slice(k) }, dnode, 0, (g) => sub.has(`d${j}:${g.mvar}`));
    const first2 = sub.get(`d${j}:${at.before[0].mvar}`);
    for (const n of sub.values()) { n.dead = true; n.born = sib; if (n.closedAt) n.closedAt = sib; }
    for (const c of first2 ? first2.kids : []) host.kids.push(c);
    if (first2 && !first2.kids.length) problems.push(`dead branch ${d.anchor}: the step leaves no new goal to draw`);
  });
  return { root, problems };
}

/** Layered layout: leaves left to right, parents centred over their children. */
function layered(root) {
  let leaf = 0;
  let depth = 0;
  const place = (n, d) => {
    n.d = d;
    depth = Math.max(depth, d);
    if (!n.kids.length) { n.x = leaf++; return; }
    n.kids.forEach((k) => place(k, d + 1));
    n.x = (n.kids[0].x + n.kids[n.kids.length - 1].x) / 2;
  };
  place(root, 0);
  return { leaves: Math.max(1, leaf), depth };
}

const tagFor = (step) => (step?.label ? `${step.label === 'safe' ? '● SAFE' : '◆ CHOICE'}` : '');
/** Children that came from the same tactic share one label (a split); different tactics are alternatives. */
const groupsOf = (n) => {
  const gs = [];
  for (const k of n.kids) { const g = gs.find((x) => x.via === k.via); if (g) g.kids.push(k); else gs.push({ via: k.via, kids: [k], dead: k.dead }); }
  return gs;
};

/** Break a goal into lines of at most `per` characters, at spaces where it can (open-00-requests §30). */
export function wrapGoal(text, per, max = 6) {
  const words = String(text).replace(/\s+/g, ' ').split(' ');
  const lines = [];
  let cur = '';
  for (let w of words) {
    while (w.length > per) { if (cur) { lines.push(cur); cur = ''; } lines.push(w.slice(0, per)); w = w.slice(per); }
    if (!cur) cur = w; else if (cur.length + 1 + w.length <= per) cur += ` ${w}`; else { lines.push(cur); cur = w; }
  }
  if (cur) lines.push(cur);
  if (lines.length > max) { lines.length = max; lines[max - 1] = clip(`${lines[max - 1]} …`, per); }
  return lines;
}
const WRAP_LINE = 14;
/** The hypotheses a step added or removed, wrapped in the card (11 px text) rather than cut with "…" (Phase 5: 08-03 hid ihl and ihr). */
const DELTA_MAX = 5;
const deltaLines = (n, w) => { const d = deltaText(n.delta); return d ? wrapGoal(d, Math.floor((w - 16) / CH), DELTA_MAX) : []; };
const extraDelta = (n, w) => Math.max(0, deltaLines(n, w).length - 1) * WRAP_LINE;
const goalLines = (n, w, wrap, max = 6) => (wrap ? wrapGoal(`⊢ ${n.goal.target}`, Math.floor((w - 16) / CH_T), max) : [clip(`⊢ ${n.goal.target}`, Math.floor((w - 16) / CH_T))]);

function cardSvg(n, x, y, w, h, { hasDelta, wrap = false, max = 6 }) {
  const tcase = n.goal.case ? `case ${n.goal.case}` : '';
  const per = Math.floor((w - 16) / CH_T);
  const tl = goalLines(n, w, wrap, max);
  const tgt = tl[0];
  const cls = n.dead ? ' failed dead' : n.sorry ? ' failed' : n.closedBy ? ' closed' : n.failedBy ? ' failed' : '';
  const delta = deltaText(n.delta);
  let ty = y + (tcase ? 15 : 0);
  const rows = [];
  if (tcase) rows.push(`<text class="fig-muted" x="${x + 8}" y="${ty}">${escapeHtml(clip(tcase, per))}</text>`);
  ty += tcase ? 18 : 27;
  // ∣ (divides) is tinted so it never reads as | (DECISIONS/open-04-site-requests §5).
  const mid = (t) => escapeHtml(t).replace(/∣/g, '<tspan class="fig-mid">∣</tspan>');
  rows.push(`<text class="fig-goal" x="${x + 8}" y="${ty}">${mid(tgt)}${tl.slice(1).map((l) => `<tspan x="${x + 8}" dy="${WRAP_LINE}">${mid(l)}</tspan>`).join('')}</text>`);
  ty += (tl.length - 1) * WRAP_LINE;
  if (hasDelta && delta) {
    const dl = wrap ? deltaLines(n, w) : [clip(delta, Math.floor((w - 16) / CH))];
    rows.push(`<text class="fig-delta" x="${x + 8}" y="${ty + 16}">${escapeHtml(dl[0])}${dl.slice(1).map((l) => `<tspan x="${x + 8}" dy="${WRAP_LINE}">${escapeHtml(l)}</tspan>`).join('')}</text>`);
  }
  const born = ` data-node="${escapeHtml(n.id)}" data-born="${n.born}"`;
  return `<g class="fig-card${cls}"${born}><title>${escapeHtml(n.goal.text)}${delta ? `\n(${escapeHtml(delta)})` : ''}${n.dead ? '\n(dead end: a wrong choice)' : ''}</title><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6"/>${rows.join('')}</g>`;
}

/** What ends a leaf: its class, the words, and the tactic named after them (with the length the layered layout clips it to). */
function endInfo(n) {
  // A dead leaf is labelled as a dead end, never with the placeholder it was closed by (open-04-site-requests §2).
  if (n.failsHere) return { cls: 'fig-failed', head: '✗ fails here: ', tac: first(n.failedBy), cut: 16 };
  if (n.dead && (n.sorry || !n.kids.length)) return { cls: 'fig-failed', head: '✗ dead end', tac: '' };
  if (n.sorry) return { cls: 'fig-failed', head: '✗ sorry: not proved', tac: '' };
  if (n.closedBy) return { cls: 'fig-closed', head: '✓ closed by ', tac: first(n.closedBy.tactic), cut: 18 };
  if (n.failedBy) return { cls: 'fig-failed', head: '✗ failed: ', tac: first(n.failedBy), cut: 18 };
  return null;
}

/** The end mark of a leaf. `per` (the indented layout) wraps it at that many characters instead of clipping the tactic. */
function endMark(n, x, y, per = 0) {
  const e = endInfo(n);
  if (!e) return '';
  const at = ` data-born="${n.closedAt ?? n.failedAt ?? n.born}"`;
  if (!per) return `<text class="${e.cls}"${at} x="${x}" y="${y}" text-anchor="middle">${escapeHtml(e.head + (e.tac ? clip(e.tac, e.cut) : ''))}</text>`;
  const ls = endLines(n, per);
  return `<text class="${e.cls}"${at} x="${x}" y="${y}" text-anchor="middle">${escapeHtml(ls[0])}${ls.slice(1).map((l) => `<tspan x="${x}" dy="${WRAP_LINE}">${escapeHtml(l)}</tspan>`).join('')}</text>`;
}
const endLines = (n, per) => { const e = endInfo(n); return e ? wrapGoal(e.head + e.tac, per, 3) : []; };

/**
 * The Goal Tree as inline SVG plus a nested-list text alternative. Two layouts of the same tree:
 * `layered` (parents over children) and `indented` (one row per goal, for phone widths, §10.2).
 */
export function goalTreeSvg(decl, { id = 'tree', title, dead = [], layout = 'layered' } = {}) {
  const { root, problems } = goalTree(decl, { dead });
  if (!root) return { svg: '', text: '', problems: ['no steps with goals'] };
  const all = [];
  const walkAll = (n) => { all.push(n); n.kids.forEach(walkAll); };
  walkAll(root);
  const hasDelta = all.some((n) => deltaText(n.delta));
  const H = hasDelta ? 66 : 50;
  const parts = [];
  const lab = (via, x, y, anchor, born, dashed) => `<text class="fig-label" data-born="${born}" x="${x}" y="${y}" text-anchor="${anchor}">${escapeHtml(clip(first(via.tactic), 26))}</text>` +
    (via.label ? `<text class="fig-tag fig-${via.label}" data-born="${born}" x="${x}" y="${y + 13}" text-anchor="${anchor}">${tagFor(via)}</text>` : '') + (dashed ? '' : '');
  let width, height;
  if (layout === 'indented') {
    const IND = 18, WI = 236, LBL = 30, END = 18;
    // On a phone, step names and end marks wrap onto more lines instead of being cut (open-36-requests §12.1).
    const PER = Math.floor(WI / CH);
    const labLines = (via) => wrapGoal(first(via.tactic), PER, 3);
    let y = PAD;
    let maxD = 0;
    // On a phone a long goal wraps inside its card, which grows to hold it.
    const hOf = (n) => H + (goalLines(n, WI, true).length - 1) * WRAP_LINE + extraDelta(n, WI);
    const place = (n, d, viaShown) => {
      maxD = Math.max(maxD, d);
      n.d = d;
      if (n.via && viaShown) y += LBL + (labLines(n.via).length - 1) * WRAP_LINE;
      n.y = y;
      n.h = hOf(n);
      const el = endLines(n, PER).length;
      y += n.h + (el ? END + (el - 1) * WRAP_LINE : 0) + 10;
      for (const g of groupsOf(n)) g.kids.forEach((k, i) => place(k, d + 1, i === 0));
    };
    const labWrapped = (via, x, yTop, born) => {
      const ls = labLines(via);
      return `<text class="fig-label" data-born="${born}" x="${x}" y="${yTop}" text-anchor="start">${escapeHtml(ls[0])}${ls.slice(1).map((l) => `<tspan x="${x}" dy="${WRAP_LINE}">${escapeHtml(l)}</tspan>`).join('')}</text>` +
        (via.label ? `<text class="fig-tag fig-${via.label}" data-born="${born}" x="${x}" y="${yTop + 13 + (ls.length - 1) * WRAP_LINE}" text-anchor="start">${tagFor(via)}</text>` : '');
    };
    place(root, 0, false);
    width = PAD * 2 + maxD * IND + WI;
    height = y + PAD;
    const px = (n) => PAD + n.d * IND;
    const draw = (n) => {
      for (const g of groupsOf(n)) {
        g.kids.forEach((k, i) => {
          const x1 = px(n) + 8, x2 = px(k);
          const y2 = k.y + Math.min(k.h, H) / 2;
          parts.push(`<path class="fig-arrow${k.dead ? ' dead' : ''}" data-born="${k.born}" d="M${x1} ${n.y + n.h} V${y2} H${x2 - 3}" marker-end="url(#ah)"/>`);
          if (i === 0) parts.push(labWrapped(g.via, px(k), k.y - LBL - (labLines(g.via).length - 1) * WRAP_LINE + 11, k.born));
          draw(k);
        });
      }
      parts.push(cardSvg(n, px(n), n.y, WI, n.h, { hasDelta, wrap: true }));
      const mark = endMark(n, px(n) + WI / 2, n.y + n.h + 13, PER);
      if (mark) parts.push(mark);
    };
    draw(root);
  } else {
    const { leaves, depth } = layered(root);
    const longest = Math.max(...all.map((n) => `⊢ ${n.goal.target}`.length));
    const W = Math.min(W_MAX, Math.max(190, Math.ceil(longest * CH_T) + 16));
    const lines = Math.max(...all.map((n) => goalLines(n, W, true, TREE_LINES).length));
    const HL = H + (lines - 1) * WRAP_LINE + Math.max(0, ...all.map((n) => extraDelta(n, W)));
    width = PAD * 2 + leaves * W + (leaves - 1) * GX;
    height = PAD * 2 + (depth + 1) * HL + depth * GY + 22;
    const px = (n) => PAD + n.x * (W + GX);
    const py = (n) => PAD + n.d * (HL + GY);
    const draw = (n) => {
      const gs = groupsOf(n);
      for (const g of gs) {
        // One tactic that opens several goals is labelled once, under the goal it acted on.
        const split = g.kids.length > 1;
        const x = px(n) + W / 2, y = py(n) + HL;
        if (split) parts.push(lab(g.via, x, y + 14, 'middle', g.kids[0].born));
        for (const k of g.kids) {
          const x1 = x, y1 = y + (split ? 32 : 0), x2 = px(k) + W / 2, y2 = py(k);
          const my = (y1 + y2) / 2;
          parts.push(`<path class="fig-arrow${k.dead ? ' dead' : ''}" data-born="${k.born}" d="M${x1} ${y1} C${x1} ${my} ${x2} ${my} ${x2} ${y2 - 4}" marker-end="url(#ah)"/>`);
          if (!split) parts.push(lab(k.via, (x1 + x2) / 2, my - 4, 'middle', k.born));
          draw(k);
        }
      }
      parts.push(cardSvg(n, px(n), py(n), W, HL, { hasDelta, wrap: true, max: TREE_LINES }));
      const mark = endMark(n, px(n) + W / 2, py(n) + HL + 16);
      if (mark) parts.push(mark);
    };
    draw(root);
  }
  const closed = all.filter((n) => n.closedBy && !n.sorry && !n.dead).length;
  const deadN = all.filter((n) => n.dead).length;
  const t = title || `Goal tree of ${decl.decl}`;
  const desc = `${all.length - deadN} goals; ${closed} closed${deadN ? `; a wrong choice adds ${deadN} goal${deadN === 1 ? '' : 's'} that end${deadN === 1 ? 's' : ''} in a dead end` : ''}. Each arrow is one tactic; it turns the goal above it into the goals below it.${hasDelta ? ' The small line on a card lists the hypotheses the step added (+) or removed (−).' : ''}`;
  const svg = `<svg class="fig goal-tree ${layout}" viewBox="0 0 ${width} ${height}"${layout === 'indented' ? '' : ` width="${width}" height="${height}"`} role="img" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">${escapeHtml(t)}</title><desc id="${id}-d">${escapeHtml(desc)}</desc>` +
    `<defs><marker id="${id}-ah" class="fig-arrowhead" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z"/></marker></defs>` +
    parts.join('').replace(/url\(#ah\)/g, `url(#${id}-ah)`) + '</svg>';
  const li = (n) => `<li${n.dead ? ' class="dead"' : ''}><code>${escapeHtml(`⊢ ${n.goal.target}`)}</code>${n.goal.case ? ` <span class="muted">(case ${escapeHtml(n.goal.case)})</span>` : ''}` +
    `${deltaText(n.delta) ? ` <span class="muted">${escapeHtml(deltaText(n.delta))}</span>` : ''}` +
    `${n.failsHere ? ` <span class="bad">fails here: <code>${escapeHtml(first(n.failedBy))}</code></span>` : n.dead && (n.sorry || !n.kids.length) ? ' <span class="bad">dead end: a wrong choice</span>' : n.failedBy ? ` <span class="bad">failed: <code>${escapeHtml(first(n.failedBy))}</code></span>` : n.sorry ? ' <span class="bad">left as sorry</span>' : n.closedBy ? ` <span class="ok">closed by <code>${escapeHtml(first(n.closedBy.tactic))}</code></span>` : ''}` +
    `${n.kids.length ? `<ul>${n.kids.map((k) => `<li>${k.dead ? 'a wrong choice, ' : ''}after <code>${escapeHtml(first(k.via.tactic))}</code>${k.via.label ? ` (${k.via.label === 'safe' ? 'SAFE' : 'CHOICE'})` : ''}:<ul>${li(k)}</ul></li>`).join('')}</ul>` : ''}</li>`;
  return { svg, text: `<ul class="tree-text">${li(root)}</ul>`, problems, nodes: all };
}

/* ------------------------------------------------------------------ */
/* Course figures generated from the course data (I38, I39)            */
/* ------------------------------------------------------------------ */

/**
 * I38, the course map (DECISIONS/open-00-requests §3): one row per chapter, grouped by part or
 * branch, one dot per planned lesson; a filled dot is an Essentials lesson. Every dot carries the
 * paths that include its lesson (data-paths), so the page can show one path at a time.
 * model: { paths: [name], groups: [{ label, chapters: [{ n, title, built, lessons: [{ id, title, essentials, paths: [name] }] }] }] }
 */
export function courseMapSvg(model, { id = 'map', links = false } = {}) {
  const WIDTH = 360, ROW = 17, HEAD = 26, DOT = 8.5, R = 3.1;
  const maxDots = Math.max(1, ...model.groups.flatMap((g) => g.chapters.map((c) => c.lessons.length)));
  const dotsW = maxDots * DOT + 4;
  const titleChars = Math.floor((WIDTH - 12 - 24 - dotsW - 10) / CH);
  const parts = [];
  let y = 8;
  // Three dot styles: filled for Essentials, hollow for any other written lesson, dashed and faint for a
  // lesson that is planned but not written yet (site-qa-branches, "course map draws written and unwritten lessons alike").
  // Once every lesson is written, the third style and its legend entry go (Phase 5: a finished course
  // must not read as unfinished), and a written lesson is simply "other lesson".
  const unwritten = model.groups.some((g) => g.chapters.some((c) => c.lessons.some((l) => l.written === false)));
  parts.push(`<circle class="fig-map-dot ess" cx="14" cy="${y + 8}" r="${R}"/><text class="fig-muted" x="22" y="${y + 12}">Essentials lesson</text>` +
    `<circle class="fig-map-dot" cx="140" cy="${y + 8}" r="${R}"/><text class="fig-muted" x="148" y="${y + 12}">${unwritten ? 'written lesson' : 'other lesson'}</text>` +
    (unwritten ? `<circle class="fig-map-dot plan" cx="252" cy="${y + 8}" r="${R}"/><text class="fig-muted" x="260" y="${y + 12}">planned lesson</text>` : ''));
  y += 22;
  let lessons = 0;
  for (const [gi, g] of model.groups.entries()) {
    y += gi ? HEAD - 8 : 4;
    // A long group heading wraps onto a second line, never cut with an ellipsis.
    const gl = wrapGoal(g.label, Math.floor((WIDTH - 16) / CH), 2);
    parts.push(`<text class="fig-label" x="8" y="${y + 10}">${escapeHtml(gl[0])}${gl.slice(1).map((l) => `<tspan x="8" dy="${ROW - 3}">${escapeHtml(l)}</tspan>`).join('')}</text>`);
    y += 10 + (gl.length - 1) * (ROW - 3);
    for (const c of g.chapters) {
      y += ROW;
      lessons += c.lessons.length;
      // data-p: the paths that include the lesson, as bits over model.paths (kept small: §3.6's 30 KB).
      const bits = (l) => (model.paths || []).reduce((b, p, k) => (l.paths.includes(p) ? b | (1 << k) : b), 0);
      const dots = c.lessons.map((l, k) => `<circle class="fig-map-dot${l.essentials ? ' ess' : l.written === false ? ' plan' : ''}" data-p="${bits(l)}" cx="${WIDTH - dotsW + 4 + k * DOT}" cy="${y - 4}" r="${R}"/>`).join('');
      // A long title wraps onto a second line rather than being cut (open-site-fixer §23); on the
      // home page each row links to its chapter in the list below the figure.
      const tl = wrapGoal(c.title.replace(/`/g, ''), titleChars, 2);
      const more = tl.slice(1).map((l) => `<tspan x="30" dy="${ROW - 3}">${escapeHtml(l)}</tspan>`).join('');
      const row = `<g class="fig-map-ch" data-ch="${escapeHtml(c.n)}"><title>${escapeHtml(`Chapter ${c.n}: ${c.title}${c.built ? '' : ' (in preparation)'}`)}</title>` +
        `<text class="fig-accent" x="8" y="${y}">${escapeHtml(c.n)}</text><text class="${c.built ? 'fig-ink' : 'fig-muted'}" x="30" y="${y}">${escapeHtml(tl[0])}${more}</text>${dots}</g>`;
      parts.push(links ? `<a href="#ch-${escapeHtml(c.n)}" aria-label="${escapeHtml(`Chapter ${c.n}: ${c.title}${c.built ? '' : ' (in preparation)'}`)}">${row}</a>` : row);
      y += (tl.length - 1) * (ROW - 3);
    }
  }
  const height = y + 12;
  const chapters = model.groups.reduce((n, g) => n + g.chapters.length, 0);
  const svg = `<svg class="fig fig-map" viewBox="0 0 ${WIDTH} ${height}" role="${links ? 'group' : 'img'}" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">The course map: every chapter and its ${unwritten ? 'planned ' : ''}lessons</title>` +
    `<desc id="${id}-d">${escapeHtml(`${chapters} chapters and ${lessons} ${unwritten ? 'planned ' : ''}lessons, grouped by part and branch. One dot per lesson; a filled dot is an Essentials lesson${unwritten ? ', a dashed faint dot a lesson not written yet' : ''}. Generated from the course data.`)}</desc>${parts.join('')}</svg>`;
  return { svg, chapters, lessons };
}

/**
 * I39, spine and branches: the spine every path takes, the two branches after it with their
 * capstones, and Mastery after a branch. Counts come from the course data.
 * model: { spine: { first, last, lessons, chapters }, essentials: { lessons, capstone },
 *          branches: [{ title, first, last, chapters, lessons, capstones: [] }], mastery: { first, last, chapters, lessons, capstones } }
 */
export function spineSvg(model, { id = 'spine' } = {}) {
  const WIDTH = 360;
  const parts = [];
  const box = (x, y, w, lines, cls = '') => {
    const h = 12 + lines.length * 15;
    parts.push(`<g class="fig-card${cls}"><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6"/>` +
      lines.map((l, k) => `<text class="${k ? 'fig-muted' : 'fig-goal'}" x="${x + 8}" y="${y + 18 + k * 15}">${escapeHtml(clip(l, Math.floor((w - 14) / CH)))}</text>`).join('') + '</g>');
    return h;
  };
  const arrow = (x1, y1, x2, y2) => parts.push(`<path class="fig-arrow" d="M${x1} ${y1} C${x1} ${(y1 + y2) / 2} ${x2} ${(y1 + y2) / 2} ${x2} ${y2 - 4}" marker-end="url(#${id}-ah)"/>`);
  const s = model.spine;
  let y = 8;
  const hs = box(8, y, WIDTH - 16, [`The spine: chapters ${s.first} to ${s.last}`, `${s.chapters} chapters, ${s.lessons} lessons, every path`,
    `Essentials: ${model.essentials.lessons} of them, then the`, `${model.essentials.capstone} capstone`], ' closed');
  const by = y + hs + 34;
  const bw = (WIDTH - 16 - 10) / 2;
  const bh = Math.max(...model.branches.map((b, k) => box(8 + k * (bw + 10), by, bw, [b.title, `chapters ${b.first} to ${b.last}`, `${b.chapters} chapters, ${b.lessons} lessons`, `capstone: ${b.capstones[0] || ''}`, ...b.capstones.slice(1).map((c) => `or ${c}`)])));
  model.branches.forEach((b, k) => arrow(WIDTH / 2, y + hs, 8 + k * (bw + 10) + bw / 2, by));
  const my = by + bh + 34;
  const m = model.mastery;
  const hm = box(8, my, WIDTH - 16, ['Mastery, after either branch', `chapters ${m.first} to ${m.last}: ${m.chapters} chapters, ${m.lessons} lessons`, `capstone: ${m.capstones.join(' or ')}`]);
  model.branches.forEach((b, k) => arrow(8 + k * (bw + 10) + bw / 2, by + bh, WIDTH / 2, my));
  const height = my + hm + 10;
  const svg = `<svg class="fig fig-spine" viewBox="0 0 ${WIDTH} ${height}" role="img" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">The spine, the two branches and Mastery</title>` +
    `<desc id="${id}-d">${escapeHtml(`Every path starts with the spine, chapters ${s.first} to ${s.last}. After it, one branch: ${model.branches.map((b) => `${b.title}, chapters ${b.first} to ${b.last}, ending in ${b.capstones.join(' or ')}`).join('; ')}. Mastery, chapters ${m.first} to ${m.last}, comes after a branch. Generated from the course data.`)}</desc>` +
    `<defs><marker id="${id}-ah" class="fig-arrowhead" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z"/></marker></defs>${parts.join('')}</svg>`;
  return { svg };
}

/**
 * A figure taller than 1.6 times its width (a 300-unit viewBox over about 480 units) gets fig-tall:
 * no height cap, a width cap instead, so its 11-unit text is never shrunk (DECISIONS/open-23-figure-height).
 */
export function tallClass(svg) {
  const m = /viewBox="\s*[-\d.]+[\s,]+[-\d.]+[\s,]+([\d.]+)[\s,]+([\d.]+)\s*"/.exec(String(svg));
  return m && Number(m[2]) > 1.6 * Number(m[1]) ? ' fig-tall' : '';
}

/**
 * A terminal window, for the "Your computer" page (Phase 5: a beginner meets the terminal there
 * before lesson 00-05). A title bar names the program; each line is a prompt, in muted text, and
 * what the reader types. Nothing Lean prints is drawn, so no figure here carries course output.
 * spec: { title, desc, lines: [{ prompt, text }] }
 */
export function terminalSvg({ title, desc, lines }, { id = 'term' } = {}) {
  const WIDTH = 360, BAR = 26, LH = 18, PADX = 12;
  const cols = Math.floor((WIDTH - 2 * PADX) / CH);
  const height = BAR + 12 + lines.length * LH + 8;
  const rows = lines.map((l, k) => {
    const y = BAR + 22 + k * LH;
    const prompt = clip(String(l.prompt || ''), cols);
    const rest = clip(String(l.text || ''), Math.max(4, cols - prompt.length));
    return `<text class="fig-goal" x="${PADX}" y="${y}"><tspan class="fig-muted">${escapeHtml(prompt)}</tspan>${escapeHtml(rest)}</text>`;
  }).join('');
  return `<svg class="fig fig-term" viewBox="0 0 ${WIDTH} ${height}" role="img" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">${escapeHtml(title)}</title><desc id="${id}-d">${escapeHtml(desc)}</desc>` +
    `<g class="fig-card"><rect x="1" y="1" width="${WIDTH - 2}" height="${height - 2}" rx="8"/><rect x="1" y="1" width="${WIDTH - 2}" height="${BAR}" rx="8"/></g>` +
    `<text class="fig-label" x="${PADX}" y="${BAR - 8}">${escapeHtml(clip(title, cols))}</text>${rows}</svg>`;
}
