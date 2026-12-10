// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Proof Theater: the generated Infoview stepper (AUTHORING §10.4). Data: generated/states only,
// or the learner's own .prove-out/proof-states.json, parsed in a Worker and never uploaded.
// Left: the source with the current tactic marked. Right: the goals exactly as Lean printed
// them. Position 0 is the state before the first tactic; position k is the state after step k.

import { parseStates, stepDelta, stepTree, shownGoals, theoremTally } from './state-parse.js';

export function mount(fig, data, api) {
  const { h, glyphs, goalList, badge, messages, announce, typing } = api;
  const stat = fig.querySelector('.lab-static');
  const srcWrap = stat.querySelector('.pt-srcwrap');
  const openBox = fig.querySelector('.pt-open');
  let decls = [];
  let decl = null;
  let tally = [];
  let tree = [];
  let glosses = {};
  let pos = 0;
  let predict = false;
  let pending = false; // in predict mode: the after-state stays hidden until the learner commits
  let showAll = false;
  let caseFilter = '';
  let query = '';

  const counter = h('span', { class: 'lbl pt-count', 'aria-live': 'off' });
  const prevB = h('button', { type: 'button', class: 'btn', text: '← Previous' });
  const nextB = h('button', { type: 'button', class: 'btn', text: 'Next →' });
  const predictCb = h('input', { type: 'checkbox' });
  const allCb = h('input', { type: 'checkbox' });
  const caseSel = h('select', { class: 'btn pt-case', 'aria-label': 'Show goals from one case' });
  const search = h('input', { type: 'search', class: 'num-in pt-search', placeholder: 'Find a hypothesis', 'aria-label': 'Find a hypothesis (press / to focus)' });
  // pt-decl undoes the capitals of .btn: Lean names are case-sensitive.
  const declSel = h('select', { class: 'btn pt-decl', 'aria-label': 'Declaration', hidden: true });
  const tac = h('p', { class: 'pt-tac' });
  const delta = h('p', { class: 'pt-delta delta' });
  const ivBox = h('div', { class: 'pt-iv', 'aria-live': 'polite' });
  const legend = h('p', { class: 'pt-legend muted small' });
  // The source pane folds away; under about 600 px it starts closed so the Infoview stays near the
  // controls (DECISIONS/open-11-theater-after-error §2).
  const srcFold = h('details', { class: 'pt-srcfold' }, h('summary', { class: 'lbl', text: 'Source' }));
  const rail = h('ol', { class: 'pt-rail', 'aria-label': 'Steps' });
  const left = h('div', { class: 'pt-left' });
  const live = h('div', { class: 'lab-live pt-live', tabindex: '0', role: 'group', 'aria-label': 'Proof Theater. Left and right arrows step through the proof; Enter shows every hypothesis; slash finds a hypothesis.' },
    h('div', { class: 'lab-ctl' }, prevB, nextB, counter, declSel),
    h('div', { class: 'lab-ctl pt-opts' },
      h('label', { class: 'tt-check' }, predictCb, 'Predict mode'),
      h('label', { class: 'tt-check' }, allCb, 'Show all hypotheses'), caseSel, search),
    h('div', { class: 'pt-grid' }, left, h('div', { class: 'pt-right' }, tac, delta, ivBox, legend)), rail);

  const steps = () => decl.steps;
  const shortName = (n) => String(n || '').split('.').pop();
  // An alt step shows the state its case starts from, a block step the cases it opens (open-24-theater-alt-steps).
  const goalsAt = (k) => shownGoals(steps(), tree, k);
  const info = (k) => (k ? tree[k - 1] : null);
  // "No goals left" only when the whole theorem has none (a closed case is not a proved theorem).
  const words = (s, k, t) => stepDelta(s, info(k)).words.map((w) => (w === 'goal closed, no goals left' && (t.failed || t.open) ? 'case closed' : w));
  const ivLabel = (k) => (caseFilter ? ['Goals in case ', h('code', {}, caseFilter)] : k === 0 ? 'Goals at the start' : info(k).alt ? 'Goals as this case starts' : info(k).block ? 'Cases this block opens' : 'Goals after this step');

  function scrollTo(line) {
    const pre = line && line.closest('pre');
    if (!pre) return;
    const top = line.offsetTop - pre.clientHeight / 3;
    pre.scrollTo({ top: Math.max(0, top), behavior: api.reduced() ? 'auto' : 'smooth' });
  }

  function paintSource() {
    if (!srcWrap) return;
    srcWrap.querySelectorAll('.ln.cur').forEach((l) => l.classList.remove('cur'));
    const s = pos ? steps()[pos - 1] : null;
    if (!s || !s.range) return;
    let first = null;
    for (let n = s.range[0]; n <= s.range[2]; n++) {
      const l = srcWrap.querySelector(`.ln[data-line="${n}"]`);
      if (l) { l.classList.add('cur'); first = first || l; }
    }
    scrollTo(first);
  }

  // The declaration's own first line (theorem, lemma, def, example …), else its first step's line.
  function declLine() {
    if (!srcWrap) return null;
    const name = shortName(decl.decl);
    const at = steps().find((x) => x.range)?.range[0] ?? Infinity;
    const lines = [...srcWrap.querySelectorAll('.ln[data-line]')].filter((l) => Number(l.dataset.line) <= at);
    const head = new RegExp(`\\b(theorem|lemma|def|example|instance|abbrev)\\s+(\\S+\\.)?${name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?![\\w'.])`);
    return lines.reverse().find((l) => head.test(l.textContent)) || srcWrap.querySelector(`.ln[data-line="${at}"]`);
  }

  function setDecl(d) {
    decl = d;
    tree = stepTree(decl.steps);
    tally = theoremTally(decl.steps, tree);
    declSel.value = String(decls.indexOf(d));
  }

  function filterGoals(gs) {
    return caseFilter ? gs.filter((g) => (g.case || '') === caseFilter) : gs;
  }

  const t0 = () => tally[pos] || { open: 0, failed: 0, notRun: false };

  function paintIv() {
    const s = pos ? steps()[pos - 1] : null;
    // A question needs a step to ask about: at the start state there is none (Phase 5: switching
    // declaration after Next in Predict mode read s.tactic with s = null and blanked the Infoview).
    if (pending && !s) pending = false;
    const gs = goalsAt(pos);
    const t = t0();
    ivBox.replaceChildren();
    if (pending) {
      // The count asked for is what the Infoview shows: inside a · block, that case's goals only.
      const ask = h('div', { class: 'pt-ask' }, h('p', { class: 'prompt' }, 'How many goals will the Infoview show after ', h('code', {}, glyphs(s.tactic.split('\n')[0])), '?'),
        h('p', { class: 'muted small', text: s.before[0]?.case ? `Count the goals of the case you are in (case ${s.before[0].case}), as the Infoview shows them, not every goal of the theorem.` : 'Count the goal cards the Infoview shows.' }));
      const row = h('div', { class: 'conf' });
      for (let n = 0; n <= 4; n++) {
        row.append(h('button', { type: 'button', class: 'btn', text: n === 4 ? '4 or more' : String(n), onclick: () => reveal(n) }));
      }
      ask.append(row);
      ivBox.append(ask);
      delta.replaceChildren();
      return;
    }
    const shown = filterGoals(gs);
    if (t.notRun) ivBox.append(h('p', { class: 'iv-fail notrun' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '–' }), ' Not run: the step above failed.'));
    else if (!gs.length && t.failed && !s?.failed) ivBox.append(h('p', { class: 'iv-fail' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '✗' }), ' This case is closed; the theorem has a failed case.'));
    else ivBox.append(goalList(shown, ivLabel(pos)));
    if (t.failed || t.open !== gs.length) ivBox.append(h('p', { class: 'pt-whole muted small', text: `The whole theorem: ${t.failed ? `${t.failed} case${t.failed === 1 ? '' : 's'} failed, ` : ''}${t.open} goal${t.open === 1 ? '' : 's'} open.` }));
    if (s?.anchor && glosses[s.anchor]) ivBox.append(h('p', { class: 'pt-gloss' }, h('span', { class: 'lbl', text: 'In words' }), ` ${glosses[s.anchor]}`));
    if (caseFilter && shown.length < gs.length) ivBox.append(h('p', { class: 'muted small', text: `${gs.length - shown.length} other goal${gs.length - shown.length > 1 ? 's' : ''} hidden by the case filter.` }));
    if (s?.failed) ivBox.prepend(h('p', { class: 'iv-fail' }, h('span', { class: 'g', 'aria-hidden': 'true', text: '✗' }), ' This step failed; the goals stay as they were.'));
    const m = s ? messages(s.messages) : null;
    if (m) ivBox.append(m);
    ivBox.querySelectorAll('.iv-inst').forEach((l) => { l.hidden = !showAll; });
    if (query) {
      let hits = 0;
      ivBox.querySelectorAll('.iv-l').forEach((l) => { const hit = l.textContent.toLowerCase().includes(query); l.classList.toggle('hit', hit && !l.classList.contains('iv-tgt')); if (hit) hits++; });
      announce(fig, `${hits} line${hits === 1 ? '' : 's'} match "${query}".`);
    }
    const text = gs.map((g) => g.text).join('\n');
    const notes = [];
    if (/✝/.test(text)) notes.push('✝ marks a name Lean made up; you cannot type it.');
    if (gs.some((g) => g.case)) notes.push('“case …” says which branch a goal came from.');
    if (/\?_/.test(text)) notes.push('?_ is a hole that became a goal.');
    legend.textContent = notes.join(' ');
    delta.replaceChildren(...(s ? words(s, pos, t).map((w) => h('span', {}, glyphs(w))) : []));
  }

  function reveal(n) {
    pending = false;
    const s = steps()[pos - 1];
    const real = goalsAt(pos).length;
    const said = n >= 4 && real >= 4 ? real : n;
    const t = t0();
    paint(false);
    announce(fig, `You said ${n >= 4 ? '4 or more' : n}. The Infoview shows ${real}. ${said === real ? 'Right.' : 'Count the cards.'}${t.open !== real || t.failed ? ` The whole theorem has ${t.open} open${t.failed ? ` and ${t.failed} failed` : ''}.` : ''} ${s.tactic.split('\n')[0]}.`);
  }

  function paintCases() {
    const tags = [...new Set(steps().flatMap((s) => [...s.before, ...s.after]).map((g) => g.case).filter(Boolean))];
    caseSel.replaceChildren(h('option', { value: '', text: 'All cases' }), ...tags.map((t) => h('option', { value: t, text: `case ${t}` })));
    caseSel.hidden = !tags.length;
    caseSel.value = tags.includes(caseFilter) ? caseFilter : '';
    caseFilter = caseSel.value;
  }

  function paintRail() {
    rail.replaceChildren(h('li', {}, h('button', { type: 'button', class: 'pt-go', 'data-k': '0' }, h('span', { class: 'pt-n', text: 'Start' }), h('span', { class: 'pt-a', text: shortName(decl.decl) }))),
      ...steps().map((s, k) => h('li', {}, h('button', { type: 'button', class: `pt-go${s.failed ? ' failed' : ''}${tally[k + 1]?.notRun ? ' notrun' : ''}`, 'data-k': String(k + 1) },
        h('span', { class: 'pt-n', text: `Step ${k + 1}` }), h('code', { class: 'pt-a' }, glyphs(s.tactic.split('\n')[0])), badge(s.label)))));
    rail.querySelectorAll('.pt-go').forEach((b) => b.addEventListener('click', () => go(Number(b.dataset.k), true)));
  }

  function paint(speak) {
    const n = steps().length;
    counter.replaceChildren(...(pos === 0 ? ['Start of ', h('code', {}, shortName(decl.decl)), ` · ${n} steps`] : [`Step ${pos} of ${n}`]));
    prevB.disabled = pos === 0;
    nextB.disabled = pos === n;
    const s = pos ? steps()[pos - 1] : null;
    tac.replaceChildren(...(s ? [h('span', { class: 'lbl', text: s.range ? `Line ${s.range[0]}` : 'Tactic' }), ' ', h('code', {}, glyphs(s.tactic)), ' ', badge(s.label) || ''] : [h('span', { class: 'lbl' }, h('code', {}, decl.decl))]));
    rail.querySelectorAll('.pt-go').forEach((b) => { const cur = Number(b.dataset.k) === pos; b.classList.toggle('cur', cur); if (cur) b.setAttribute('aria-current', 'step'); else b.removeAttribute('aria-current'); });
    paintSource();
    paintIv();
    if (speak && !pending) {
      const gs = goalsAt(pos);
      const t = t0();
      const said = s ? words(s, pos, t).join(', ') : '';
      const whole = t.failed || t.open !== gs.length ? ` The whole theorem: ${t.failed ? `${t.failed} failed, ` : ''}${t.open} open.` : '';
      announce(fig, pos === 0 ? `Start of ${shortName(decl.decl)}: ${gs.length} goal${gs.length === 1 ? '' : 's'}.` : `Step ${pos}: ${s.tactic.split('\n')[0]}. ${said ? said + '. ' : ''}${gs.length} goal${gs.length === 1 ? '' : 's'} in view.${whole}`);
    }
  }

  function go(k, speak) {
    const n = steps().length;
    const to = Math.max(0, Math.min(n, k));
    pending = predict && to === pos + 1 && to > 0;
    pos = to;
    paint(speak);
  }

  prevB.addEventListener('click', () => go(pos - 1, true));
  nextB.addEventListener('click', () => go(pos + 1, true));
  predictCb.addEventListener('change', () => { predict = predictCb.checked; pending = false; paint(false); announce(fig, predict ? 'Predict mode: each Next asks how many goals Lean will show before revealing them.' : 'Predict mode off.'); });
  allCb.addEventListener('change', () => { showAll = allCb.checked; paintIv(); });
  caseSel.addEventListener('change', () => { caseFilter = caseSel.value; paintIv(); });
  search.addEventListener('input', () => { query = search.value.trim().toLowerCase(); paintIv(); });
  declSel.addEventListener('change', () => { setDecl(decls[Number(declSel.value)]); pos = 0; pending = false; paintCases(); paintRail(); paint(true); scrollTo(declLine()); });
  live.addEventListener('keydown', (e) => {
    if (e.altKey || e.ctrlKey || e.metaKey) return;
    if (e.key === '/' && !typing(e.target)) { e.preventDefault(); search.focus(); return; }
    if (typing(e.target)) return;
    if (e.key === 'ArrowRight') { e.preventDefault(); go(pos + 1, true); }
    if (e.key === 'ArrowLeft') { e.preventDefault(); go(pos - 1, true); }
    if (e.key === 'Home') { e.preventDefault(); go(0, true); }
    if (e.key === 'End') { e.preventDefault(); go(steps().length, true); }
    if (e.key === 'Enter' && (e.target === live || e.target.classList.contains('iv-text'))) { e.preventDefault(); allCb.checked = !allCb.checked; showAll = allCb.checked; paintIv(); }
  });

  // `pick` names the declaration to open on (model=<key>#<decl>, written into the lab data at build
  // time); without it, or when the file has no such declaration, the first one (open-22-02-requests §4).
  function use(parsed, source, label, gl, pick) {
    decls = parsed.decls.filter((d) => d.steps.length);
    declSel.replaceChildren(...decls.map((d, k) => h('option', { value: String(k), text: d.decl })));
    declSel.hidden = decls.length < 2;
    setDecl((pick && decls.find((d) => d.decl === pick || d.decl.endsWith('.' + pick))) ?? decls[0]);
    glosses = gl || {};
    pos = 0;
    pending = false;
    left.replaceChildren();
    if (source && srcWrap) {
      srcFold.open = !window.matchMedia('(max-width: 600px)').matches;
      // One label: the fold's summary names the file; the static view's own label goes.
      const lblP = srcWrap.querySelector(':scope > p.lbl');
      const path = lblP && lblP.querySelector('code');
      if (path) srcFold.querySelector('summary').append(' ', path);
      if (lblP) lblP.remove();
      srcFold.append(srcWrap);
      left.append(srcFold);
    } else if (source) left.append(h('p', { class: 'muted small', text: 'No source text.' }));
    else left.append(h('p', { class: 'muted small', text: `${label}: the file has no source text, so only the tactics are shown.` }));
    paintCases();
    paintRail();
    paint(false);
  }

  const parsed = parseStates(data);
  if (!parsed.ok) { announce(fig, 'This proof could not be read. The static view is still here.'); return; }
  stat.replaceWith(live);
  use(parsed, true, data.decl, data.glosses, data.decl);
  if (decl !== decls[0]) requestAnimationFrame(() => scrollTo(declLine()));
  announce(fig, `Proof Theater loaded: ${decl.decl}, ${steps().length} steps${decls.length > 1 ? `, one of ${decls.length} declarations` : ''}. Use the arrow keys to step.`);

  // Your own proof: .prove-out/proof-states.json, parsed in a Worker (5 MB cap, never uploaded).
  if (openBox && window.Worker) {
    const msg = h('p', { class: 'pt-msg', role: 'status', 'aria-live': 'polite' });
    const input = h('input', { type: 'file', accept: '.json,application/json' });
    const back = h('button', { type: 'button', class: 'btn', text: 'Back to the lesson’s proof', hidden: true });
    const drop = h('div', { class: 'pt-drop' }, h('p', { text: 'Drop proof-states.json here, or' }), h('label', { class: 'filebtn btn' }, 'Choose a file', input), back, msg);
    openBox.append(drop);
    const read = (file) => {
      if (!file) return;
      if (file.size > 5 * 1024 * 1024) { msg.textContent = 'That file is larger than 5 MB.'; return; }
      const w = new Worker(new URL('./state-worker.js', import.meta.url), { type: 'module' });
      const timer = setTimeout(() => { w.terminate(); msg.textContent = 'Reading the file took too long.'; }, 10000);
      w.onmessage = (ev) => {
        clearTimeout(timer);
        w.terminate();
        const r = ev.data;
        if (!r || !r.ok) { msg.textContent = `Could not read it: ${(r && r.errors || ['unknown problem']).slice(0, 3).join('; ')}`; return; }
        use(r, false, file.name);
        back.hidden = false;
        msg.textContent = `Showing ${file.name}: ${r.decls.length} declaration${r.decls.length === 1 ? '' : 's'}.${r.errors.length ? ` ${r.errors.length} warning${r.errors.length === 1 ? '' : 's'}: ${r.errors[0]}` : ''}`;
        announce(fig, msg.textContent);
      };
      w.onerror = () => { clearTimeout(timer); w.terminate(); msg.textContent = 'Could not read that file.'; };
      file.text().then((t) => w.postMessage(t)).catch(() => { clearTimeout(timer); w.terminate(); msg.textContent = 'Could not read that file.'; });
    };
    input.addEventListener('change', () => { read(input.files?.[0]); input.value = ''; });
    back.addEventListener('click', () => { use(parsed, true, data.decl, data.glosses, data.decl); back.hidden = true; msg.textContent = ''; });
    for (const ev of ['dragenter', 'dragover']) drop.addEventListener(ev, (e) => { e.preventDefault(); drop.classList.add('over'); });
    for (const ev of ['dragleave', 'drop']) drop.addEventListener(ev, () => drop.classList.remove('over'));
    drop.addEventListener('drop', (e) => { e.preventDefault(); read(e.dataTransfer?.files?.[0]); });
  }
}
