// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Name Forge (AUTHORING §10.5, Tier A): read a statement, guess its Mathlib name, and check the guess
// against the names `./prove dev names` read from the pinned library (generated/names/<lesson>.json).
// A prefix list holds every name of the library that starts with it, so a guess inside a listed
// prefix gets a sure answer; outside them the lab says it cannot tell, and points at #check.

export function mount(fig, data, api) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const all = new Map();
  for (const r of [...data.names, ...data.prefixes.flatMap((f) => f.names)]) if (!all.has(r.name)) all.set(r.name, r);
  // One puzzle per distinct statement: names with the same type answer the same puzzle.
  const targets = [];
  for (const r of data.names) {
    const t = targets.find((x) => x.type === r.type);
    if (t) t.names.push(r.name); else targets.push({ type: r.type, names: [r.name] });
  }
  let cur = 0;
  let tries = 0;

  const sel = h('select', { class: 'btn nf-sel', 'aria-label': 'Choose a statement' }, targets.map((t, k) => h('option', { value: String(k), text: `Statement ${k + 1} of ${targets.length}` })));
  const typeBox = h('pre', { class: 'nf-type-box', tabindex: '0' });
  const input = h('input', { type: 'text', class: 'num-in nf-guess', autocomplete: 'off', autocapitalize: 'off', spellcheck: 'false', 'aria-label': 'Your guess for the name' });
  const msg = h('div', { class: 'nf-msg', role: 'status', 'aria-live': 'polite' });
  const showB = h('button', { type: 'button', class: 'again', text: 'Show the name' });
  const form = h('form', { class: 'nf-form', novalidate: true },
    h('label', { class: 'lbl', text: 'Your guess' }), h('div', { class: 'lab-ctl' }, input, h('button', { type: 'submit', class: 'btn primary', text: 'Check' }), showB), msg);
  // Browse a family: every name with one prefix, filtered as you type.
  const famSel = h('select', { class: 'btn nf-sel', 'aria-label': 'Choose a family of names' }, data.prefixes.map((f, k) => h('option', { value: String(k), text: `${f.prefix}… (${f.names.length})` })));
  const filter = h('input', { type: 'search', class: 'num-in', placeholder: 'Filter', 'aria-label': 'Filter the family' });
  const famList = h('ul', { class: 'plain nf-fam' });
  const fam = data.prefixes.length ? h('details', { class: 'lab-text nf-browse' }, h('summary', { text: 'Browse a family of names' }), h('div', { class: 'lab-ctl' }, famSel, filter), famList) : null;
  const live = h('div', { class: 'lab-live nf-live' }, h('div', { class: 'lab-ctl' }, sel), h('p', { class: 'lbl', text: 'The statement' }), typeBox, form, fam);

  const typeCode = (t) => h('code', {}, glyphs(t));
  const line = (r) => h('li', {}, h('code', { class: 'nf-n', text: r.name }), r.deprecated ? h('span', { class: 'muted small', text: r.deprecated === 'yes' ? ' deprecated' : ` deprecated; use ${r.deprecated}` }) : '', h('pre', { class: 'nf-t' }, typeCode(r.type)));

  function paintTarget() {
    const t = targets[cur];
    typeBox.replaceChildren(typeCode(t.type));
    input.value = '';
    msg.replaceChildren();
    tries = 0;
  }

  // The closest names in a family, by edit distance, for a guess that does not exist.
  function nearest(guess, names, k = 3) {
    const d = (a, b) => {
      const m = Array.from({ length: b.length + 1 }, (_, j) => j);
      for (let i = 1; i <= a.length; i++) {
        let prev = m[0];
        m[0] = i;
        for (let j = 1; j <= b.length; j++) { const tmp = m[j]; m[j] = Math.min(m[j] + 1, m[j - 1] + 1, prev + (a[i - 1] === b[j - 1] ? 0 : 1)); prev = tmp; }
      }
      return m[b.length];
    };
    return names.map((r) => ({ r, d: d(guess, r.name) })).sort((a, b) => a.d - b.d).slice(0, k).map((x) => x.r);
  }

  function judge(raw) {
    const guess = raw.trim().replace(/^@/, '');
    if (!guess) return null;
    const t = targets[cur];
    const r = all.get(guess);
    if (t.names.includes(guess)) {
      const others = t.names.filter((n) => n !== guess);
      return { ok: true, say: [h('p', {}, h('strong', { text: 'Right. ' }), h('code', { text: guess }), ' is this statement in the pinned Mathlib.'),
        others.length ? h('p', { class: 'muted small' }, 'The same statement also has the name ', ...others.flatMap((n, k) => [k ? ', ' : '', h('code', { text: n })]), '.') : '',
        r && r.deprecated ? h('p', { class: 'muted small', text: r.deprecated === 'yes' ? 'The library marks this name deprecated.' : `The library marks this name deprecated; it points to ${r.deprecated}.` }) : ''] };
    }
    if (r) {
      return { ok: false, say: [h('p', {}, h('code', { text: guess }), r.deprecated ? ` exists but is deprecated${r.deprecated !== 'yes' ? `; the library points to ${r.deprecated}` : ''}. ` : ' exists, with another statement:'), h('pre', { class: 'nf-t' }, typeCode(r.type)),
        h('p', { class: 'muted small', text: 'Compare the two statements: which part of the name says what differs?' })] };
    }
    const fam = data.prefixes.find((f) => guess.startsWith(f.prefix));
    if (fam) {
      return { ok: false, say: [h('p', {}, 'No such name: the pinned Mathlib has no ', h('code', { text: guess }), '. Every name that starts with ', h('code', { text: fam.prefix }), ' is in the family list; the closest are:'),
        h('ul', { class: 'plain nf-fam' }, nearest(guess, fam.names).map(line))] };
    }
    return { ok: false, unknown: true, say: [h('p', {}, 'The lab cannot tell: it read only the exact names of this lesson and the names that start with ', ...data.prefixes.flatMap((f, k) => [k ? ', ' : '', h('code', { text: f.prefix })]), '. In your editor, ', h('code', { text: `#check ${guess}` }), ' answers for the whole library.')] };
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const v = judge(input.value);
    if (!v) { msg.replaceChildren(h('p', { text: 'Type a name first.' })); return; }
    if (!v.ok && !v.unknown) tries++;
    const hint = !v.ok && tries >= 2 ? h('p', { class: 'muted small', text: 'Read the statement left to right and name its parts in order: the operations of the left side, the relation, then the right side.' }) : '';
    msg.replaceChildren(...v.say, hint);
    announce(fig, msg.textContent);
  });
  showB.addEventListener('click', () => {
    const t = targets[cur];
    msg.replaceChildren(h('p', {}, 'In the pinned Mathlib: ', ...t.names.flatMap((n, k) => [k ? ', ' : '', h('code', { text: n })]), '.'));
    announce(fig, msg.textContent);
  });
  sel.addEventListener('change', () => { cur = Number(sel.value); paintTarget(); announce(fig, `Statement ${cur + 1} of ${targets.length}.`); });

  function paintFamily() {
    const f = data.prefixes[Number(famSel.value)];
    const q = filter.value.trim().toLowerCase();
    const rs = f.names.filter((r) => !q || r.name.toLowerCase().includes(q) || r.type.toLowerCase().includes(q));
    famList.replaceChildren(...rs.map(line), rs.length ? '' : h('li', { class: 'muted', text: 'No name in this family matches.' }));
  }
  if (fam) { famSel.addEventListener('change', paintFamily); filter.addEventListener('input', paintFamily); paintFamily(); }

  stat.replaceWith(live);
  paintTarget();
  announce(fig, `Name Forge loaded: ${targets.length} statements to name.`);
}
