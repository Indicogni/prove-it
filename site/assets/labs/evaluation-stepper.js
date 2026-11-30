// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Evaluation Stepper (AUTHORING §7.13, Tier B): an expression computed one rule at a time. The
// frames are written by the course; CI proves every neighbouring pair equal with `rfl`
// (site/tools/evaluation-stepper-lean.mjs), and a stuck trace ends in Lean's real `rfl` failure
// from generated/out/. This module shows the server-rendered frames one at a time; it computes
// nothing itself.

const norm = (s) => String(s).replace(/\s+/g, '');

export function mount(fig, data, api) {
  const { h, announce, typing } = api;
  const stat = fig.querySelector('.lab-static');
  const blocks = [...stat.querySelectorAll('.es-static')];
  if (!blocks.length) return;
  let t = 0;
  let pos = 0;
  let predict = false;

  const sel = h('select', { class: 'btn tt-sel', 'aria-label': 'Choose a trace' }, data.traces.map((x, k) => h('option', { value: String(k), text: x.title })));
  const prevB = h('button', { type: 'button', class: 'btn', text: '← Previous' });
  const nextB = h('button', { type: 'button', class: 'btn', text: 'Next →' });
  const resetB = h('button', { type: 'button', class: 'btn', text: 'Start again' });
  const counter = h('span', { class: 'lbl' });
  const predictCb = h('input', { type: 'checkbox' });
  const ask = h('div', { class: 'es-ask', hidden: true });
  const ctl = h('div', { class: 'lab-ctl' }, prevB, nextB, resetB, counter);
  const top = h('div', { class: 'lab-ctl' }, data.traces.length > 1 ? sel : null, h('label', { class: 'tt-check' }, predictCb, 'Predict mode: write the next frame first'));
  stat.prepend(top);
  blocks[0].before(ctl);
  stat.append(ask);
  stat.classList.add('es-live');
  stat.setAttribute('tabindex', '0');
  stat.setAttribute('role', 'group');
  stat.setAttribute('aria-label', 'Evaluation Stepper. Left and right arrows step through the computation.');

  const trace = () => data.traces[t];
  const items = () => [...blocks[t].querySelectorAll('.es-frame')];
  const stuckBox = () => blocks[t].querySelector('.es-stuck');
  const last = () => trace().frames.length - 1 + (trace().stuck ? 1 : 0); // the stuck note counts as a step

  function paint(speak) {
    blocks.forEach((b, k) => { b.hidden = k !== t; });
    items().forEach((li, k) => { li.hidden = k > pos; li.classList.toggle('cur', k === pos); });
    const sb = stuckBox();
    if (sb) sb.hidden = pos < trace().frames.length;
    prevB.disabled = pos === 0;
    nextB.disabled = pos >= last();
    const f = trace().frames;
    counter.textContent = pos < f.length ? `Frame ${pos + 1} of ${f.length}${trace().stuck ? ', then stuck' : ''}` : 'Stuck';
    ask.hidden = true;
    if (speak) {
      if (pos >= f.length) announce(fig, `Stuck: ${trace().stuck.why}. Lean's message is below.`);
      else announce(fig, `${f[pos].expr}${pos && f[pos].why ? `, because ${f[pos].why}` : ''}.`);
    }
  }

  function askNext() {
    const f = trace().frames;
    ask.hidden = false;
    if (pos + 1 >= f.length && trace().stuck) {
      const done = (k) => { const right = k === 'stuck'; pos += 1; paint(false); announce(fig, right ? 'Right: nothing more computes.' : 'It does not compute further: no rule applies.'); };
      ask.replaceChildren(h('p', { class: 'prompt', text: 'What happens next?' }),
        h('div', { class: 'conf' }, h('button', { type: 'button', class: 'btn', text: 'It computes further', onclick: () => done('more') }), h('button', { type: 'button', class: 'btn', text: 'It is stuck', onclick: () => done('stuck') })));
      ask.querySelector('button').focus();
      return;
    }
    const input = h('input', { type: 'text', class: 'num-in es-in', spellcheck: 'false', autocomplete: 'off', 'aria-label': 'Your next frame' });
    const form = h('form', { class: 'es-form', novalidate: true }, h('label', { class: 'prompt' }, 'Your next frame ', input), h('button', { type: 'submit', class: 'btn primary', text: 'Show it' }));
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const want = f[pos + 1].expr;
      const same = norm(input.value) === norm(want);
      pos += 1;
      paint(false);
      announce(fig, input.value.trim() ? (same ? 'Same text as the frame CI checked.' : 'Not the same text. Compare yours with the frame; the frame is the one CI checked with rfl.') : `The next frame is ${want}.`);
    });
    ask.replaceChildren(form);
    input.focus();
  }

  const go = (k, speak) => { pos = Math.max(0, Math.min(last(), k)); paint(speak); };
  prevB.addEventListener('click', () => go(pos - 1, true));
  nextB.addEventListener('click', () => { if (predict && pos < last()) askNext(); else go(pos + 1, true); });
  resetB.addEventListener('click', () => go(0, true));
  sel.addEventListener('change', () => { t = Number(sel.value); go(0, true); });
  predictCb.addEventListener('change', () => { predict = predictCb.checked; ask.hidden = true; });
  stat.addEventListener('keydown', (e) => {
    if (e.altKey || e.ctrlKey || e.metaKey || typing(e.target)) return;
    if (e.key === 'ArrowRight') { e.preventDefault(); nextB.click(); }
    if (e.key === 'ArrowLeft') { e.preventDefault(); go(pos - 1, true); }
  });
  paint(false);
  announce(fig, `Evaluation Stepper loaded: ${data.traces.length} trace${data.traces.length === 1 ? '' : 's'}. Next shows one rule at a time.`);
}
