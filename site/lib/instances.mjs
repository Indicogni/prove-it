// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The instance-search tree (figure grammar of I34; DECISIONS/open-02-generated-instance-tree),
// generated from Lean's own trace. A demo pins the trace with `#guard_msgs` above
//   set_option trace.Meta.synthInstance true in
//   #synth <goal>
// so the text is Lean's output, checked by Lean on every build. This file only reads it:
//   pinnedTraces(src)          -> [{ goal, trace: [line], line }]  the pinned synthInstance traces
//   parseTrace(lines)          -> { root, problems }               goals, the instances tried, the leaves
//   instanceTreeSvg(tree, o)   -> { svg, text }                    an indented tree that fits a phone

import { escapeHtml } from './lean-highlight.mjs';

/** Every `#guard_msgs`-pinned synthInstance trace of a Lean file, in file order. */
export function pinnedTraces(src) {
  const lines = String(src).replace(/\r\n?/g, '\n').split('\n');
  const out = [];
  for (let k = 0; k < lines.length; k++) {
    if (!/^\s*set_option\s+trace\.Meta\.synthInstance\s+true\s+in\s*$/.test(lines[k])) continue;
    const synth = /^\s*#synth\s+(.+?)\s*$/.exec(lines[k + 1] || '');
    if (!synth || !/^\s*#guard_msgs\b/.test(lines[k - 1] || '')) continue;
    // The doc comment that ends right above `#guard_msgs` holds the expected messages.
    let e = k - 2;
    if (!/-\/\s*$/.test(lines[e] || '')) continue;
    let a = e;
    while (a > 0 && !/^\s*\/--/.test(lines[a])) a--;
    const body = lines.slice(a, e + 1).join('\n').replace(/^\s*\/--\s*/, '').replace(/\s*-\/\s*$/, '');
    const t = body.split(/\n---\n/).find((part) => /^trace: \[Meta\.synthInstance\]/.test(part));
    if (t) out.push({ goal: synth[1], trace: t.replace(/^trace: /, '').split('\n'), line: k + 2 });
  }
  return out;
}

/**
 * Read a trace into a tree: a node per goal (shared by its text, as Lean's tabled search shares
 * it), an edge per instance applied to it, each edge with the subgoals it opened. A leaf is
 * "no instances" or found by an answer.
 */
export function parseTrace(lines) {
  const problems = [];
  // Join wrapped lines: a continuation is deeper and does not start with a trace class.
  const rows = [];
  for (const raw of lines) {
    const m = /^(\s*)(\[Meta\.synthInstance(?:\.([a-zA-Z]+))?\])\s*(.*)$/.exec(raw);
    if (m) rows.push({ depth: m[1].length / 2, cls: m[3] || '', text: m[4].replace(/^[✅❌]️?\s*/u, ''), ok: !/❌/u.test(m[4].slice(0, 3)) });
    else if (rows.length && raw.trim()) rows[rows.length - 1].text += ` ${raw.trim()}`;
  }
  if (!rows.length) return { root: null, problems: ['the trace has no [Meta.synthInstance] lines'] };
  const goals = new Map();
  const node = (text) => { if (!goals.has(text)) goals.set(text, { text, applies: [], status: 'open' }); return goals.get(text); };
  const root = node(rows[0].text);
  root.status = rows[0].ok ? 'found' : 'failed';
  let apply = null; // the instance being tried, whose subgoals the next lines open
  for (const r of rows.slice(1)) {
    let m;
    if (r.cls === 'apply' && (m = /^apply\s+@?(\S+)\s+to\s+(.+)$/.exec(r.text))) {
      apply = { inst: m[1], subs: [], ok: true };
      node(m[2]).applies.push(apply);
    } else if (r.cls === '' && (m = /^new goal\s+(.+)$/.exec(r.text))) {
      const g = node(m[1]);
      if (apply && g !== root && !apply.subs.includes(g)) apply.subs.push(g);
    } else if (r.cls === '' && (m = /^no instances for\s+(.+)$/.exec(r.text))) {
      const g = node(m[1]);
      g.status = 'none';
      if (apply && !apply.subs.includes(g)) apply.subs.push(g);
    } else if (r.cls === 'answer') {
      const g = node(r.text);
      g.status = 'found';
    } else if (r.cls === 'resume' && (m = /^propagating\s+.+?\s+to subgoal\s+(.+?)\s+of\s+(.+)$/.exec(r.text))) {
      const p = node(m[2]);
      const a = p.applies[p.applies.length - 1];
      const g = node(m[1]);
      if (a && !a.subs.includes(g)) a.subs.push(g);
      apply = a || apply;
    } else if (r.cls === '' && (m = /^result\s+(.+)$/.exec(r.text))) {
      root.status = m[1] === '<not-available>' ? 'failed' : 'found';
      root.result = m[1] === '<not-available>' ? null : m[1];
    }
  }
  // An instance worked when every subgoal it opened was found.
  for (const g of goals.values()) for (const a of g.applies) a.ok = a.subs.every((s) => s.status === 'found');
  if (!root.applies.length) problems.push(`no instance was tried for ${root.text}`);
  return { root, problems };
}

const CH = 6.6;
const wrap = (text, per) => {
  const out = [];
  let cur = '';
  for (const w of String(text).split(' ')) {
    if (cur && cur.length + 1 + w.length > per) { out.push(cur); cur = w; } else cur = cur ? `${cur} ${w}` : w;
  }
  if (cur) out.push(cur);
  return out;
};

/** The tree as an indented SVG (one row per goal, edges labelled with the instance) and a text list. */
export function instanceTreeSvg(tree, { id = 'inst', title } = {}) {
  const W = 360, IND = 16, LINE = 14;
  const parts = [];
  let y = 10;
  const seen = [];
  const goalMark = (g) => (g.status === 'found' ? ['fig-closed', '✓ found'] : g.status === 'none' ? ['fig-failed', '✗ no instances'] : g.status === 'failed' ? ['fig-failed', '✗ not found'] : ['fig-muted', '']);
  const drawGoal = (g, d) => {
    const x = 8 + d * IND, w = W - 8 - x;
    const ls = wrap(g.text, Math.floor((w - 16) / CH));
    const h = 14 + ls.length * LINE;
    const [mcls, mtext] = goalMark(g);
    const cls = g.status === 'found' ? ' closed' : g.status === 'open' ? '' : ' failed';
    parts.push(`<g class="fig-card${cls}"><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6"/><text class="fig-goal" x="${x + 8}" y="${y + 17}">${ls.map((l, k) => (k ? `<tspan x="${x + 8}" dy="${LINE}">${escapeHtml(l)}</tspan>` : escapeHtml(l))).join('')}</text></g>`);
    y += h + 13;
    if (mtext) { parts.push(`<text class="${mcls}" x="${x + 8}" y="${y - 2}">${mtext}${g === tree.root && g.result ? `: ${escapeHtml(g.result)}` : ''}</text>`); y += 8; }
    if (seen.includes(g)) return; // a goal Lean already searched: drawn once in full
    seen.push(g);
    for (const a of g.applies) {
      y += 6;
      parts.push(`<text class="fig-label" x="${x + IND}" y="${y + 6}">apply ${escapeHtml(a.inst)}</text><text class="${a.ok ? 'fig-closed' : 'fig-failed'}" x="${W - 10}" y="${y + 6}" text-anchor="end">${a.ok ? '✓' : '✗'}</text>`);
      y += 16;
      for (const s of a.subs) drawGoal(s, d + 2);
      if (!a.subs.length) { parts.push(`<text class="fig-muted" x="${x + 2 * IND}" y="${y + 4}">no smaller goal</text>`); y += 18; }
    }
  };
  drawGoal(tree.root, 0);
  const H = y + 6;
  const t = title || `How Lean looked for ${tree.root.text}`;
  const desc = `${tree.root.status === 'found' ? 'Found' : 'Not found'}. Each card is a goal; each "apply" is an instance Lean tried, with the smaller goals it opened. Generated from Lean's trace.`;
  const svg = `<svg class="fig inst-tree" viewBox="0 0 ${W} ${H}" role="img" aria-labelledby="${id}-t ${id}-d" focusable="false"><title id="${id}-t">${escapeHtml(t)}</title><desc id="${id}-d">${escapeHtml(desc)}</desc>${parts.join('')}</svg>`;
  const done = new Set();
  const li = (g) => {
    const mark = goalMark(g)[1];
    const again = done.has(g);
    done.add(g);
    return `<li><code>${escapeHtml(g.text)}</code>${mark ? ` <span class="${g.status === 'found' ? 'ok' : 'bad'}">${mark.replace(/^[✓✗] /, '')}</span>` : ''}` +
      (again || !g.applies.length ? '' : `<ul>${g.applies.map((a) => `<li>apply <code>${escapeHtml(a.inst)}</code> <span class="${a.ok ? 'ok' : 'bad'}">${a.ok ? 'works' : 'fails'}</span>${a.subs.length ? `<ul>${a.subs.map(li).join('')}</ul>` : ''}</li>`).join('')}</ul>`) + '</li>';
  };
  return { svg, text: `<ul class="tree-text">${li(tree.root)}</ul>` };
}
