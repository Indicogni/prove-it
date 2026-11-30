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
  if (!/\srole="img"/.test(root[0])) p.push('the <svg> element needs role="img"');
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

function grow(decl, node, stepBase = 0) {
  let root = null;
  decl.steps.forEach((s, k) => {
    const g = s.before[0];
    if (!g) return;
    const n = node(g);
    if (!root) root = n;
    if (s.failed) { n.failedBy = s.tactic; n.failedAt = stepBase + k + 1; return; }
    const born = s.after.filter((x) => s.new.includes(x.mvar));
    for (const b of born) {
      if (b.mvar === n.id) continue;
      const c = node(b);
      if (!c.via) { c.via = s; c.born = stepBase + k + 1; c.delta = hypDelta(g, b); n.kids.push(c); }
    }
    if (!born.length && s.closed.includes(g.mvar)) { n.closedBy = s; n.closedAt = stepBase + k + 1; n.sorry = /^sorry\b/.test(s.tactic.trim()); }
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
  const root = grow(decl, (g) => node(g));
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
    const sub = new Map();
    const dnode = (g) => { const n = node(g, `d${j}:`); sub.set(n.id, n); return n; };
    grow({ steps: d.decl.steps.slice(k) }, dnode, 0);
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

function cardSvg(n, x, y, w, h, { hasDelta }) {
  const tcase = n.goal.case ? `case ${n.goal.case}` : '';
  const per = Math.floor((w - 16) / CH);
  const tgt = clip(`⊢ ${n.goal.target}`, per);
  const cls = n.dead ? ' failed dead' : n.sorry ? ' failed' : n.closedBy ? ' closed' : n.failedBy ? ' failed' : '';
  const delta = deltaText(n.delta);
  let ty = y + (tcase ? 15 : 0);
  const rows = [];
  if (tcase) rows.push(`<text class="fig-muted" x="${x + 8}" y="${ty}">${escapeHtml(clip(tcase, per))}</text>`);
  ty += tcase ? 18 : 27;
  rows.push(`<text class="fig-goal" x="${x + 8}" y="${ty}">${escapeHtml(tgt)}</text>`);
  if (hasDelta && delta) rows.push(`<text class="fig-delta" x="${x + 8}" y="${ty + 16}">${escapeHtml(clip(delta, per))}</text>`);
  const born = ` data-node="${escapeHtml(n.id)}" data-born="${n.born}"`;
  return `<g class="fig-card${cls}"${born}><title>${escapeHtml(n.goal.text)}${delta ? `\n(${escapeHtml(delta)})` : ''}${n.dead ? '\n(dead end: a wrong choice)' : ''}</title><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6"/>${rows.join('')}</g>`;
}

function endMark(n, x, y) {
  const at = ` data-born="${n.closedAt ?? n.failedAt ?? n.born}"`;
  if (n.dead && (n.sorry || !n.kids.length)) return `<text class="fig-failed"${at} x="${x}" y="${y}" text-anchor="middle">✗ dead end${n.sorry ? ': sorry' : ''}</text>`;
  if (n.sorry) return `<text class="fig-failed"${at} x="${x}" y="${y}" text-anchor="middle">✗ sorry: not proved</text>`;
  if (n.closedBy) return `<text class="fig-closed"${at} x="${x}" y="${y}" text-anchor="middle">✓ closed by ${escapeHtml(clip(first(n.closedBy.tactic), 18))}</text>`;
  if (n.failedBy) return `<text class="fig-failed"${at} x="${x}" y="${y}" text-anchor="middle">✗ failed: ${escapeHtml(clip(first(n.failedBy), 18))}</text>`;
  return '';
}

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
  const H = hasDelta ? 62 : 46;
  const parts = [];
  const lab = (via, x, y, anchor, born, dashed) => `<text class="fig-label" data-born="${born}" x="${x}" y="${y}" text-anchor="${anchor}">${escapeHtml(clip(first(via.tactic), 26))}</text>` +
    (via.label ? `<text class="fig-tag fig-${via.label}" data-born="${born}" x="${x}" y="${y + 13}" text-anchor="${anchor}">${tagFor(via)}</text>` : '') + (dashed ? '' : '');
  let width, height;
  if (layout === 'indented') {
    const IND = 18, WI = 236, LBL = 30, END = 18;
    let y = PAD;
    let maxD = 0;
    const place = (n, d, viaShown) => {
      maxD = Math.max(maxD, d);
      n.d = d;
      if (n.via && viaShown) y += LBL;
      n.y = y;
      y += H + (n.closedBy || n.failedBy || n.sorry || (n.dead && !n.kids.length) ? END : 0) + 10;
      for (const g of groupsOf(n)) g.kids.forEach((k, i) => place(k, d + 1, i === 0));
    };
    place(root, 0, false);
    width = PAD * 2 + maxD * IND + WI;
    height = y + PAD;
    const px = (n) => PAD + n.d * IND;
    const draw = (n) => {
      for (const g of groupsOf(n)) {
        g.kids.forEach((k, i) => {
          const x1 = px(n) + 8, x2 = px(k);
          const y2 = k.y + H / 2;
          parts.push(`<path class="fig-arrow${k.dead ? ' dead' : ''}" data-born="${k.born}" d="M${x1} ${n.y + H} V${y2} H${x2 - 3}" marker-end="url(#ah)"/>`);
          if (i === 0) parts.push(lab(g.via, px(k), k.y - LBL + 11, 'start', k.born));
          draw(k);
        });
      }
      parts.push(cardSvg(n, px(n), n.y, WI, H, { hasDelta }));
      const mark = endMark(n, px(n) + WI / 2, n.y + H + 13);
      if (mark) parts.push(mark);
    };
    draw(root);
  } else {
    const { leaves, depth } = layered(root);
    width = PAD * 2 + leaves * W + (leaves - 1) * GX;
    height = PAD * 2 + (depth + 1) * H + depth * GY + 22;
    const px = (n) => PAD + n.x * (W + GX);
    const py = (n) => PAD + n.d * (H + GY);
    const draw = (n) => {
      const gs = groupsOf(n);
      for (const g of gs) {
        // One tactic that opens several goals is labelled once, under the goal it acted on.
        const split = g.kids.length > 1;
        const x = px(n) + W / 2, y = py(n) + H;
        if (split) parts.push(lab(g.via, x, y + 14, 'middle', g.kids[0].born));
        for (const k of g.kids) {
          const x1 = x, y1 = y + (split ? 32 : 0), x2 = px(k) + W / 2, y2 = py(k);
          const my = (y1 + y2) / 2;
          parts.push(`<path class="fig-arrow${k.dead ? ' dead' : ''}" data-born="${k.born}" d="M${x1} ${y1} C${x1} ${my} ${x2} ${my} ${x2} ${y2 - 4}" marker-end="url(#ah)"/>`);
          if (!split) parts.push(lab(k.via, (x1 + x2) / 2, my - 4, 'middle', k.born));
          draw(k);
        }
      }
      parts.push(cardSvg(n, px(n), py(n), W, H, { hasDelta }));
      const mark = endMark(n, px(n) + W / 2, py(n) + H + 16);
      if (mark) parts.push(mark);
    };
    draw(root);
  }
  const closed = all.filter((n) => n.closedBy && !n.sorry && !n.dead).length;
  const deadN = all.filter((n) => n.dead).length;
  const t = title || `Goal tree of ${decl.decl}`;
  const desc = `${all.length - deadN} goals; ${closed} closed${deadN ? `; a wrong choice adds ${deadN} goal${deadN === 1 ? '' : 's'} that end${deadN === 1 ? 's' : ''} in a dead end` : ''}. Each arrow is one tactic; it turns the goal above it into the goals below it.${hasDelta ? ' The small line on a card lists the hypotheses the step added (+) or removed (−).' : ''}`;
  const svg = `<svg class="fig goal-tree ${layout}" viewBox="0 0 ${width} ${height}" role="img" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">${escapeHtml(t)}</title><desc id="${id}-d">${escapeHtml(desc)}</desc>` +
    `<defs><marker id="${id}-ah" class="fig-arrowhead" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z"/></marker></defs>` +
    parts.join('').replace(/url\(#ah\)/g, `url(#${id}-ah)`) + '</svg>';
  const li = (n) => `<li${n.dead ? ' class="dead"' : ''}><code>${escapeHtml(`⊢ ${n.goal.target}`)}</code>${n.goal.case ? ` <span class="muted">(case ${escapeHtml(n.goal.case)})</span>` : ''}` +
    `${deltaText(n.delta) ? ` <span class="muted">${escapeHtml(deltaText(n.delta))}</span>` : ''}` +
    `${n.dead && (n.sorry || !n.kids.length) ? ' <span class="bad">dead end: a wrong choice</span>' : n.sorry ? ' <span class="bad">left as sorry</span>' : n.closedBy ? ` <span class="ok">closed by <code>${escapeHtml(first(n.closedBy.tactic))}</code></span>` : ''}` +
    `${n.kids.length ? `<ul>${n.kids.map((k) => `<li>${k.dead ? 'a wrong choice, ' : ''}after <code>${escapeHtml(first(k.via.tactic))}</code>${k.via.label ? ` (${k.via.label === 'safe' ? 'SAFE' : 'CHOICE'})` : ''}:<ul>${li(k)}</ul></li>`).join('')}</ul>` : ''}</li>`;
  return { svg, text: `<ul class="tree-text">${li(root)}</ul>`, problems, nodes: all };
}
