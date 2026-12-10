// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Truth Table / Proposition Builder (AUTHORING §7.13, Tier B). The table is computed in the
// browser by prop.js, a hand-written parser (no eval). Every formula the course ships is also
// checked by Lean in CI with `decide`; a formula the learner types is labelled as unchecked.

import { parse, table, show, toLean } from './prop.js';

const VERDICT = {
  tautology: ['true in every row', 'every'],
  contradiction: ['false in every row', 'none'],
  contingent: ['true in some rows and false in others', 'some'],
};

export function mount(fig, data, api) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const sets = data.skin === 'sets';
  const name = `tt-${fig.id}`;
  let current = null; // { parsed, shipped, note }

  const sel = h('select', { class: 'btn tt-sel', 'aria-label': 'Choose a formula' },
    // A short label stands in for a long formula in the menu; the formula shows in full beside the table.
    data.formulas.map((f, k) => h('option', { value: String(k), text: f.label || show(parse(f.text).ast) })), h('option', { value: 'own', text: 'Type your own…' }));
  const own = h('input', { type: 'text', class: 'num-in tt-own', spellcheck: 'false', autocomplete: 'off', placeholder: '(p → q) ∧ p → q', 'aria-label': 'Your formula: atoms p q r s, ¬ ∧ ∨ → ↔ or ~ /\\ \\/ -> <->', hidden: true });
  const shownF = h('p', { class: 'tt-f' });
  const note = h('p', { class: 'muted small tt-note' });
  const guess = h('fieldset', { class: 'conf' }, h('legend', { text: 'Before you look: in how many rows is it true?' }),
    ['every', 'some', 'none'].map((v) => h('label', { class: 'opt' }, h('input', { type: 'radio', name, value: v }), v === 'every' ? 'Every row' : v === 'some' ? 'Some rows' : 'No row')));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  const form = h('form', { class: 'commit-form', novalidate: true }, guess, h('button', { type: 'submit', class: 'btn primary', text: 'Show the table' }), msg);
  const out = h('div', { class: 'tt-out', hidden: true });
  const legend = sets ? h('p', { class: 'muted small', text: 'Sets skin: a column x ∈ A says whether a point x lies in A; ∧ reads as ∩ (both), ∨ as ∪ (either), ¬ as the complement.' }) : null;

  function choose() {
    out.hidden = true;
    form.hidden = false;
    msg.textContent = '';
    if (sel.value === 'own') {
      own.hidden = false;
      const p = parse(own.value || '');
      if (!own.value.trim()) { current = null; shownF.replaceChildren(); note.textContent = 'Use the atoms p, q, r, s (at most four) and ¬ ∧ ∨ → ↔, or the ASCII ~ /\\ \\/ -> <->.'; return; }
      if (!p.ok) { current = null; shownF.replaceChildren(); note.textContent = `Not a formula yet: ${p.error}.`; return; }
      current = { parsed: p, shipped: false };
      note.textContent = 'Computed in your browser. Lean has not checked this one.';
    } else {
      own.hidden = true;
      const f = data.formulas[Number(sel.value)];
      current = { parsed: parse(f.text), shipped: true, note: f.note };
      note.textContent = f.note || '';
    }
    shownF.replaceChildren(h('span', { class: 'lbl', text: 'Formula' }), ' ', h('code', {}, glyphs(show(current.parsed.ast))));
  }

  const cell = (v) => h('td', { class: `tv-${v ? 't' : 'f'}` }, h('span', { 'aria-hidden': 'true', text: v ? 'T' : 'F' }), h('span', { class: 'vh', text: v ? 'true' : 'false' }));
  const atomName = (a) => (sets ? `x ∈ ${a.toUpperCase()}` : a);
  const rowSay = (t, r) => t.atoms.map((a) => `${atomName(a)} ${r.env[a] ? 'true' : 'false'}`).join(', ');
  // `picks`: the hunt for the rows that make the formula false (Phase 5: the lab asked for the
  // breaking row and never let the learner find it). Each row gets a toggle; the result column waits.
  function render(t, picks = null) {
    const head = h('tr', {}, picks ? h('th', { scope: 'col', text: 'False here?' }) : null, t.atoms.map((a) => h('th', { scope: 'col', text: atomName(a) })), h('th', { scope: 'col' }, glyphs(show(current.parsed.ast))));
    const body = t.rows.map((r, k) => h('tr', { class: r.value ? 'row-t' : 'row-f' },
      picks ? h('td', {}, picks[k]) : null, t.atoms.map((a) => cell(r.env[a])),
      picks ? h('td', { class: 'tv-q' }, h('span', { 'aria-hidden': 'true', text: '?' }), h('span', { class: 'vh', text: 'not shown yet' })) : cell(r.value)));
    return h('div', { class: 'table-wrap', tabindex: '0', role: 'region', 'aria-label': 'Truth table' }, h('table', { class: 'tt-table' }, h('thead', {}, head), h('tbody', {}, body)));
  }
  function hunt(t, verdictLine, check) {
    const picks = t.rows.map((r, k) => {
      const b = h('button', { type: 'button', class: 'btn tt-pick', 'aria-pressed': 'false', 'aria-label': `Row ${k + 1}: ${rowSay(t, r)}`, text: 'No' });
      b.addEventListener('click', () => { const on = b.getAttribute('aria-pressed') !== 'true'; b.setAttribute('aria-pressed', String(on)); b.textContent = on ? 'Yes' : 'No'; });
      return b;
    });
    const tableBox = render(t, picks);
    const msg2 = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
    const go = h('button', { type: 'button', class: 'btn primary', text: 'Check my rows' });
    go.addEventListener('click', () => {
      const chosen = picks.map((b) => b.getAttribute('aria-pressed') === 'true');
      const bad = t.rows.map((r) => !r.value);
      if (!chosen.some(Boolean)) { msg2.textContent = 'Mark at least one row Yes first.'; return; }
      const ok = chosen.every((c, k) => c === bad[k]);
      const which = t.rows.flatMap((r, k) => (r.value ? [] : [`row ${k + 1} (${rowSay(t, r)})`]));
      const full = render(t);
      full.querySelectorAll('tbody tr').forEach((tr, k) => { if (bad[k]) tr.classList.add('row-break'); });
      out.replaceChildren(verdictLine,
        h('p', { class: `result ${ok ? 'right' : 'wrong'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: ok ? '✓' : '✗' }), h('span', { text: ` ${ok ? 'Right: it' : 'Not quite: it'} is false in ${which.join(' and ')}.` })),
        full, check);
      announce(fig, `${ok ? 'Right.' : 'Not quite.'} The formula is false in ${which.join(' and ')}.`);
    });
    out.replaceChildren(verdictLine, h('p', { class: 'prompt', text: 'Now find where it breaks: mark Yes on each row where the formula is false, then check.' }), tableBox, h('div', { class: 'lab-ctl' }, go), msg2, check);
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    if (!current) { msg.textContent = 'Choose or type a formula first.'; return; }
    const g = form.querySelector(`input[name="${name}"]:checked`);
    if (!g) { msg.textContent = 'Pick an answer first: every row, some rows or no row. Then show the table.'; guess.querySelector('input')?.focus(); return; }
    msg.textContent = '';
    const t = table(current.parsed);
    const [say, key] = VERDICT[t.verdict];
    const right = key === g.value;
    const verdictLine = h('p', { class: `result ${right ? 'right' : 'wrong'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: right ? '✓' : '✗' }), h('span', { text: `It is ${say}: ${t.trues} of ${t.rows.length} rows.` }));
    const check = current.shipped
      ? h('p', { class: 'muted small' }, 'CI checks this verdict in Lean with ', h('code', {}, glyphs(toLean(current.parsed, t.verdict))), '. A truth table is evidence about Bool values; a Lean proof of the formula is a different object.')
      : h('p', { class: 'muted small', text: 'Computed in your browser; Lean has not checked this formula. Try it in your editor with decide.' });
    // A formula with a false row: the learner finds those rows before the result column shows.
    if (t.trues < t.rows.length) hunt(t, verdictLine, check);
    else out.replaceChildren(verdictLine, h('p', { class: 'muted small', text: 'No row makes it false, so there is no breaking row to find.' }), render(t), check);
    out.hidden = false;
    form.hidden = true;
    announce(fig, `${right ? 'Right.' : 'Not this time.'} The formula is ${say}, ${t.trues} of ${t.rows.length} rows.`);
  });

  const again = h('button', { type: 'button', class: 'again', text: 'Another formula' });
  again.addEventListener('click', () => { form.reset(); choose(); sel.focus(); });
  sel.addEventListener('change', choose);
  own.addEventListener('input', choose);
  const live = h('div', { class: 'lab-live tt-live' }, h('div', { class: 'lab-ctl' }, sel, own), shownF, note, legend, form, out, again);
  stat.replaceWith(live);
  choose();
  announce(fig, 'Choose a formula or type your own, predict in how many rows it is true, then show the table.');
}
