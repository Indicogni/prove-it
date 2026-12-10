// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Goal Tree (AUTHORING §10.5, Tier A): the generated tree of a proof's goals, grown one tactic at
// a time. Data: generated/states only, prepared by the build (assets/data/goal-tree/<key>.json).
// The tree itself is the server-rendered SVG (a layered layout, and an indented one for phones);
// this module only shows, hides and selects its parts, and prints the chosen goal exactly as Lean
// printed it. A dashed branch is a wrong choice grafted from another run of the same proof.

export function mount(fig, data, api) {
  const { h, glyphs, goalList, badge, announce, typing, messages } = api;
  const stat = fig.querySelector('.lab-static');
  const art = stat.querySelector('.tree-art');
  const textView = stat.querySelector('details.lab-text');
  if (!art) return;
  const nodes = new Map(data.nodes.map((n) => [n.id, n]));
  const steps = data.steps;
  const main = data.nodes.filter((n) => !n.dead);
  let pos = 0; // tactics applied so far
  let sel = null;
  let predict = !!data.predict;
  let asking = false;
  // Where Next and Previous stop: before each step that is not folded into the step that holds it
  // (`case leaf => rfl` is one step, not two; Phase 5), and at the end.
  const stops = [...Array(steps.length + 1).keys()].filter((p) => p === steps.length || !steps[p].fold);
  const stopAfter = (p) => stops.find((x) => x > p) ?? steps.length;
  const stopBefore = (p) => [...stops].reverse().find((x) => x < p) ?? 0;

  const counter = h('span', { class: 'lbl', 'aria-live': 'off' });
  const prevB = h('button', { type: 'button', class: 'btn', text: '← Previous' });
  const nextB = h('button', { type: 'button', class: 'btn', text: 'Next →' });
  const allB = h('button', { type: 'button', class: 'btn', text: 'Whole tree' });
  const predictCb = h('input', { type: 'checkbox', checked: predict });
  const tac = h('p', { class: 'gt-tac' });
  const panel = h('div', { class: 'gt-panel' });
  const live = h('div', { class: 'lab-live gt-live', tabindex: '0', role: 'group', 'aria-label': 'Goal Tree. Left and right arrows grow or shrink the tree by one tactic; Tab reaches each goal and Enter shows it.' },
    h('div', { class: 'lab-ctl' }, prevB, nextB, allB, counter),
    h('div', { class: 'lab-ctl' }, h('label', { class: 'tt-check' }, predictCb, 'Predict mode: say how many goals a tactic leaves before it runs')),
    tac, h('div', { class: 'gt-grid' }, art, panel), textView);
  stat.replaceWith(live);

  // The tree's goals become buttons; the SVG becomes a group so its parts are reachable.
  art.querySelectorAll('svg').forEach((svg) => svg.setAttribute('role', 'group'));
  const cards = [...art.querySelectorAll('g.fig-card[data-node]')];
  for (const g of cards) {
    const n = nodes.get(g.dataset.node);
    if (!n) continue;
    const target = (n.text.split('\n').find((l) => l.startsWith('⊢')) || '').trim();
    g.setAttribute('tabindex', '0');
    g.setAttribute('role', 'button');
    g.setAttribute('aria-label', `${n.dead ? 'Dead end, ' : ''}goal ${target}${n.delta ? `, ${n.delta}` : ''}. Show it.`);
    g.addEventListener('click', () => select(n.id, true));
    g.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); select(n.id, true); } });
  }

  // The goals a move from the stop before k up to k left in place of the one it acted on.
  const childrenAt = (k) => { const a = stopBefore(k); return main.filter((n) => n.born > a && n.born <= k && !(n.closedAt && n.closedAt <= k)); };
  const acted = (k) => (k >= 1 ? steps[stopBefore(k)] : null);

  function select(id, speak) {
    sel = id;
    cards.forEach((g) => g.classList.toggle('gt-sel', g.dataset.node === id));
    const n = nodes.get(id);
    if (!n) return;
    const how = n.failsHere ? `A dead end: ${n.failedBy} fails here, on this goal.` : n.dead && !n.closedBy ? 'A dead end: a wrong choice left a goal that nothing proves.'
      : n.sorry ? (n.dead ? 'A dead end: the proof cannot continue here, so it says sorry.' : 'Left as sorry: not proved.')
        : n.closedAt && n.closedAt <= pos ? `Closed by ${n.closedBy}.`
          : n.failedBy ? `The tactic ${n.failedBy} failed on it.` : 'Still open at this point.';
    panel.replaceChildren(...[
      h('p', { class: 'lbl', text: n.via ? 'This goal came from' : 'The goal you start with' }),
      n.via ? h('p', { class: 'gt-via' }, h('code', {}, glyphs(n.via.tactic)), ' ', badge(n.via.label) || '', n.dead ? h('span', { class: 'gt-dead', text: ' a wrong choice' }) : '') : null,
      n.delta ? h('p', { class: 'delta' }, h('span', {}, glyphs(n.delta))) : null,
      goalList([{ text: n.text }], 'Goal'),
      h('p', { class: `gt-how${n.dead || n.sorry || n.failedBy ? ' bad' : n.closedAt && n.closedAt <= pos ? ' ok' : ''}` }, glyphs(how))].filter(Boolean));
    if (speak) announce(fig, `${n.dead ? 'Dead end. ' : ''}${how}`);
  }

  function paint(speak) {
    art.querySelectorAll('[data-born]').forEach((el) => {
      const b = Number(el.dataset.born);
      el.classList.toggle('gt-later', b > pos);
      el.classList.toggle('gt-now', pos > 0 && b > stopBefore(pos) && b <= pos);
    });
    const next = steps[pos];
    art.querySelectorAll('.gt-on').forEach((g) => g.classList.remove('gt-on'));
    if (next && next.on) art.querySelectorAll(`g.fig-card[data-node="${CSS.escape(next.on)}"]`).forEach((g) => g.classList.add('gt-on'));
    counter.textContent = pos === 0 ? `Start · ${stops.length - 1} tactics` : `Tactic ${stops.indexOf(pos)} of ${stops.length - 1}`;
    prevB.disabled = pos === 0;
    nextB.disabled = pos === steps.length;
    allB.disabled = pos === steps.length;
    const s = acted(pos);
    tac.replaceChildren(...(s ? [h('span', { class: 'lbl', text: s.line ? `Line ${s.line}` : 'Tactic' }), ' ', h('code', {}, glyphs(s.tactic.split('\n')[0])), ' ', badge(s.label) || '', s.failed ? h('span', { class: 'gt-dead', text: ' failed' }) : '']
      : [h('span', { class: 'lbl', text: data.decl }), ' ', h('span', { class: 'muted', text: next ? 'The highlighted goal is the one the next tactic acts on.' : '' })]));
    const m = s && s.messages && s.messages.length ? messages(s.messages) : null;
    if (m) tac.append(m);
    const born = childrenAt(pos);
    if (!asking) select(pos === 0 ? main[0].id : born[0]?.id || (s && s.on) || sel || main[0].id, false);
    predictCb.checked = predict;
    if (speak) {
      const word = !s ? 'Start: one goal.' : born.length ? `${s.tactic.split('\n')[0]} leaves ${born.length} goal${born.length === 1 ? '' : 's'} in place of the one it acted on.` : `${s.tactic.split('\n')[0]} ${s.failed ? 'failed' : 'closes its goal'}.`;
      announce(fig, word);
    }
  }

  function ask() {
    const s = steps[pos];
    asking = true;
    const row = h('div', { class: 'conf' });
    for (let k = 0; k <= 3; k++) row.append(h('button', { type: 'button', class: 'btn', text: k === 3 ? '3 or more' : String(k), onclick: () => answer(k) }));
    panel.replaceChildren(h('p', { class: 'prompt' }, h('code', {}, glyphs(s.tactic.split('\n')[0])), ' acts on the highlighted goal. How many goals does it leave in its place?'), row);
    row.querySelector('button').focus();
  }
  function answer(k) {
    asking = false;
    pos = stopAfter(pos);
    const real = childrenAt(pos).length;
    paint(false);
    const said = k === 3 ? '3 or more' : String(k);
    announce(fig, `You said ${said}. Lean left ${real}. ${(k === 3 ? real >= 3 : k === real) ? 'Right.' : 'Count the cards.'}`);
  }
  function go(k, speak) {
    asking = false;
    pos = Math.max(0, Math.min(steps.length, k));
    paint(speak);
  }

  prevB.addEventListener('click', () => go(stopBefore(pos), true));
  nextB.addEventListener('click', () => { if (predict && pos < steps.length) ask(); else go(stopAfter(pos), true); });
  allB.addEventListener('click', () => go(steps.length, true));
  predictCb.addEventListener('change', () => { predict = predictCb.checked; announce(fig, predict ? 'Predict mode: each Next asks how many goals the tactic leaves.' : 'Predict mode off.'); });
  live.addEventListener('keydown', (e) => {
    if (e.altKey || e.ctrlKey || e.metaKey || typing(e.target)) return;
    if (e.key === 'ArrowRight') { e.preventDefault(); nextB.click(); }
    if (e.key === 'ArrowLeft') { e.preventDefault(); go(stopBefore(pos), true); }
    if (e.key === 'Home') { e.preventDefault(); go(0, true); }
    if (e.key === 'End') { e.preventDefault(); go(steps.length, true); }
  });
  paint(false);
  announce(fig, `Goal Tree loaded: ${data.decl}, ${steps.length} tactics. Next applies the first one.`);
}
