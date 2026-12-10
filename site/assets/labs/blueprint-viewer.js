// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Blueprint Viewer (AUTHORING §10.5, Tier A): the declarations of one development as a graph, one
// stage at a time (generated/deps/<key>.json, written by `./prove dev labs`). The build draws every
// stage as layers of cards; the lab shows one stage, steps through the stages with their sorry
// counts, draws the uses as arrows on a wide screen, and marks what a chosen card uses, what uses it
// and, for a blocked card, the sorry it waits for.

import { links, blockedBy, shortName } from './blueprint.js';

const SVG = 'http://www.w3.org/2000/svg';

export function mount(fig, data, api) {
  const { h, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const stages = [...stat.querySelectorAll('.bp-stage')];
  if (stages.length !== data.stages.length) return;
  let cur = 0;
  let chosen = null;

  const prevB = h('button', { type: 'button', class: 'btn', text: '← Earlier stage' });
  const nextB = h('button', { type: 'button', class: 'btn', text: 'Later stage →' });
  // each stage's own heading says "Stage k of n"; the controls add no second counter (Mastery review)
  const trend = h('p', { class: 'bp-trend muted small' });
  const panel = h('div', { class: 'bp-panel', 'aria-live': 'polite' });
  const ctl = h('div', { class: 'lab-ctl' }, prevB, nextB);
  stat.prepend(ctl, trend);
  stat.append(panel);
  stat.classList.add('bp-live');

  // Arrows from a card to each card it uses, drawn behind the cards; only when the layers sit side
  // by side (on a phone the cards stack and the "uses" line says the same).
  function arrows() {
    const box = stages[cur];
    box.querySelector('svg.bp-edges')?.remove();
    if (api.narrow()) return;
    const st = data.stages[cur];
    const { uses } = links(st);
    const at = new Map([...box.querySelectorAll('.bp-node')].map((n) => [n.dataset.name, n]));
    const r0 = box.getBoundingClientRect();
    const svg = document.createElementNS(SVG, 'svg');
    svg.setAttribute('class', 'bp-edges');
    svg.setAttribute('aria-hidden', 'true');
    svg.setAttribute('width', String(Math.round(r0.width)));
    svg.setAttribute('height', String(Math.round(r0.height)));
    for (const [from, tos] of uses) {
      const a = at.get(from)?.getBoundingClientRect();
      for (const to of tos) {
        const b = at.get(to)?.getBoundingClientRect();
        if (!a || !b || b.top < a.bottom) continue;
        const line = document.createElementNS(SVG, 'line');
        line.setAttribute('x1', String(a.left + a.width / 2 - r0.left));
        line.setAttribute('y1', String(a.bottom - r0.top));
        line.setAttribute('x2', String(b.left + b.width / 2 - r0.left));
        line.setAttribute('y2', String(b.top - r0.top));
        line.setAttribute('class', `bp-edge${chosen && (from === chosen || to === chosen) ? ' on' : ''}`);
        svg.append(line);
      }
    }
    box.prepend(svg);
  }

  function mark() {
    const st = data.stages[cur];
    const { uses, usedBy } = links(st);
    const waits = chosen && st.nodes.find((n) => n.name === chosen)?.status === 'blocked' ? blockedBy(st, chosen) : [];
    for (const n of stages[cur].querySelectorAll('.bp-node')) {
      const name = n.dataset.name;
      n.classList.toggle('chosen', name === chosen);
      n.classList.toggle('is-use', !!chosen && uses.get(chosen)?.has(name));
      n.classList.toggle('is-user', !!chosen && usedBy.get(chosen)?.has(name));
      n.classList.toggle('is-wait', waits.includes(name));
      n.setAttribute('aria-pressed', String(name === chosen));
    }
    if (!chosen) { panel.replaceChildren(h('p', { class: 'muted small', text: 'Choose a card to see what it uses and what uses it.' })); return; }
    const list = (xs) => (xs.length ? xs.flatMap((x, k) => [k ? ', ' : '', h('code', { text: shortName(x) })]) : ['nothing in this file']);
    const node = st.nodes.find((n) => n.name === chosen);
    // A name this stage does not hold (a card of a hidden stage, picked by script): nothing is chosen.
    if (!node) { chosen = null; mark(); return; }
    panel.replaceChildren(h('p', {}, h('code', { text: chosen }), `: ${node.status}.`),
      h('p', {}, 'Uses ', ...list([...uses.get(chosen)]), '. Used by ', ...list([...usedBy.get(chosen)]), '.'),
      waits.length ? h('p', {}, 'Blocked: it waits for the sorry in ', ...list(waits), '. Prove those, and this card turns proved without a change of its own.') : '');
  }

  function show(k, speak) {
    cur = Math.max(0, Math.min(data.stages.length - 1, k));
    stages.forEach((s, j) => { s.hidden = j !== cur; });
    const st = data.stages[cur];
    if (chosen && !st.nodes.some((n) => n.name === chosen)) chosen = null;
    prevB.disabled = cur === 0;
    nextB.disabled = cur === data.stages.length - 1;
    trend.replaceChildren('Written ', h('code', { text: 'sorry' }), ' by stage: ', ...data.stages.flatMap((s, j) => [j ? ' → ' : '', j === cur ? h('strong', { text: String(s.sorry) }) : String(s.sorry)]));
    mark();
    arrows();
    if (speak) announce(fig, `Stage ${cur + 1} of ${data.stages.length}, ${st.file.split('/').pop()}: ${st.sorry} written sorry, ${st.blocked} blocked.`);
  }

  for (const box of stages) {
    for (const n of box.querySelectorAll('.bp-node')) {
      n.setAttribute('tabindex', '0');
      n.setAttribute('role', 'button');
      // A card of a hidden stage does nothing (Phase 5: a scripted click on one threw in mark()).
      const pick = (e) => { if (e.target.closest('details') || box.hidden) return; chosen = chosen === n.dataset.name ? null : n.dataset.name; mark(); arrows(); };
      n.addEventListener('click', pick);
      n.addEventListener('keydown', (e) => { if ((e.key === 'Enter' || e.key === ' ') && e.target === n) { e.preventDefault(); pick(e); } });
    }
  }
  prevB.addEventListener('click', () => show(cur - 1, true));
  nextB.addEventListener('click', () => show(cur + 1, true));
  stat.addEventListener('keydown', (e) => {
    if (e.altKey || e.ctrlKey || e.metaKey || e.target.closest('input, select, textarea')) return;
    if (e.key === 'ArrowLeft') { e.preventDefault(); show(cur - 1, true); }
    if (e.key === 'ArrowRight') { e.preventDefault(); show(cur + 1, true); }
  });
  if (window.ResizeObserver) new ResizeObserver(() => arrows()).observe(stat);
  for (const d of stat.querySelectorAll('details.bp-stmt')) d.addEventListener('toggle', () => arrows());
  show(cur, false);
  announce(fig, `Blueprint Viewer loaded: ${data.title}, ${data.stages.length} stages, starting at the plan. Use Later stage to watch the sorry count fall.`);
}
