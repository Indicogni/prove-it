// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Spot the Plausible Proof (AUTHORING §10.5, Tier A): read a proof that looks finished, mark the
// lines you doubt, pick a tag from the AI taxonomy, then see what the tools said. Every verdict
// shown comes from a real run (Lean, ./prove), recorded in generated/labs/plausible-proof/.

export function mount(fig, data, api) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const src = stat.querySelector('.pp-src');
  const reveal = stat.querySelector('details.lab-text');
  if (!src || !reveal) return;
  const suspect = new Set(data.suspect.flatMap((s) => s.lines));
  const flagged = new Set();
  const name = `pp-${fig.id}`;

  // The label is the raw source line from the lab data: the rendered line also holds the glyph
  // readings and the hidden input hints, which a screen reader would hear twice. Blank lines are
  // not buttons (open-site-fixer §15).
  const rawLine = new Map((data.lines || []).map((l) => [Number(l.n), String(l.text || '')]));
  const lines = [...src.querySelectorAll('.ln[data-line]')].filter((ln) => (rawLine.get(Number(ln.dataset.line)) ?? ln.textContent).trim());
  for (const ln of lines) {
    const n = Number(ln.dataset.line);
    ln.setAttribute('role', 'button');
    ln.setAttribute('tabindex', '0');
    ln.setAttribute('aria-pressed', 'false');
    ln.setAttribute('aria-label', `Line ${n}: ${(rawLine.get(n) ?? ln.textContent).trim()}. Mark it as suspect.`);
    const toggle = () => {
      if (done) return;
      if (flagged.has(n)) flagged.delete(n); else flagged.add(n);
      ln.setAttribute('aria-pressed', String(flagged.has(n)));
      ln.classList.toggle('flagged', flagged.has(n));
      announce(fig, `${flagged.size} line${flagged.size === 1 ? '' : 's'} marked.`);
    };
    ln.addEventListener('click', toggle);
    ln.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); toggle(); } });
  }

  let done = false;
  const tags = h('fieldset', { class: 'conf pp-tags' }, h('legend', { text: 'Which tag fits?' }),
    data.tags.map((t) => h('label', { class: 'opt' }, h('input', { type: 'radio', name, value: t }), h('code', { text: t }))));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  const form = h('form', { class: 'commit-form pp-form', novalidate: true },
    h('p', { class: 'muted small', text: 'Click or press Enter on each line you doubt (none is fine), then pick a tag.' }),
    tags, h('button', { type: 'submit', class: 'btn primary', text: 'Show the tool verdicts' }), msg);
  const result = h('p', { class: 'result', hidden: true });
  const again = h('button', { type: 'button', class: 'again', text: 'Judge again', hidden: true });
  reveal.before(form, result, again);
  reveal.hidden = true;

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const pick = form.querySelector(`input[name="${CSS.escape(name)}"]:checked`);
    if (!pick) { msg.textContent = 'Pick a tag first.'; return; }
    msg.textContent = '';
    done = true;
    let hit = 0, extra = 0;
    for (const ln of lines) {
      const n = Number(ln.dataset.line);
      const s = suspect.has(n), f = flagged.has(n);
      if (s && f) hit++;
      if (!s && f) extra++;
      ln.classList.toggle('pp-hit', s && f);
      ln.classList.toggle('pp-miss', s && !f);
      ln.classList.toggle('pp-extra', !s && f);
      if (s) ln.dataset.mark = f ? '✓ flagged' : '✗ missed';
      else if (f) ln.dataset.mark = 'not a flaw';
    }
    const tagRight = pick.value === data.tag;
    const others = extra ? `, and ${extra} line${extra === 1 ? '' : 's'} that ${extra === 1 ? 'does' : 'do'} not` : '';
    const lineWord = suspect.size === 1 ? `${hit ? 'You marked the line that carries the flaw' : 'You missed the line that carries the flaw'}${others}.`
      : suspect.size ? `You marked ${hit} of the ${suspect.size} lines that carry the flaw${others}.`
        : extra ? `No line carries a flaw, and you marked ${extra}.` : 'No line carries a flaw, and you marked none.';
    result.className = `result ${tagRight && hit === suspect.size ? 'right' : 'wrong'}`;
    result.replaceChildren(h('span', { class: 'g', 'aria-hidden': 'true', text: tagRight ? '✓' : '✗' }), h('span', {}, glyphs(`${lineWord} Tag: you said ${pick.value}; the tools point to ${data.tag}.`)));
    result.hidden = false;
    form.hidden = true;
    again.hidden = false;
    reveal.hidden = false;
    reveal.open = true;
    reveal.querySelector('summary').focus();
    announce(fig, `${lineWord} ${tagRight ? 'The tag is right.' : `The tag is ${data.tag}.`} The verdicts are open below.`);
  });
  again.addEventListener('click', () => {
    done = false;
    flagged.clear();
    for (const ln of lines) { ln.classList.remove('flagged', 'pp-hit', 'pp-miss', 'pp-extra'); ln.setAttribute('aria-pressed', 'false'); delete ln.dataset.mark; }
    form.reset();
    form.hidden = false;
    result.hidden = true;
    again.hidden = true;
    reveal.open = false;
    reveal.hidden = true;
    lines[0]?.focus();
  });
  announce(fig, 'Read the proof, mark the lines you doubt, and pick a tag before you open the verdicts.');
}
