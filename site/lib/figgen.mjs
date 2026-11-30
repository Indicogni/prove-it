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

const W = 190, H = 46, GX = 26, GY = 66, PAD = 12;
const CH = 6.6; // average advance of an 11 px mono glyph
const clip = (s, n) => (s.length > n ? s.slice(0, n - 1) + '…' : s);

/** Build the tree of goals: a node per goal, an edge per tactic that turned one goal into others. */
export function goalTree(decl) {
  const nodes = new Map();
  const node = (g) => {
    if (!nodes.has(g.mvar)) nodes.set(g.mvar, { id: g.mvar, goal: g, kids: [], via: null, closedBy: null, failedBy: null });
    return nodes.get(g.mvar);
  };
  let root = null;
  for (const s of decl.steps) {
    const g = s.before[0];
    if (!g) continue;
    const n = node(g);
    if (!root) root = n;
    if (s.failed) { n.failedBy = s.tactic; continue; }
    const born = s.after.filter((x) => s.new.includes(x.mvar));
    for (const b of born) {
      if (b.mvar === n.id) continue;
      const c = node(b);
      if (!c.via) { c.via = s; n.kids.push(c); }
    }
    if (!born.length && s.closed.includes(g.mvar)) n.closedBy = s;
  }
  return root;
}

/** Layered layout: leaves left to right, parents centred over their children. */
function layout(root) {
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

/** The Goal Tree as an inline SVG plus a nested-list text alternative. */
export function goalTreeSvg(decl, { id = 'tree', title } = {}) {
  const root = goalTree(decl);
  if (!root) return { svg: '', text: '', problems: ['no steps with goals'] };
  const { leaves, depth } = layout(root);
  const width = PAD * 2 + leaves * W + (leaves - 1) * GX;
  const extra = 22; // room for the "closed" mark under a leaf
  const height = PAD * 2 + (depth + 1) * H + depth * GY + extra;
  const px = (n) => PAD + n.x * (W + GX);
  const py = (n) => PAD + n.d * (H + GY);
  const parts = [];
  const tag = (step, x, y) => (step.label ? `<text class="fig-tag fig-${step.label}" x="${x}" y="${y}" text-anchor="middle">${step.label === 'safe' ? '● SAFE' : '◆ CHOICE'}</text>` : '');
  const walk = (n) => {
    // One tactic that opens several goals is labelled once, under the goal it acted on.
    const split = n.kids.length > 1;
    if (split) {
      const x = px(n) + W / 2, y = py(n) + H;
      parts.push(`<text class="fig-label" x="${x}" y="${y + 14}" text-anchor="middle">${escapeHtml(clip(n.kids[0].via.tactic.split('\n')[0], 30))}</text>${tag(n.kids[0].via, x, y + 27)}`);
    }
    for (const k of n.kids) {
      const x1 = px(n) + W / 2, y1 = py(n) + H + (split ? 32 : 0), x2 = px(k) + W / 2, y2 = py(k);
      const my = (y1 + y2) / 2;
      parts.push(`<path class="fig-arrow" d="M${x1} ${y1} C${x1} ${my} ${x2} ${my} ${x2} ${y2 - 4}" marker-end="url(#ah)"/>`);
      if (!split) {
        const lx = (x1 + x2) / 2, ly = my - 4;
        parts.push(`<text class="fig-label" x="${lx}" y="${ly}" text-anchor="middle">${escapeHtml(clip(k.via.tactic.split('\n')[0], 24))}</text>${tag(k.via, lx, ly + 13)}`);
      }
      walk(k);
    }
    const x = px(n), y = py(n);
    const tcase = n.goal.case ? `case ${n.goal.case}` : '';
    const tgt = clip(`⊢ ${n.goal.target}`, Math.floor((W - 16) / CH));
    const cls = n.closedBy ? ' closed' : n.failedBy ? ' failed' : '';
    parts.push(`<g class="fig-card${cls}"><title>${escapeHtml(n.goal.text)}</title><rect x="${x}" y="${y}" width="${W}" height="${H}" rx="6"/>` +
      (tcase ? `<text class="fig-muted" x="${x + 8}" y="${y + 15}">${escapeHtml(tcase)}</text>` : '') +
      `<text class="fig-goal" x="${x + 8}" y="${y + (tcase ? 34 : 28)}">${escapeHtml(tgt)}</text></g>`);
    if (n.closedBy) parts.push(`<text class="fig-closed" x="${x + W / 2}" y="${y + H + 16}" text-anchor="middle">✓ closed by ${escapeHtml(clip(n.closedBy.tactic.split('\n')[0], 18))}</text>`);
    if (n.failedBy) parts.push(`<text class="fig-failed" x="${x + W / 2}" y="${y + H + 16}" text-anchor="middle">✗ failed: ${escapeHtml(clip(n.failedBy.split('\n')[0], 18))}</text>`);
  };
  walk(root);
  const count = (n) => 1 + n.kids.reduce((a, k) => a + count(k), 0);
  const closed = (n) => (n.closedBy ? 1 : 0) + n.kids.reduce((a, k) => a + closed(k), 0);
  const t = title || `Goal tree of ${decl.decl}`;
  const desc = `${count(root)} goals; ${closed(root)} closed. Each arrow is one tactic; it turns the goal above it into the goals below it.`;
  const svg = `<svg class="fig goal-tree" viewBox="0 0 ${width} ${height}" role="img" aria-labelledby="${id}-t ${id}-d" focusable="false">` +
    `<title id="${id}-t">${escapeHtml(t)}</title><desc id="${id}-d">${escapeHtml(desc)}</desc>` +
    `<defs><marker id="ah" class="fig-arrowhead" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z"/></marker></defs>` +
    parts.join('') + '</svg>';
  const li = (n) => `<li><code>${escapeHtml(`⊢ ${n.goal.target}`)}</code>${n.goal.case ? ` <span class="muted">(case ${escapeHtml(n.goal.case)})</span>` : ''}` +
    `${n.closedBy ? ` <span class="ok">closed by <code>${escapeHtml(n.closedBy.tactic.split('\n')[0])}</code></span>` : ''}` +
    `${n.kids.length ? `<ul>${n.kids.map((k) => `<li>after <code>${escapeHtml(k.via.tactic.split('\n')[0])}</code>:<ul>${li(k)}</ul></li>`).join('')}</ul>` : ''}</li>`;
  return { svg: svg.replace(/id="ah"/, `id="${id}-ah"`).replace(/url\(#ah\)/g, `url(#${id}-ah)`), text: `<ul class="tree-text">${li(root)}</ul>`, problems: [] };
}
