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
  // ε–N mode (DECISIONS/open-35-engine-and-site §1): a sequence of rationals, played on the threshold side.
  if (data.mode === 'eps-n') return import('./epsn.js').then((m) => mountEps(fig, data, api, m));
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const items = data.statements.map((st) => ({ st, ast: parseBody(st.body).ast }));
  const name = `qg-${fig.id}`;
  let cur = items[0];
  let side = null;      // 'forall' | 'exists': the learner's side
  let env = {};
  let step = 0;
  let last = null;      // the previous play's values on this statement, so a replay varies ∀'s pick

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
      play(courseMove(), false);
    }
  }

  // The course's move: its best one. When ∀ has no winning pick (the statement is true), a replay
  // picks the value that breaks the reader's previous answers, so ∃ must find a new one (Phase 5:
  // ∀ always picked 0).
  function courseMove() {
    const q = cur.st.quantifiers[step];
    const best = bestMove(cur.st, cur.ast, step, env);
    if (q.q !== 'forall' || !last || value(cur.st, cur.ast, step + 1, { ...env, [q.var]: best }) === false) return best;
    const vals = [...Array(q.k).keys()];
    const rest = Object.fromEntries(Object.entries(last).filter(([k]) => !(k in env) && k !== q.var));
    const breaks = vals.find((v) => v !== last[q.var] && !evalBody(cur.ast, { ...env, ...rest, [q.var]: v }));
    return breaks ?? vals.find((v) => v !== last[q.var]) ?? best;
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
      h('p', {}, h('span', { class: 'lbl', text: 'Lean’s verdict for the statement' }), ` ${truth ? 'true' : 'false'} (decide): ${truth ? '∃ has an answer to every pick ∀ can make' : '∀ has a pick that ∃ cannot answer'}. One play shows one line of the game; the verdict covers every line.`),
      cur.st.feedback ? h('p', { class: 'qg-fb' }, glyphs(cur.st.feedback.replace(/`([^`]+)`/g, '$1'))) : null,
      h('p', { class: 'muted small' }, 'CI checks this in Lean with ', h('code', {}, glyphs(toLean(cur.st, cur.ast).example)), '.'),
      h('p', { class: 'muted small', text: closingAdvice(side, truth, won) }),
    ].filter(Boolean));
    again.hidden = false;
    last = env;
    announce(fig, `${won ? 'You won this play.' : 'You lost this play.'} Lean’s verdict for the statement: ${truth ? 'true' : 'false'} (decide).`);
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
  sel.addEventListener('change', () => { last = null; choose(); });
  const rules = h('p', { class: 'muted small', text: '∀ picks, ∃ answers, in the order the statement names them. ∃ wins when the body holds for the values picked.' });
  const live = h('div', { class: 'lab-live qg-live' }, h('div', { class: 'lab-ctl' }, sel), shown, domain, rules, form, board, again);
  stat.replaceWith(live);
  choose();
  announce(fig, 'Choose a statement, say whether it is true, then play the side your answer backs.');
}

/**
 * ε–N mode: the course names a tolerance ε, the learner answers with a threshold N, and the lab looks
 * for an n ≥ N where |a(n) − L| ≥ ε (epsn.js findFailure). A claim's truth is the course theorem the
 * fixture names; the search can refute an N, never prove one.
 */
function mountEps(fig, data, api, E) {
  const { h, glyphs, announce } = api;
  const stat = fig.querySelector('.lab-static');
  const items = data.fixtures.map((f) => ({ f, ast: E.parseSeq(f.seq).ast, limit: E.parseRat(f.limit), eps: (f.eps || E.DEFAULT_EPS).map(E.parseRat) }));
  const name = `qe-${fig.id}`;
  let cur = items[0];
  let round = 0;
  let wins = 0;
  const sel = h('select', { class: 'btn qg-sel', 'aria-label': 'Choose a sequence' }, items.map((it, k) => h('option', { value: String(k), text: it.f.title })));
  const shown = h('p', { class: 'qg-stmt' });
  const note = h('p', { class: 'muted small' });
  const guess = h('fieldset', { class: 'conf' }, h('legend', { text: 'Before you play: does the sequence tend to this limit?' }),
    [['true', 'Yes: every ε has an N that works'], ['false', 'No: some ε defeats every N']].map(([v, t]) => h('label', { class: 'opt' }, h('input', { type: 'radio', name, value: v }), t)));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  const form = h('form', { class: 'commit-form', novalidate: true }, guess, h('button', { type: 'submit', class: 'btn primary', text: 'Play' }), msg);
  const moves = h('ol', { class: 'qg-moves' });
  const nIn = h('input', { type: 'text', inputmode: 'numeric', class: 'num-in', autocomplete: 'off', 'aria-label': 'Your N' });
  const nForm = h('form', { class: 'qg-pick', novalidate: true }, h('label', { class: 'lbl', text: 'Your N' }), h('div', { class: 'lab-ctl' }, nIn, h('button', { type: 'submit', class: 'btn', text: 'Answer' })));
  const end = h('div', { class: 'qg-end' });
  const board = h('div', { class: 'qg-board', hidden: true }, moves, nForm, end);
  const again = h('button', { type: 'button', class: 'again', text: 'Play again', hidden: true });
  let predicted = null;

  const a = (n) => E.show(E.evalSeq(cur.ast, n));
  function choose() {
    cur = items[Number(sel.value)];
    shown.replaceChildren(h('span', { class: 'lbl', text: 'Claim' }), ' ', h('code', {}, glyphs(`a(n) = ${cur.f.seq} tends to ${cur.f.limit}`)));
    note.textContent = `a(0) = ${a(0)}, a(1) = ${a(1)}, a(2) = ${a(2)}, a(3) = ${a(3)}. ${cur.f.note || ''}`;
    form.hidden = false; form.reset(); board.hidden = true; again.hidden = true; msg.textContent = '';
  }
  function ask() {
    const eps = cur.eps[round];
    moves.append(h('li', { class: 'qg-theirs' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '∀' }), ` The course picks ε = ${E.show(eps)}.`));
    nForm.hidden = false;
    nIn.value = '';
    nIn.focus();
    announce(fig, `The course picks epsilon ${E.show(eps)}. Answer with N.`);
  }
  function finish(lost) {
    nForm.hidden = true;
    const truth = String(cur.f.claim) === 'true';
    const [file, thm] = String(cur.f.proof).split('#');
    end.replaceChildren(...[
      h('p', { class: `result ${lost ? 'wrong' : 'right'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: lost ? '✗' : '✓' }),
        h('span', { text: lost ? ' An n beyond your N broke the tolerance: the course wins this game.' : ` Your N held for each of the ${wins} tolerances the course tried, as far as the lab looked.` })),
      h('p', {}, h('span', { class: 'lbl', text: 'The claim' }), ` is ${truth ? 'true' : 'false'}: ${truth ? 'every ε has an N that works' : 'some ε defeats every N'}. Your prediction was ${predicted === truth ? 'right' : 'wrong'}.`),
      cur.f.feedback ? h('p', { class: 'qg-fb' }, glyphs(cur.f.feedback.replace(/`([^`]+)`/g, '$1'))) : null,
      h('p', { class: 'muted small' }, 'The lab only searches for an n that breaks your N. Lean proves the claim for every ε and every n: ', h('code', { text: thm }), ' in ', h('code', { text: file }), '.'),
    ].filter(Boolean));
    again.hidden = false;
    announce(fig, `${lost ? 'You lost.' : 'You won.'} The claim is ${truth ? 'true' : 'false'}.`);
  }
  nForm.addEventListener('submit', (e) => {
    e.preventDefault();
    const v = nIn.value.trim();
    if (!/^\d{1,15}$/.test(v)) { announce(fig, 'N is a whole number, at most 15 digits.'); return; }
    const eps = cur.eps[round];
    moves.append(h('li', { class: 'qg-mine' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '∃' }), ` You answer N = ${v}.`));
    const bad = E.findFailure(cur.ast, cur.limit, eps, v);
    if (bad) {
      moves.append(h('li', { class: 'qg-theirs' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '∀' }), ' The course picks n = ', h('code', { text: String(bad.n) }),
        `: |a(n) − ${cur.f.limit}| = ${E.show(bad.gap)}, which is not below ε = ${E.show(eps)}.`));
      finish(true);
      return;
    }
    wins += 1;
    moves.append(h('li', { class: 'qg-mine' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '✓' }), ` No n the lab tried from ${v} on breaks |a(n) − ${cur.f.limit}| < ${E.show(eps)}.`));
    round += 1;
    if (round < cur.eps.length) ask(); else finish(false);
  });
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const g = form.querySelector(`input[name="${name}"]:checked`);
    if (!g) { msg.textContent = 'Pick yes or no first, then play.'; return; }
    predicted = g.value === 'true';
    round = 0; wins = 0;
    moves.replaceChildren(); end.replaceChildren();
    form.hidden = true; board.hidden = false;
    ask();
  });
  again.addEventListener('click', () => { choose(); sel.focus(); });
  sel.addEventListener('change', choose);
  const rules = h('p', { class: 'muted small', text: 'The course names a tolerance ε; you answer with N; the course then looks for an n ≥ N where a(n) is ε or more away from the limit. You win a round when it finds none.' });
  stat.replaceWith(h('div', { class: 'lab-live qg-live' }, h('div', { class: 'lab-ctl' }, sel), shown, note, rules, form, board, again));
  choose();
  announce(fig, 'Choose a sequence, say whether it tends to its limit, then answer each tolerance with an N.');
}
