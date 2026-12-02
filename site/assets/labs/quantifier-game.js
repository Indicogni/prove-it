// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Quantifier Game, ∀∃ mode (AUTHORING §7.13, §10.5, Tier B): "∀ picks, ∃ answers". The learner
// says whether a statement over a small domain is true, then plays the side their answer backs:
// true means they answer as ∃ against the course's ∀, false means they pick as ∀ against its ∃.
// The course plays its side as well as it can (quant.js computes every line of play), so a wrong
// prediction loses. Every shipped statement's truth is checked by Lean's `decide` in CI.

import { parseBody, evalBody, value, bestMove, showStatement, toLean, closingAdvice } from './quant.js';

export function mount(fig, data, api) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const items = data.statements.map((st) => ({ st, ast: parseBody(st.body).ast }));
  const name = `qg-${fig.id}`;
  let cur = items[0];
  let side = null;      // 'forall' | 'exists': the learner's side
  let env = {};
  let step = 0;

  const sel = h('select', { class: 'btn qg-sel', 'aria-label': 'Choose a statement' },
    items.map((it, k) => h('option', { value: String(k), text: it.st.title || showStatement(it.st, it.ast) })));
  const shown = h('p', { class: 'qg-stmt' });
  const domain = h('p', { class: 'muted small' });
  const guess = h('fieldset', { class: 'conf' }, h('legend', { text: 'Before you play: is the statement true?' }),
    [['true', 'True: ∃ can always answer'], ['false', 'False: ∀ can pick so that ∃ cannot answer']].map(([v, t]) =>
      h('label', { class: 'opt' }, h('input', { type: 'radio', name, value: v }), t)));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  const form = h('form', { class: 'commit-form', novalidate: true }, guess, h('button', { type: 'submit', class: 'btn primary', text: 'Play' }), msg);
  const board = h('div', { class: 'qg-board', hidden: true });
  const moves = h('ol', { class: 'qg-moves' });
  const pick = h('div', { class: 'qg-pick' });
  const end = h('div', { class: 'qg-end' });
  board.append(moves, pick, end);

  function choose() {
    cur = items[Number(sel.value)];
    shown.replaceChildren(h('span', { class: 'lbl', text: 'Statement' }), ' ', h('code', {}, glyphs(showStatement(cur.st, cur.ast))));
    domain.textContent = cur.st.quantifiers.map((q) => `${q.var} ranges over 0 to ${q.k - 1}`).join('; ') + '. ' + (cur.st.note || '');
    form.hidden = false;
    form.reset();
    board.hidden = true;
    again.hidden = true;
    msg.textContent = '';
  }

  function quantWord(q) { return q.q === 'forall' ? '∀' : '∃'; }

  function next() {
    pick.replaceChildren();
    const qs = cur.st.quantifiers;
    if (step === qs.length) { finish(); return; }
    const q = qs[step];
    if (q.q === side) {
      const row = h('div', { class: 'qg-vals', role: 'group', 'aria-label': `Your move: pick ${q.var}` },
        h('p', { class: 'lbl', text: `Your move as ${quantWord(q)}: pick ${q.var}` }),
        [...Array(q.k).keys()].map((v) => h('button', { type: 'button', class: 'btn qg-val', text: String(v), onclick: () => play(v, true) })));
      pick.append(row);
      row.querySelector('button')?.focus();
      announce(fig, `Your move: pick ${q.var}, from 0 to ${q.k - 1}.`);
    } else {
      play(bestMove(cur.st, cur.ast, step, env), false);
    }
  }

  function play(v, mine) {
    const q = cur.st.quantifiers[step];
    env = { ...env, [q.var]: v };
    moves.append(h('li', { class: mine ? 'qg-mine' : 'qg-theirs' },
      h('span', { class: 'g', 'aria-hidden': 'true', text: quantWord(q) }), ` ${mine ? 'You pick' : 'The course picks'} ${q.var} = ${v}`));
    step += 1;
    next();
  }

  function finish() {
    const holds = evalBody(cur.ast, env);
    const truth = value(cur.st, cur.ast);
    const won = (side === 'exists') === holds;
    const vals = Object.entries(env).map(([k, v]) => `${k} = ${v}`).join(', ');
    // replaceChildren turns a null into the text "null": keep only real nodes.
    end.replaceChildren(...[
      h('p', { class: `result ${won ? 'right' : 'wrong'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: won ? '✓' : '✗' }),
        h('span', { text: ` With ${vals}, the body ${holds ? 'holds' : 'fails'}: ${holds ? '∃' : '∀'} wins this game.` })),
      h('p', {}, h('span', { class: 'lbl', text: 'The statement' }), ` is ${truth ? 'true' : 'false'}: ${truth ? '∃ has an answer to every pick ∀ can make' : '∀ has a pick that ∃ cannot answer'}.`),
      cur.st.feedback ? h('p', { class: 'qg-fb' }, glyphs(cur.st.feedback.replace(/`([^`]+)`/g, '$1'))) : null,
      h('p', { class: 'muted small' }, 'CI checks this in Lean with ', h('code', {}, glyphs(toLean(cur.st, cur.ast).example)), '.'),
      h('p', { class: 'muted small', text: closingAdvice(side, truth, won) }),
    ].filter(Boolean));
    again.hidden = false;
    announce(fig, `${won ? 'You won.' : 'You lost.'} The statement is ${truth ? 'true' : 'false'}.`);
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const g = form.querySelector(`input[name="${name}"]:checked`);
    if (!g) { msg.textContent = 'Pick true or false first, then play.'; return; }
    side = g.value === 'true' ? 'exists' : 'forall';
    env = {}; step = 0;
    moves.replaceChildren(); end.replaceChildren();
    form.hidden = true;
    board.hidden = false;
    announce(fig, `You play ${side === 'exists' ? '∃' : '∀'}; the course plays ${side === 'exists' ? '∀' : '∃'}.`);
    next();
  });

  // "Play again" appears once a game has ended (open-site-fixer §17).
  const again = h('button', { type: 'button', class: 'again', text: 'Play again', hidden: true });
  again.addEventListener('click', () => { choose(); sel.focus(); });
  sel.addEventListener('change', choose);
  const rules = h('p', { class: 'muted small', text: '∀ picks, ∃ answers, in the order the statement names them. ∃ wins when the body holds for the values picked.' });
  const live = h('div', { class: 'lab-live qg-live' }, h('div', { class: 'lab-ctl' }, sel), shown, domain, rules, form, board, again);
  stat.replaceWith(live);
  choose();
  announce(fig, 'Choose a statement, say whether it is true, then play the side your answer backs.');
}
