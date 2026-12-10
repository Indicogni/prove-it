// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Shared lab runtime (ported from the TLA+ course; budget 30 KB gzipped).
//  - lazy-loads each lab's JSON with IntersectionObserver
//  - mounts the lab module (assets/labs/<id>.js, export mount(figure, data, api))
//  - gives modules one API: DOM builder, Infoview goal rendering with spoken readings, live
//    status, keyboard helpers, reduced-motion flag
// Content is written with textContent only. No eval, no inline styles, no innerHTML.

import { UNICODE, readingAt } from './lean-highlight.js';

const BASE = '/learn/prove-it/';
const reduced = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const narrow = () => window.matchMedia('(max-width: 760px)').matches;

export function h(tag, props = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === false || v === null || v === undefined) continue;
    if (k === 'class') el.className = v;
    else if (k === 'text') el.textContent = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const c of kids.flat()) if (c !== null && c !== undefined && c !== false) el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  return el;
}

export function announce(fig, msg) {
  const s = fig.querySelector('.lab-status');
  if (s) s.textContent = msg;
}

const GLYPH = new Map(UNICODE.map(([g, ab, say]) => [g, { ab, say }]));
const GLYPH_RX = new RegExp(`(${[...GLYPH.keys()].sort((a, b) => b.length - a.length).map((g) => g.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|')})`, 'u');

/**
 * Text as DOM nodes, every known glyph with its spoken reading and input hint (§10.3). Labs show
 * Lean text, so `·` and `←` are read as code, by context (lean-highlight readingAt).
 */
export function glyphs(text) {
  const f = document.createDocumentFragment();
  const s = String(text);
  let at = 0;
  for (const part of s.split(GLYPH_RX)) {
    if (!part) continue;
    const g = GLYPH.get(part);
    const i = at;
    at += part.length;
    if (!g) { f.append(document.createTextNode(part)); continue; }
    // A glyph read by context may be read as nothing (the bar of a match arm, a name like h''): plain text.
    const say = readingAt(s, i, true);
    if (say === null) { f.append(document.createTextNode(part)); continue; }
    f.append(h('span', { class: part === '∣' ? 'u u-mid' : 'u' }, h('span', { 'aria-hidden': 'true', text: part }), h('span', { class: 'vh', text: ` ${say} ` }), h('span', { class: 'ih', 'aria-hidden': 'true', text: g.ab })));
  }
  return f;
}

export const EXPLAIN = {
  dagger: 'A name with ✝ was made up by Lean. You cannot type it; name it yourself with intro, rename_i or next.',
  case: 'The case tag says which branch this goal came from. Use case or next to work on it by name.',
  hole: '?_ is a hole: a part of the term still to be filled, shown as a new goal.',
};

/** One goal card from its exact Lean text (the same markup as site/lib/goal.mjs). */
export function goalCard(g, main) {
  const pre = h('pre', { class: 'iv-text', tabindex: '0' });
  let inTarget = false;
  let lastCls = 'iv-l';
  String(g.text).split('\n').forEach((line, k) => {
    let cls = 'iv-l';
    const span = h('span');
    if (k) pre.append('\n'); // between lines, as goal.mjs writes it, so lines can wrap as blocks
    if (/^case\s/.test(line) && !inTarget) { cls += ' iv-case'; span.append(h('span', { title: EXPLAIN.case }, glyphs(line))); } else if (/^⊢/.test(line) || inTarget) { inTarget = true; cls += ' iv-tgt'; span.append(marked(line)); } else if (/^\s/.test(line) && k) { cls = lastCls; span.append(marked(line)); } else {
      const m = /^(.*?)( : )([\s\S]*)$/.exec(line);
      if (m) { if (/^inst/.test(m[1])) cls += ' iv-inst'; span.append(h('span', { class: 'iv-hn' }, marked(m[1])), m[2], marked(m[3])); } else span.append(marked(line));
    }
    span.className = cls;
    lastCls = cls;
    pre.append(span);
  });
  return h('li', { class: `iv-goal${main ? ' main' : ''}` }, pre);
}

