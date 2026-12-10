// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tactic Predictor (AUTHORING §10.5): the learner picks a tactic and predicts what Lean will do;
// the lab then shows the outcome Lean recorded for that tactic at build time. Nothing here
// simulates a tactic: every outcome comes from generated/labs/tactic-predictor/<key>.json.

const RESULT = {
  progress: ['→', 'makes progress', 'Lean accepted it and left goals to prove.', 'made progress'],
  closed: ['✓', 'closes the goal', 'Lean accepted it and no goal is left at this point.', 'closed the goal'],
  error: ['✗', 'an error', 'Lean rejected it.', 'an error'],
  'no-change': ['=', 'no change', 'Lean accepted it, but the goals did not change.', 'accepted with no change'],
  'closed-with-sorry': ['!', 'closed with sorry', 'Lean accepted it, but it closed the goal with sorry: not a proof.', 'closed with sorry: not a proof'],
  // the course's judgment laid over Lean's "progress" (open-40-site-requests §1)
  'dead-end': ['↛', 'a dead end', 'Lean accepted it and the goals changed, but what is left is no closer to being closed.', 'a dead end'],
};
const ORDER = ['closed', 'progress', 'error', 'no-change'];
const ORDER_DEAD = ['closed', 'progress', 'dead-end', 'error', 'no-change'];

export function mount(fig, data, api) {
  const { h, glyphs, goalList, messages, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const allTables = [...stat.querySelectorAll('.lab-text')];
  const live = h('div', { class: 'lab-live tp-live' });
  // a model that marks a dead end offers it as a prediction everywhere in the lab, so its presence gives nothing away
  const order = data.anchors.some((a) => a.candidates.some((c) => c.result === 'dead-end')) ? ORDER_DEAD : ORDER;
  data.anchors.forEach((a, ai) => {
    const name = `tp-${fig.id}-${ai}`;
    const box = h('div', { class: 'tp-anchor' });
    const goal = goalList(a.before, 'The goal');
    // modes (AUTHORING §10.5): `tactic` predicts what one tactic does; `rewrite` predicts the goal a
    // rewrite leaves; `territory` picks the tactic whose territory fits (the one that closes the goal)
    const mode = data.mode || 'tactic';
    const afterText = (c) => (c.result === 'error' ? 'error' : c.after.map((g) => g.text).join('\n\n') || 'closed');
    const goalsAfter = [...new Set(a.candidates.map(afterText))];
    const pick = mode === 'territory' ? null : h('fieldset', { class: 'tp-pick' }, h('legend', { text: mode === 'rewrite' ? 'Pick a rewrite' : 'Pick a tactic' }),
      a.candidates.map((c, k) => h('label', { class: 'opt' }, h('input', { type: 'radio', name: `${name}-t`, value: String(k) }), h('code', {}, glyphs(c.tactic)))));
    const guess = mode === 'territory'
      ? h('fieldset', { class: 'tp-pick conf' }, h('legend', { text: 'Which tactic closes this goal?' }),
        a.candidates.map((c, k) => h('label', { class: 'opt' }, h('input', { type: 'radio', name: `${name}-r`, value: String(k) }), h('code', {}, glyphs(c.tactic)))))
      : mode === 'rewrite'
        ? h('fieldset', { class: 'tp-pick conf' }, h('legend', { text: 'What will the goal be?' }),
          goalsAfter.map((t, k) => h('label', { class: 'opt' }, h('input', { type: 'radio', name: `${name}-r`, value: String(k) }),
            t === 'error' ? 'Lean rejects the rewrite' : t === 'closed' ? 'No goal is left' : h('code', { class: 'tp-goal' }, glyphs(t)))))
        : h('fieldset', { class: 'tp-pick conf' }, h('legend', { text: 'What will Lean do?' }),
          order.map((r) => h('label', { class: 'opt' }, h('input', { type: 'radio', name: `${name}-r`, value: r }), h('span', { 'aria-hidden': 'true', class: 'g', text: RESULT[r][0] }), RESULT[r][1])));
    const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
    const run = h('button', { type: 'submit', class: 'btn primary', text: 'Show what Lean did' });
    const form = h('form', { class: 'commit-form tp-form', novalidate: true }, ...[pick, guess, run, msg].filter(Boolean));
    const out = h('div', { class: 'tp-out', hidden: true });
    const again = h('button', { type: 'button', class: 'again', text: 'Try another tactic', hidden: true });
    const tried = new Set();
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const r = form.querySelector(`input[name="${name}-r"]:checked`);
      const t = mode === 'territory' ? r : form.querySelector(`input[name="${name}-t"]:checked`);
      if (!t || !r) { msg.textContent = mode === 'territory' ? 'Pick a tactic, then look.' : 'Pick a tactic and what you expect, then look.'; return; }
      msg.textContent = '';
      const c = a.candidates[Number(t.value)];
      const expected = mode === 'territory' ? 'closed' : mode === 'rewrite' ? goalsAfter[Number(r.value)] : r.value;
      const right = mode === 'rewrite' ? afterText(c) === expected : c.result === expected;
      const said = mode === 'territory' ? 'it closes the goal' : mode === 'rewrite' ? (expected === 'error' ? 'Lean rejects it' : expected === 'closed' ? 'no goal is left' : 'the goal you picked') : RESULT[r.value][1];
      tried.add(Number(t.value));
      if (mode === 'territory' && allTables[ai]) allTables[ai].hidden = false;
      const [g, , say, word] = RESULT[c.result];
      out.replaceChildren(...[
        h('p', { class: `result ${right ? 'right' : 'wrong'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: right ? '✓' : '✗' }),
          h('span', {}, `You expected: ${said}. Lean's result for `, h('code', {}, glyphs(c.tactic)), `: ${word}.`)),
        h('p', { class: `tp-res r-${c.result}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: g }), ` ${say}`),
        c.result === 'error' ? null : goalList(c.after, 'Goals after'),
        messages(c.messages),
        c.why ? h('p', { class: 'muted small' }, glyphs(c.why)) : null,
        c.note ? h('p', { class: 'muted small', text: c.note }) : null,
        h('p', { class: 'muted small', text: `${tried.size} of ${a.candidates.length} tactics tried.` })].filter(Boolean));
      out.hidden = false;
      form.hidden = true;
      again.hidden = false;
      announce(fig, `${right ? 'Right' : 'Not this time'}: ${c.tactic} was ${word}. ${say}`);
      out.querySelector('.result').setAttribute('tabindex', '-1');
      out.querySelector('.result').focus();
    });
    again.addEventListener('click', () => {
      out.hidden = true;
      again.hidden = true;
      form.hidden = false;
      form.reset();
      form.querySelector('input').focus();
    });
    box.append(h('p', { class: 'tp-at' }, h('span', { class: 'lbl', text: `At ${a.anchor}` }), a.prompt ? ' ' : '', a.prompt ? glyphs(a.prompt) : ''), goal, form, out, again);
    if (allTables[ai]) { box.append(allTables[ai]); if (mode === 'territory') allTables[ai].hidden = true; }
    live.append(box);
  });
  stat.replaceWith(live);
  announce(fig, `Tactic Predictor loaded: ${data.anchors.reduce((n, a) => n + a.candidates.length, 0)} recorded outcomes.`);
}
