// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Mutation Arena (AUTHORING §10.5, Tier A): pick a candidate statement, predict which wrong
// versions of the implementation it rejects, then see what Lean decided. Every cell comes from
// `./prove dev labs` (generated/labs/mutation-arena/), never from the browser.

export function mount(fig, data, api) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const muts = stat.querySelector('.ma-muts');
  const reveal = stat.querySelector('details.lab-text');
  if (!muts || !reveal) return;
  const name = `ma-${fig.id}`;
  const label = (st) => (st.label ? `${st.label}: ${st.name}` : st.name);

  const sel = h('select', { class: 'btn ma-sel', 'aria-label': 'Choose a statement' },
    data.statements.map((st, k) => h('option', { value: String(k), text: label(st) })));
  const boxes = data.mutants.map((m) => h('input', { type: 'checkbox', name, value: m.id }));
  const rows = data.mutants.map((m, k) => h('li', { class: 'ma-row' },
    h('label', { class: 'opt' }, boxes[k], h('span', { class: 'lid', text: m.id }), ' ',
      m.kind === 'hand' ? h('span', { class: 'ma-what' }, glyphs(m.what)) : h('span', { class: 'ma-diff' }, `line ${m.line}: `, h('code', {}, glyphs((m.change || m).before.trim())), ' → ', h('code', {}, glyphs((m.change || m).after.trim())))),
    h('span', { class: 'ma-mark' })));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  const form = h('form', { class: 'commit-form ma-form', novalidate: true },
    h('div', { class: 'lab-ctl' }, sel),
    h('fieldset', { class: 'conf' }, h('legend', { text: 'Tick each mutant you think this statement rejects (it is false for that version).' }), h('ol', { class: 'plain ma-pick' }, rows)),
    h('button', { type: 'submit', class: 'btn primary', text: 'Show what Lean decided' }), msg);
  const result = h('p', { class: 'result', hidden: true });
  const again = h('button', { type: 'button', class: 'again', text: 'Try another statement', hidden: true });
  // The tick list replaces the static list of mutants, right under the statements and the
  // selector; the implementation folds away on a phone (open-12-requests §11).
  muts.after(form, result, again);
  muts.hidden = true;
  if (muts.previousElementSibling?.classList.contains('lbl')) muts.previousElementSibling.hidden = true;
  const impl = stat.querySelector('details.ma-impl');
  if (impl && api.narrow()) impl.open = false;
  reveal.hidden = true;

  function reset() {
    for (const b of boxes) { b.checked = false; b.disabled = false; }
    for (const r of rows) { r.classList.remove('ma-right', 'ma-wrong'); r.querySelector('.ma-mark').textContent = ''; }
    result.hidden = true; again.hidden = true; msg.textContent = '';
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const st = data.statements[Number(sel.value)];
    let right = 0;
    data.mutants.forEach((m, k) => {
      const killed = m.killedBy.includes(st.name);
      const ok = boxes[k].checked === killed;
      if (ok) right++;
      boxes[k].disabled = true;
      rows[k].classList.toggle('ma-right', ok);
      rows[k].classList.toggle('ma-wrong', !ok);
      rows[k].querySelector('.ma-mark').textContent = `${ok ? '✓' : '✗'} ${killed ? 'rejected' : 'accepted'}${ok ? '' : ' (you predicted otherwise)'}`;
    });
    const survivors = data.mutants.filter((m) => !m.killedBy.includes(st.name)).map((m) => m.id);
    result.className = `result ${right === data.mutants.length ? 'right' : 'wrong'}`;
    // a box left unticked is a prediction too ("it survives"), so the count says what it compares (Mastery review, 45-02)
    result.textContent = `${right} of ${data.mutants.length} verdicts matched what you ticked (unticked means you expected it to survive). ${st.name} rejects ${data.mutants.length - survivors.length} of ${data.mutants.length} mutants` +
      (survivors.length ? `; it accepts ${survivors.join(', ')}.` : '.');
    result.hidden = false; again.hidden = false; reveal.hidden = false;
    announce(fig, result.textContent);
  });
  sel.addEventListener('change', reset);
  again.addEventListener('click', () => { reset(); sel.focus(); });
  announce(fig, `Mutation Arena loaded: ${data.statements.length} statements, ${data.mutants.length} mutants.`);
}