function marked(text) {
  const f = document.createDocumentFragment();
  for (const part of String(text).split(/([\p{L}\p{N}_']+✝[\p{N}]*|\?_)/u)) {
    if (!part) continue;
    if (part === '?_') f.append(h('span', { class: 'iv-hole', title: EXPLAIN.hole }, '?_'));
    else if (/✝/.test(part)) f.append(h('span', { class: 'iv-dag', title: EXPLAIN.dagger }, glyphs(part)));
    else f.append(glyphs(part));
  }
  return f;
}

/** A goal list: count badge, then cards; empty means "No goals · closed". */
// `label` is text, or a list of text and nodes (a Lean name in <code> keeps its case under .lbl).
export function goalList(goals, label = 'Goals') {
  if (!goals.length) return h('div', { class: 'iv iv-empty' }, h('p', { class: 'iv-none' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '✓' }), ' No goals ', h('span', { class: 'muted', text: '· closed' })));
  return h('div', { class: 'iv' }, h('p', { class: 'iv-count' }, h('span', { class: 'lbl' }, label), ' ', h('span', { class: 'badge count', text: goals.length === 1 ? '1 goal' : `${goals.length} goals` })),
    h('ol', { class: 'iv-goals' }, goals.map((g, k) => goalCard(g, k === 0))));
}

export function badge(label) {
  if (label !== 'safe' && label !== 'choice') return null;
  return h('span', { class: `badge ${label}`, title: label === 'safe' ? 'SAFE: this kind of move never loses a provable goal.' : 'CHOICE: this kind of move can lose a provable goal if chosen badly.' },
    h('span', { class: 'shape', 'aria-hidden': 'true' }), label === 'safe' ? 'SAFE' : 'CHOICE');
}

export function messages(msgs) {
  if (!msgs || !msgs.length) return null;
  return h('div', { class: 'msgs' }, msgs.map((m) => h('div', { class: `msg sev-${m.severity}` },
    h('p', { class: 'lbl' }, h('span', { class: 'g', 'aria-hidden': 'true', text: m.severity === 'error' ? '✗' : m.severity === 'warning' ? '!' : 'i' }), ` ${m.severity}`),
    h('pre', { tabindex: '0' }, glyphs(noEmoji(m.text))))));
}

// Emoji Lean prints (hint's report, synthInstance traces) read as words, as in lean-highlight emojiWords.
const noEmoji = (t) => String(t).replace(/\u{1F389}\u{FE0F}?/gu, '[closed]').replace(/\u{2705}\u{FE0F}?/gu, '[ok]').replace(/\u{274C}\u{FE0F}?/gu, '[failed]');

/** True when a key press on `t` types text, so "/" and arrows must reach the field. */
export function typing(t) {
  if (!t || !t.tagName) return false;
  if (t.isContentEditable || t.tagName === 'TEXTAREA' || t.tagName === 'SELECT') return true;
  return t.tagName === 'INPUT' && !/^(checkbox|radio|button|submit|reset|range|file|color|image)$/i.test(t.type || 'text');
}

export const api = { h, glyphs, goalCard, goalList, badge, messages, announce, typing, reduced, narrow, BASE, EXPLAIN };

async function load(fig) {
  if (fig.dataset.loaded) return;
  fig.dataset.loaded = '1';
  const src = fig.dataset.src || '';
  const mod = fig.dataset.module || '';
  if (!src.startsWith(BASE) || !mod.startsWith(BASE)) { fig.classList.add('lab-failed'); return; }
  try {
    const r = await fetch(src, { credentials: 'same-origin' });
    if (!r.ok) throw new Error(String(r.status));
    const data = await r.json();
    const m = await import(mod);
    // A lab above the viewport that changes height on mount must not move what the reader sees.
    // Browsers with scroll anchoring do this themselves; elsewhere, scroll by the difference.
    const before = fig.getBoundingClientRect();
    m.mount(fig, data, api);
    // Some labs grow their live view inside the static one: it is no longer a scrolling region.
    const st = fig.querySelector('.lab-static[aria-label$="static view"]');
    if (st) for (const a of ['role', 'aria-label', 'tabindex']) st.removeAttribute(a);
    fig.classList.add('mounted');
    const anchored = window.CSS && CSS.supports && CSS.supports('overflow-anchor', 'auto');
    if (!anchored && before.bottom <= 0) window.scrollBy(0, fig.getBoundingClientRect().height - before.height);
  } catch {
    fig.classList.add('lab-failed');
    announce(fig, 'The interactive view could not load. The static view is still here.');
    fig.querySelector('.lab-status')?.classList.add('shown');
  }
}

export function init() {
  const figs = [...document.querySelectorAll('.lab[data-src]')];
  if (!('IntersectionObserver' in window)) { figs.forEach(load); return; }
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) { io.unobserve(e.target); load(e.target); }
  }, { rootMargin: '300px 0px' });
  figs.forEach((f) => io.observe(f));
}
