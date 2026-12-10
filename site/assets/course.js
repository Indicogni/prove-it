// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Page behaviour for the course site (ported from the TLA+ course). Everything here enhances
// server-rendered HTML; with JS off, every page still shows its prose, code, reveals, states
// and cards. Storage: one localStorage key, prove-it:v1, every access wrapped (§10.8).

const KEY = 'prove-it:v1';
const BASE = '/learn/prove-it/';
const DAY = 86400000;
const BOXES = [1, 3, 7, 21];

/* ---------------- storage ---------------- */

function fresh() {
  return { lessons: {}, commits: {}, confidence: {}, exercises: {}, hints: {}, review: {}, probes: {}, theme: 'auto', lens: 'both', path: null, via: null, inputHints: false, os: 'unix', imports: [] };
}
function load() {
  const st = fresh();
  try {
    const raw = JSON.parse(localStorage.getItem(KEY) || 'null');
    if (raw && typeof raw === 'object') {
      for (const k of ['lessons', 'commits', 'confidence', 'exercises', 'hints', 'review', 'probes']) if (raw[k] && typeof raw[k] === 'object' && !Array.isArray(raw[k])) st[k] = raw[k];
      if (['auto', 'light', 'dark'].includes(raw.theme)) st.theme = raw.theme;
      if (['code', 'math', 'both'].includes(raw.lens)) st.lens = raw.lens;
      if (typeof raw.path === 'string' && raw.path.length < 40) st.path = raw.path;
      if (typeof raw.via === 'string' && raw.via.length < 40) st.via = raw.via;
      if (typeof raw.inputHints === 'boolean') st.inputHints = raw.inputHints;
      if (raw.os === 'win' || raw.os === 'unix') st.os = raw.os;
      if (Array.isArray(raw.imports)) st.imports = raw.imports;
    }
  } catch { /* blocked or corrupt: start fresh, never throw */ }
  return st;
}
function save(st) {
  try { localStorage.setItem(KEY, JSON.stringify(st)); return true; } catch { return false; }
}
function update(fn) { const st = load(); fn(st); save(st); return st; }

/* ---------------- helpers ---------------- */

const $ = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
function h(tag, props = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === false || v === null || v === undefined) continue;
    if (k === 'class') el.className = v;
    else if (k === 'text') el.textContent = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const c of kids.flat()) if (c !== null && c !== undefined && c !== false) el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  return el;
}
function announce(msg) {
  const live = $('#live');
  if (!live) return;
  live.textContent = '';
  setTimeout(() => { live.textContent = msg; }, 30);
}
// Our own build output (same origin) as DOM nodes, without innerHTML.
function fragment(html) {
  const doc = new DOMParser().parseFromString(`<div>${html}</div>`, 'text/html');
  const f = document.createDocumentFragment();
  for (const n of [...doc.body.firstChild.childNodes]) f.append(document.importNode(n, true));
  return f;
}
async function getJson(path) {
  if (!path.startsWith(BASE)) throw new Error('unexpected path');
  const r = await fetch(path, { credentials: 'same-origin' });
  if (!r.ok) throw new Error(`${r.status}`);
  return r.json();
}
const today = () => Math.floor(Date.now() / DAY);
const fmtDate = (t) => { try { return new Date(t).toISOString().slice(0, 10); } catch { return ''; } };

/* ---------------- theme, lens and input hints ---------------- */

function applyTheme(t) {
  const d = document.documentElement;
  if (t === 'light' || t === 'dark') d.setAttribute('data-theme', t); else d.removeAttribute('data-theme');
  $$('[data-theme-set]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.themeSet === t)));
}
// The lens changes which folds open by default, the order of two-handed examples and lens
// variants, and which skim markers are highlighted. It never hides trunk content (§2.7, §10.3).
function applyLens(l, initial) {
  const d = document.documentElement;
  if (l === 'code' || l === 'math') d.setAttribute('data-lens', l); else d.removeAttribute('data-lens');
  $$('[data-lens-set]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lensSet === l)));
  $$('details.fold.side[data-lens]').forEach((x) => { if (initial || !x.dataset.touched) x.open = x.dataset.lens === l; });
  $$('.lens-time').forEach((x) => {
    if (!x.dataset.orig) x.dataset.orig = x.textContent;
    x.textContent = l === 'code' || l === 'math' ? `${l === 'code' ? 'Code' : 'Math'} lens: about ${x.dataset[l]} min` : x.dataset.orig;
  });
}
function applyHints(on) {
  const d = document.documentElement;
  if (on) d.setAttribute('data-input-hints', ''); else d.removeAttribute('data-input-hints');
  $$('button[data-input-hints]').forEach((b) => b.setAttribute('aria-pressed', String(on)));
}
/**
 * Commands for the reader's system (Phase 5): the course writes ./prove; on Windows, cmd.exe and
 * PowerShell need .\prove.cmd. "Windows" rewrites every command in code and its Copy text.
 */
const WIN_RX = /(^|[\s(;&|])\.\/prove(?=\s|$)/g;
const winForm = (t) => String(t).replace(WIN_RX, '$1.\\prove.cmd');
const osText = new Map();
function applyOs(os) {
  if (!osText.size && os !== 'win') { $$('button[data-os-set]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.osSet === os))); return; }
  if (!osText.size) {
    for (const el of $$('main code, .strip code')) {
      if (el.closest('.win-note')) continue; // the note names both forms
      const w =document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
      for (let n = w.nextNode(); n; n = w.nextNode()) if (n.nodeValue.includes('./prove')) osText.set(n, n.nodeValue);
    }
  }
  for (const [n, orig] of osText) n.nodeValue = os === 'win' ? winForm(orig) : orig;
  $$('button[data-os-set]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.osSet === os)));
}
function initPrefs() {
  const prefs = $('.prefs');
  if (!prefs) return;
  const st = load();
  applyTheme(st.theme);
  applyLens(st.lens, true);
  applyHints(st.inputHints);
  applyOs(st.os);
  // A fold the reader opened or closed keeps its state across lens switches. Only a click on its
  // summary (mouse, Enter or Space) counts: the toggle event also fires, later, for the lens's own
  // changes, which would mark every fold touched after the first switch.
  $$('details.fold.side[data-lens] > summary').forEach((sm) => sm.addEventListener('click', () => { sm.parentElement.dataset.touched = '1'; }));
  prefs.hidden = false;
  // On a phone, theme, lens and input hints sit behind one Settings disclosure; wider, they show.
  const d = $('.prefs-d', prefs);
  if (d) {
    const wide = window.matchMedia('(min-width: 761px)');
    const sync = () => { if (wide.matches) d.open = true; };
    sync();
    if (wide.addEventListener) wide.addEventListener('change', sync);
  }
  $$('[data-theme-set]').forEach((b) => b.addEventListener('click', () => {
    const t = b.dataset.themeSet;
    update((s) => { s.theme = t; });
    applyTheme(t);
    announce(`Theme: ${t}`);
  }));
  $$('[data-lens-set]').forEach((b) => b.addEventListener('click', () => {
    const l = b.dataset.lensSet;
    update((s) => { s.lens = l; });
    applyLens(l, false);
    announce(l === 'both' ? 'Lens: both. Examples in their written order.' : `Lens: ${l}. ${l === 'code' ? 'Code' : 'Math'} examples first; matching sidebars open.`);
  }));
  $$('[data-os-set]').forEach((b) => b.addEventListener('click', () => {
    const o = b.dataset.osSet;
    update((s) => { s.os = o; });
    applyOs(o);
    announce(o === 'win' ? 'Commands shown for Windows: .\\prove.cmd' : 'Commands shown for Linux, macOS and Codespaces: ./prove');
  }));
  $$('button[data-input-hints]').forEach((b) => b.addEventListener('click', () => {
    const on = !load().inputHints;
    update((x) => { x.inputHints = on; });
    applyHints(on);
    announce(on ? 'Input hints shown next to each glyph' : 'Input hints hidden');
  }));
}

/* ---------------- copy buttons and strip ---------------- */

async function copyText(text) {
  try { await navigator.clipboard.writeText(text); return true; } catch {
    const ta = h('textarea', { class: 'vh', 'aria-hidden': 'true' });
    ta.value = text;
    document.body.append(ta);
    ta.select();
    let ok = false;
    try { ok = document.execCommand('copy'); } catch { ok = false; }
    ta.remove();
    return ok;
  }
}
function initCopy() {
  $$('button.copy').forEach((b) => {
    b.hidden = false;
    b.addEventListener('click', async () => {
      const box = b.closest('.code, .out');
      const raw = b.dataset.copy ?? box?.querySelector('pre')?.dataset.src ?? '';
      const text = load().os === 'win' ? winForm(raw) : raw;
      const ok = await copyText(text);
      const was = b.textContent;
      b.textContent = ok ? 'Copied' : 'Press Ctrl+C';
      announce(ok ? 'Copied to the clipboard' : 'Copy failed; select the text instead');
      setTimeout(() => { b.textContent = was; }, 1600);
    });
  });
  const strip = $('.strip');
  const tog = strip && $('.strip-toggle', strip);
  if (tog) {
    tog.hidden = false;
    const set = (collapsed) => {
      strip.classList.toggle('collapsed', collapsed);
      tog.setAttribute('aria-expanded', String(!collapsed));
      tog.textContent = collapsed ? 'Show' : 'Hide';
    };
    set(window.matchMedia('(max-width: 760px)').matches);
    tog.addEventListener('click', () => set(!strip.classList.contains('collapsed')));
  }
}

/* ---------------- commits ---------------- */

// A copy of site/lib/md.mjs bandOf: bands by distance, so a negative answer reads the same way
// (low: below by more than half its size; high: above by more than its size; open-33-02-requests §3).
function bandFor(guess, answer) {
  if (guess === answer) return 'exact';
  const d = Math.abs(guess - answer), m = Math.abs(answer);
  if (d <= m * 0.1) return 'close';
  if (guess < answer && d > m / 2) return 'low';
  if (guess > answer && d > m) return 'high';
  return 'other';
}
const BAND_WORD = { exact: 'Exactly right.', close: 'Close: within 10 %.', low: 'Too low.', high: 'Too high.', other: 'Not quite.' };

function confValue(v, box) {
  if (v !== 'guess') return Number(v);
  const k = box ? $$('.choices li', box).length : 0;
  return k ? Math.round(100 / k) / 100 : 0.5;
}
const confWord = (c) => (c === '?' ? 'confidence not recorded' : c < 1 ? 'guessing' : `at ${c} %`);

function initCommit(box) {
  const lesson = box.dataset.lesson || '';
  const cid = box.dataset.commit;
  const key = `${lesson}:${cid}`;
  const kind = box.dataset.kind;
  const answers = $('.commit-answers', box);
  const reveals = $$(`.reveal[data-reveal-for="${CSS.escape(cid)}"]`, box.closest('article') || document);
  const choices = $('.choices', box);
  const hide = () => { answers.hidden = true; reveals.forEach((r) => { r.hidden = true; }); };
  hide();

  const form = h('form', { class: 'commit-form', novalidate: true });
  const legendId = `${key.replace(/[^a-z0-9]/gi, '-')}-l`;
  if (kind === 'choice' && choices) {
    const fs = h('fieldset', {}, h('legend', { id: legendId, text: 'Your answer' }));
    $$('li', choices).forEach((li) => {
      const ct = $('.ct', li).cloneNode(true);
      fs.append(h('label', { class: 'opt' }, h('input', { type: 'radio', name: `c-${key}`, value: li.dataset.choice }), $('.ck', li).cloneNode(true), ct));
    });
    form.append(fs);
    choices.hidden = true;
  } else {
    const id = `${legendId}-n`;
    form.append(h('fieldset', {}, h('legend', { text: 'Your answer' }),
      h('label', { for: id, class: 'vh', text: 'Your answer, a whole number' }),
      h('input', { id, class: 'num-in', type: 'text', inputmode: 'numeric', autocomplete: 'off', pattern: '-?[0-9,]*' })));
    const nh = $('.numhint', box);
    if (nh) nh.hidden = true;
  }
  const conf = h('fieldset', { class: 'conf' }, h('legend', { text: 'How sure are you?' }));
  // "Guessing" is recorded as 1/k for k options, or 0.5 for a number; calibration uses only 60/75/90 (§3.1).
  conf.append(h('label', { class: 'opt' }, h('input', { type: 'radio', name: `k-${key}`, value: 'guess' }), 'Guessing'));
  for (const c of [60, 75, 90]) conf.append(h('label', { class: 'opt' }, h('input', { type: 'radio', name: `k-${key}`, value: String(c) }), `${c} %`));
  form.append(h('fieldset', {}, conf));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  form.append(h('button', { type: 'submit', class: 'btn primary', text: 'Commit' }), msg);
  answers.before(form);

  const result = h('p', { class: 'result', hidden: true });
  const again = h('button', { type: 'button', class: 'again', text: 'Answer again', hidden: true });
  answers.before(result, again);

  function show(rec, conf2, moveFocus) {
    form.hidden = true;
    let picked, right, word;
    if (kind === 'choice') {
      const li = choices && $(`li[data-choice="${CSS.escape(rec.answer)}"]`, choices);
      const letter = li ? $('.ck', li).textContent : rec.answer;
      right = !!rec.correct;
      picked = rec.answer;
      word = `You picked ${letter}, ${confWord(conf2)}. ${right ? 'Correct.' : 'Not this time.'}`;
    } else {
      // With `exact: true` only the exact answer is right; "close" is near but wrong.
      right = rec.band === 'exact' || (rec.band === 'close' && !box.hasAttribute('data-exact'));
      picked = rec.band;
      const bw = rec.band === 'close' && !right ? 'Close, but not exact.' : /^=/.test(rec.band) ? 'Not this time.' : BAND_WORD[rec.band] || '';
      word = `You said ${rec.answer}, ${confWord(conf2)}. ${bw}`;
    }
    result.className = `result ${right ? 'right' : 'wrong'}`;
    result.replaceChildren(h('span', { class: 'g', 'aria-hidden': 'true', text: right ? '✓' : '✗' }), h('span', { text: word }));
    result.hidden = false;
    again.hidden = false;
    answers.hidden = false;
    $$('.feedback [data-for]', answers).forEach((d) => d.classList.toggle('picked', d.dataset.for === picked));
    // A number commit shows the band the learner hit next to the exact explanation (open-site-fixer §16).
    const hit = $('.band-hit', answers);
    if (hit) {
      hit.replaceChildren();
      const d = $$('.other-bands [data-for]', answers).find((x) => x.dataset.for === picked);
      if (d) hit.append(d.cloneNode(true));
    }
    reveals.forEach((r) => { r.hidden = false; });
    box.dispatchEvent(new CustomEvent('committed', { bubbles: true }));
    if (moveFocus) {
      const target = reveals[0] ? $('.reveal-h', reveals[0]) : result;
      if (!reveals[0]) result.setAttribute('tabindex', '-1');
      target.focus();
      announce(`Committed. ${word} The reveal is open${reveals[0] ? ' below' : ''}.`);
    }
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const c = form.querySelector(`input[name="k-${CSS.escape(key)}"]:checked`);
    let rec;
    if (kind === 'choice') {
      const a = form.querySelector(`input[name="c-${CSS.escape(key)}"]:checked`);
      if (!a || !c) { msg.textContent = 'Pick an answer and how sure you are, then commit.'; return; }
      const li = $(`li[data-choice="${CSS.escape(a.value)}"]`, choices);
      rec = { answer: a.value, correct: li.hasAttribute('data-correct') };
    } else {
      const v = $('.num-in', form).value.replace(/[,\s]/g, '');
      if (!/^-?\d+$/.test(v) || !c) { msg.textContent = 'Enter a whole number and pick how sure you are, then commit.'; return; }
      const ans = Number(box.dataset.answer);
      // A per-value band (=3) is matched before the percentage bands.
      const exactly = Number(v) !== ans && $(`.feedback [data-for="=${Number(v)}"]`, answers) ? `=${Number(v)}` : null;
      const band = exactly || bandFor(Number(v), ans);
      const has = $(`.feedback [data-for="${band}"]`, answers) ? band : 'other';
      rec = { answer: Number(v), band: has, correct: band === 'exact' };
    }
    msg.textContent = '';
    rec.at = Date.now();
    const st = update((s) => {
      const prev = s.commits[key];
      rec.first = prev?.first || { answer: rec.answer, correct: rec.correct, at: rec.at };
      rec.attempts = (prev?.attempts || 0) + 1;
      s.commits[key] = rec;
      s.confidence[key] = confValue(c.value, box);
    });
    show(st.commits[key] || rec, confValue(c.value, box), true);
  });
  again.addEventListener('click', () => {
    result.hidden = true;
    again.hidden = true;
    hide();
    form.hidden = false;
    form.reset();
    (form.querySelector('input') || form).focus();
  });
  const st = load();
  if (st.commits[key]) show(st.commits[key], st.confidence[key] || '?', false);
}

/**
 * A later commit opens once the one before it is answered, so its prompt cannot answer the earlier
 * one (DECISIONS/open-00-requests §27). A misconception callout waits for a commit that tests it,
 * as that commit's reveal does (§4.9). Without JavaScript everything shows.
 */
function initCommitOrder() {
  const art = $('article.lesson');
  if (!art) return;
  const lesson = art.dataset.lesson;
  const boxes = $$('.commit[data-commit]', art);
  const answered = (b) => !!load().commits[`${lesson}:${b.dataset.commit}`];
  boxes.forEach((box, k) => {
    if (!k || answered(boxes[k - 1])) return;
    const prev = boxes[k - 1];
    const kids = [...box.children].filter((c) => !c.classList.contains('kicker') && !c.hidden);
    kids.forEach((c) => { c.hidden = true; });
    const note = h('p', { class: 'commit-wait muted', text: `Commit ${box.dataset.commit} opens once you have answered commit ${prev.dataset.commit}.` });
    $('.kicker', box).after(note);
    prev.addEventListener('committed', () => { note.hidden = true; kids.forEach((c) => { c.hidden = false; }); }, { once: true });
  });
  $$('.callout.misc[data-after]', art).forEach((c) => {
    const ids = c.dataset.after.split(' ');
    const testers = boxes.filter((b) => ids.includes(b.dataset.commit));
    if (!testers.length || testers.some(answered)) return;
    c.hidden = true;
    testers.forEach((b) => b.addEventListener('committed', () => { c.hidden = false; }, { once: true }));
  });
}

/* ---------------- hints, exercises, lesson done ---------------- */

function verdictOk(v) { return /^(pass|passed|goal met|met|ok|expected)/i.test(String(v || '')); }
function latestImport(st, id) {
  let best = null;
  for (const imp of st.imports) for (const r of imp.results || []) if (r.id === id && (!best || String(r.at) > String(best.at))) best = r;
  return best;
}
const passedId = (st, id) => { const r = latestImport(st, id); return !!r && verdictOk(r.verdict); };
/**
 * "Passed with help" (§5.2): hint 3 or 4 opened for the item, on these pages or with ./prove hint
 * (an imported ./prove progress row carries the highest level the engine recorded).
 */
function helpedOn(st, id) {
  if ((st.hints[id]?.levels || []).some((l) => l >= 3)) return true;
  return st.imports.some((imp) => (imp.results || []).some((r) => r.id === id && Number(r.hint) >= 3));
}
/**
 * The base path a reader of a path with variants (mastery-math) takes: the one they chose here,
 * else the path of their latest ./prove progress import that is one of the variants, else the first.
 */
function pickVia(st, vias) {
  if (!vias.length) return null;
  if (vias.includes(st.via)) return st.via;
  for (let i = st.imports.length - 1; i >= 0; i--) if (vias.includes(st.imports[i].path)) return st.imports[i].path;
  return vias[0];
}
/** The reader's route from course.json: path, variant, ordered step keys for their lens, gates. */
function routeOf(course, st) {
  const p = (course.paths || []).find((x) => x.name === st.path);
  if (!p || !p.steps) return null;
  const via = p.variants ? pickVia(st, p.variants.map((v) => v.via)) : null;
  const v = via ? p.variants.find((x) => x.via === via) : null;
  const src = v || p;
  return { p, v, steps: src.steps[st.lens] || src.steps.both, gates: src.gates || [], title: v ? `${p.title}, through ${v.title}` : p.title };
}
/** A checkpoint, capstone or drills step is done when each of its groups has a passing imported id. */
const setDone = (st, set) => !!set && (set.done || []).every((g) => g.some((id) => passedId(st, id)));

function initPractice() {
  $$('details.hint').forEach((d) => d.addEventListener('toggle', () => {
    if (!d.open) return;
    const ex = d.dataset.ex, lv = Number(d.dataset.level);
    update((s) => {
      const rec = s.hints[ex] || { levels: [] };
      if (!rec.levels.includes(lv)) rec.levels.push(lv);
      rec.at = Date.now();
      s.hints[ex] = rec;
    });
  }));
  const st = load();
  $$('[data-status-for]').forEach((p) => {
    const id = p.dataset.statusFor;
    const imp = latestImport(st, id);
    if (imp) {
      const ok = verdictOk(imp.verdict);
      const helped = ok && helpedOn(st, id);
      p.replaceChildren(h('span', { class: ok ? 'st-pass' : 'st-fail' }, h('span', { 'aria-hidden': 'true', text: ok ? '✓ ' : '✗ ' }), ok ? (helped ? 'Passed with help' : 'Passed') : `Not yet: ${imp.verdict}`),
        h('span', { class: 'muted', text: ` · imported from ./prove progress${imp.at ? `, ${String(imp.at).slice(0, 10)}` : ''}` }));
      return;
    }
    const cb = h('input', { type: 'checkbox' });
    cb.checked = !!st.exercises[id]?.self;
    cb.addEventListener('change', () => update((s) => { s.exercises[id] = { ...(s.exercises[id] || {}), self: cb.checked, at: Date.now() }; }));
    p.replaceChildren(h('label', {}, cb, 'I finished this ', h('span', { class: 'muted', text: '(self-reported)' })));
  });
  // Browser versions of Essentials practice (§10.6): ungraded, so only ever self-reported.
  $$('[data-browser-for]').forEach((p) => {
    const id = p.dataset.browserFor;
    const cb = h('input', { type: 'checkbox' });
    cb.checked = !!st.exercises[id]?.browser;
    cb.addEventListener('change', () => update((s) => { s.exercises[id] = { ...(s.exercises[id] || {}), browser: cb.checked, at: Date.now() }; }));
    p.replaceChildren(h('label', {}, cb, 'I worked it in the browser ', h('span', { class: 'muted', text: '(self-reported, ungraded)' })));
    p.hidden = false;
  });
  const btn = $('.mark-done');
  if (btn) {
    const id = btn.dataset.lesson;
    const stateEl = $('.done-state');
    const paint = () => {
      const done = !!load().lessons[id]?.done;
      btn.textContent = done ? 'Mark as not done' : 'Mark lesson done';
      btn.classList.toggle('primary', !done);
      stateEl.textContent = done ? '✓ Done' : '';
    };
    btn.hidden = false;
    btn.addEventListener('click', () => {
      update((s) => { const r = s.lessons[id] || {}; r.done = !r.done; r.at = Date.now(); s.lessons[id] = r; });
      paint();
      announce(load().lessons[id]?.done ? 'Lesson marked done' : 'Lesson marked not done');
    });
    paint();
  }
  const art = $('article.lesson');
  if (art) update((s) => { const r = s.lessons[art.dataset.lesson] || {}; r.seen = Date.now(); s.lessons[art.dataset.lesson] = r; });
}

/* ---------------- spaced review ---------------- */

function rate(id, how) {
  return update((s) => {
    const r = s.review[id] || { box: 0 };
    r.box = how === 'got' ? Math.min((r.box ?? 0) + (r.seen ? 1 : 0), 3) : how === 'missed' ? 0 : (r.box ?? 0);
    r.seen = (r.seen || 0) + 1;
    r.due = today() + BOXES[r.box];
    r.last = how;
    s.review[id] = r;
  }).review[id];
}

function rateButtons(id, after) {
  const row = h('div', { class: 'rate', role: 'group', 'aria-label': 'How did you do?' });
  for (const [k, label] of [['got', 'Got it'], ['partly', 'Partly'], ['missed', 'Missed']]) {
    row.append(h('button', { type: 'button', class: 'btn', text: label, onclick: () => {
      const r = rate(id, k);
      row.replaceChildren(h('span', { class: 'muted', text: `Back in ${BOXES[r.box]} day${BOXES[r.box] > 1 ? 's' : ''}.` }));
      announce(`Rated ${label}. This card comes back in ${BOXES[r.box]} days.`);
      if (after) after();
    } }));
  }
  return row;
}

function cardEl(c) {
  const det = h('details', { class: 'card-a' }, h('summary', { text: 'Show answer' }), h('p', {}, fragment(c.a)));
  const art = h('article', { class: 'card', 'data-card': c.id },
    h('p', { class: 'card-k' }, h('span', { class: 'lid', text: c.id }), ' from ', h('a', { href: c.href, text: c.title })),
    h('p', { class: 'card-q' }, fragment(c.q)), det);
  return art;
}

function enhanceCard(art) {
  const det = $('details.card-a', art);
  const id = art.dataset.card;
  if (!det || $('.rate', art)) return;
  const row = rateButtons(id);
  row.hidden = true;
  art.append(row);
  det.addEventListener('toggle', () => { if (det.open) row.hidden = false; });
}

/**
 * RECALL: cards due for review come first; otherwise the author's front-matter cards stay, with
 * each per-lane pair showing the card of the reader's lane. Only a lesson with no front-matter
 * cards uses a fallback, and it counts back along the reader's own route (DECISIONS/open-01-site-recall,
 * open-02-requests §11). A card from this lesson or a later one never shows.
 */
async function initRecall() {
  const box = $('.recall');
  if (!box) return;
  const lesson = $('article.lesson')?.dataset.lesson;
  const st = load();
  let course = null;
  try { course = await getJson(`${BASE}assets/data/course.json`); } catch { /* the author's cards stay */ }
  const path = course?.paths.find((p) => p.name === st.path) || null;
  const fastLane = !!(path && path.fast && st.lens === 'math');
  const laneOf = (cid) => course?.lessons.find((l) => l.id === cid.slice(0, 5))?.lane || 'none';
  $$('.recall-alt', box).forEach((g) => {
    const cs = $$('.card', g);
    // The build names, per path and lens, the card that route took when it skipped the first one.
    let pickMap = {};
    try { pickMap = JSON.parse(g.dataset.pick || '{}'); } catch { pickMap = {}; }
    const picked = st.path ? pickMap[`${st.path} ${st.lens}`] || pickMap[`${st.path} both`] : null;
    const want = (picked && cs.find((c) => c.dataset.card === picked)) || cs.find((c) => (laneOf(c.dataset.card) === 'math-fast') === fastLane) || cs[0];
    cs.forEach((c) => { c.hidden = c !== want; });
  });
  try {
    const cards = await getJson(`${BASE}assets/data/cards.json`);
    const earlier = (c) => c.lesson < lesson;
    let pick = cards.filter((c) => earlier(c) && st.review[c.id] && st.review[c.id].due <= today()).sort((a, b) => st.review[a.id].due - st.review[b.id].due);
    if (!pick.length && !box.dataset.recall && box.dataset.fallback) {
      let fb = {};
      try { fb = JSON.parse(box.dataset.fallback); } catch { fb = {}; }
      const ids = path ? fb[`${path.name} ${st.lens}`] || fb[`${path.name} both`] || [] : [];
      pick = ids.map((id) => cards.find((c) => c.id === id)).filter(Boolean);
    }
    pick = pick.slice(0, 3);
    if (pick.length) box.replaceChildren(...pick.map(cardEl));
  } catch { /* keep the author's cards */ }
  $$('.card', box).forEach(enhanceCard);
}

async function initReviewApp() {
  const app = $('#review-app');
  if (!app) return;
  $$('.cards-all .card').forEach(enhanceCard);
  let cards;
  try { cards = await getJson(app.dataset.cards); } catch { return; }
  const next = () => {
    const st = load();
    const doneLessons = new Set(Object.entries(st.lessons).filter(([, r]) => r.done).map(([id]) => id));
    const due = cards.filter((c) => (st.review[c.id] ? st.review[c.id].due <= today() : doneLessons.has(c.lesson)));
    if (!due.length) {
      app.replaceChildren(h('p', { text: 'Nothing is due today.' }), h('p', { class: 'muted', text: 'Cards from lessons you mark done join the queue.' }));
      return;
    }
    const c = due[0];
    const el = cardEl(c);
    const det = $('details', el);
    const row = rateButtons(c.id, () => setTimeout(next, 700));
    row.hidden = true;
    det.addEventListener('toggle', () => { if (det.open) row.hidden = false; });
    el.append(row);
    app.replaceChildren(h('p', { class: 'muted', text: `${due.length} card${due.length > 1 ? 's' : ''} due today.` }), el);
  };
  next();
}

/* ---------------- course map and chapter pages ---------------- */

async function initMap() {
  const st = load();
  $$('[data-done-for]').forEach((el) => {
    if (st.lessons[el.dataset.doneFor]?.done) el.replaceChildren(h('span', { 'aria-hidden': 'true', text: '✓' }), h('span', { class: 'vh', text: 'done' }));
  });
  $$('li.ch[data-lessons]').forEach((li) => {
    const ids = li.dataset.lessons.split(' ').filter(Boolean);
    const n = ids.filter((id) => st.lessons[id]?.done).length;
    const p = $('[data-prog]', li);
    if (p && n) p.textContent = `${n} of ${ids.length} done`;
  });
  const res = $('[data-resume] .resume-line');
  if (!res) return;
  let course;
  try { course = await getJson(`${BASE}assets/data/course.json`); } catch { return; }
  const byId = new Map(course.lessons.map((l) => [l.id, l]));
  const lessonLink = (l) => h('a', { href: l.href }, h('span', { class: 'lid', text: l.id }), l.title);
  const route = st.path ? routeOf(course, st) : null;
  if (route) {
    // On a path (Mastery review): its own steps in order, checkpoints, capstones and drills included.
    const items = route.steps.filter((k) => byId.has(k) || course.sets?.[k]);
    const done = (k) => (byId.has(k) ? !!st.lessons[k]?.done : setDone(st, course.sets[k]));
    const seenOn = items.filter((k) => byId.has(k) && st.lessons[k]?.seen).sort((a, b) => st.lessons[b].seen - st.lessons[a].seen);
    let key = seenOn.find((k) => !done(k));
    let verb = 'Pick up where you left off:';
    if (!key) {
      const k = seenOn.length ? items.indexOf(seenOn[0]) : -1;
      key = items.slice(k + 1).find((x) => !done(x)) || items.find((x) => !done(x));
      verb = seenOn.length ? 'Next on your path:' : 'Start your path with';
    }
    const kids = key ? [`${verb} `, byId.has(key) ? lessonLink(byId.get(key)) : h('a', { href: course.sets[key].href }, course.sets[key].title)]
      : ['Every step of your path is done.'];
    res.replaceChildren(...kids, h('span', { class: 'muted small', text: ` (${route.title})` }));
    if (/^mastery/.test(st.path)) res.after(h('p', { class: 'small' }, h('a', { href: `${BASE}mastery/#${st.path}`, text: 'What Mastery asks for on your path' }), ', item by item.'));
    return;
  }
  // No path chosen: course order.
  const seen = course.lessons.filter((l) => st.lessons[l.id]?.seen).sort((a, b) => st.lessons[b.id].seen - st.lessons[a.id].seen);
  let target = seen.find((l) => !st.lessons[l.id]?.done);
  let verb = 'Pick up where you left off:';
  if (!target && seen.length) {
    const k = course.lessons.findIndex((l) => l.id === seen[0].id);
    target = course.lessons.slice(k + 1).find((l) => !st.lessons[l.id]?.done);
    verb = 'Next up:';
  }
  if (target) res.replaceChildren(`${verb} `, lessonLink(target));
}

/* ---------------- progress page ---------------- */

function wilson(k, n, z = 1.645) {
  if (!n) return [0, 0];
  const p = k / n, d = 1 + z * z / n;
  const c = (p + z * z / (2 * n)) / d, m = (z * Math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))) / d;
  return [Math.max(0, c - m), Math.min(1, c + m)];
}
const pct = (x) => `${Math.round(x * 100 / 5) * 5} %`;

async function initProgress() {
  const app = $('#progress-app');
  if (!app) return;
  let course;
  try { course = await getJson(app.dataset.course); } catch { course = { lessons: [], chapters: [], exercises: [] }; }
  const render = () => {
    const st = load();
    // On a path, the counts are the path's (Mastery review: 31 course gates on a 24-gate path)
    const route = st.path ? routeOf(course, st) : null;
    const onRoute = route ? new Set(route.steps) : null;
    const L = route ? course.lessons.filter((l) => onRoute.has(l.id)) : course.lessons;
    const done = L.filter((l) => st.lessons[l.id]?.done).length;
    const keys = Object.keys(st.commits);
    const firstRight = keys.filter((k) => st.commits[k].first?.correct).length;
    // Calibration counts only 60/75/90 commitments, never chapter 00's (§3.1).
    const calRows = [60, 75, 90].map((c) => {
      const ks = keys.filter((k) => !k.startsWith('00-') && Number(st.confidence[k]) === c);
      const right = ks.filter((k) => st.commits[k].first?.correct).length;
      if (!ks.length) return null;
      const [lo, hi] = wilson(right, ks.length);
      return h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '·' }), `${right} of ${ks.length} at ${c} %, likely ${pct(lo)}–${pct(hi)}`);
    }).filter(Boolean);
    const passed = (re) => st.imports.flatMap((i) => i.results || []).filter((r) => re.test(r.id) && verdictOk(r.verdict));
    const mine = route ? new Set(route.gates) : null;
    const gates = new Set(passed(/^\d\d-gate(-twin)?$/).map((r) => r.id.slice(0, 2)).filter((n) => mine && mine.has(n)));
    const noHelp = new Set(passed(/^\d\d-gate(-twin)?$/).filter((r) => !helpedOn(st, r.id)).map((r) => r.id.slice(0, 2)).filter((n) => mine && mine.has(n)));
    const gateTotal = route ? route.gates.length : 0;
    const item = (ok, text) => h('li', { class: ok ? 'ok' : '' }, h('span', { class: 'g', 'aria-hidden': 'true', text: ok ? '✓' : '○' }), h('span', {}, text, h('span', { class: 'vh', text: ok ? ' (met)' : ' (not yet)' })));
    const exIds = course.exercises.map((e) => e.id);
    const imported = exIds.filter((id) => latestImport(st, id) && verdictOk(latestImport(st, id).verdict)).length;
    const self = exIds.filter((id) => st.exercises[id]?.self && !latestImport(st, id)).length;
    const browser = exIds.filter((id) => st.exercises[id]?.browser).length;
    const helpedIds = new Set([...Object.entries(st.hints).filter(([, r]) => (r.levels || []).some((l) => l >= 3)).map(([id]) => id),
      ...st.imports.flatMap((i) => i.results || []).filter((r) => Number(r.hint) >= 3).map((r) => r.id)]);
    const hintsL3 = helpedIds.size;
    const stat = (label, value, note) => h('div', {}, h('span', { class: 'lbl', text: label }), h('b', { text: value }), note ? h('span', { class: 'muted small', text: note }) : null);
    const meter = (k, n) => { const m = h('span', { class: 'meter', 'aria-hidden': 'true' }, h('i')); m.firstChild.style.width = `${n ? (100 * k) / n : 0}%`; return m; };
    app.replaceChildren(
      h('div', { class: 'pgrid' },
        stat('Lessons done', `${done} of ${L.length}`, route ? `on ${route.title}` : 'in the whole course; choose a path to count its lessons'),
        stat('Predictions', String(keys.length), keys.length ? `${firstRight} right on the first attempt` : 'none yet'),
        stat('Exercises', `${imported + self}`, `${imported} imported from ./prove progress, ${self} self-reported`),
        stat('In the browser', String(browser), 'Essentials practice worked in the Lean playground; self-reported, ungraded')),
      meter(done, L.length),
      h('h3', { text: 'Mastery, measurably' }),
      route
        ? h('ul', { class: 'checklist' },
          item(gateTotal > 0 && noHelp.size >= gateTotal, h('a', { href: `${BASE}mastery/${/^mastery/.test(st.path) ? `#${st.path}` : ''}` }, `Gates on ${route.title} passed without hint 3 or 4: ${noHelp.size} of ${gateTotal} (${gates.size} passed in all)`)))
        : h('p', { class: 'muted' }, 'Choose a path to see your gates: ', h('a', { href: `${BASE}paths/`, text: 'the paths' }), '.'),
      h('p', { class: 'muted small', text: `Gates count only when imported from ./prove progress. Hints are an honour system: a pass counts as "passed with help" when hint 3 or 4 was opened for it, here or with ./prove hint, whose levels the imported line carries. ${hintsL3} item${hintsL3 === 1 ? '' : 's'} with hint 3 or 4 opened.` }),
      h('h3', { text: 'Calibration' }),
      calRows.length ? h('ul', { class: 'checklist' }, calRows) : h('p', { class: 'muted', text: 'Calibration appears once you commit predictions at 60, 75 or 90 %. It is shown, never gated.' }),
      h('h3', { text: 'Imports' }),
      st.imports.length ? h('ul', { class: 'checklist' }, st.imports.map((i) => h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '↧' }), `${(i.results || []).length} results · toolchain ${i.toolchain || '?'} · ${fmtDate(i.importedAt)}`)))
        : h('p', { class: 'muted', text: 'Run ./prove progress in the course repository and paste its line below to record verified results.' }));
  };
  render();
  const tools = $('.data-tools');
  if (!tools) return;
  tools.hidden = false;
  const msg = $('.data-msg', tools);
  const ingest = (text) => {
    let j;
    try { j = JSON.parse(String(text).trim()); } catch { msg.textContent = 'That is not valid JSON.'; return; }
    if (j && j.v === 1 && Array.isArray(j.results)) {
      // `hint` is the highest level ./prove hint recorded (§5.2: 3 or 4 means "passed with help")
      const clean = j.results.filter((r) => r && typeof r.id === 'string').map((r) => ({ id: r.id.slice(0, 40), verdict: String(r.verdict || '').slice(0, 80), at: String(r.at || '').slice(0, 40), hint: Math.max(0, Math.min(4, Math.floor(Number(r.hint) || 0))) }));
      const known = (course.paths || []).map((p) => p.name);
      const path = typeof j.path === 'string' && known.includes(j.path) ? j.path : null;
      let adopted = false;
      update((s) => {
        s.imports.push({ v: 1, toolchain: String(j.toolchain || '').slice(0, 16), path, results: clean, importedAt: Date.now() });
        if (!s.path && path) { s.path = path; adopted = true; }
      });
      msg.textContent = `Imported ${clean.length} results.${adopted ? ` Your path here is now ${(course.paths.find((p) => p.name === path) || {}).title || path}, as ./prove has it.` : ''}`;
    } else if (j && typeof j === 'object' && ('lessons' in j || 'commits' in j)) {
      if (!window.confirm('Replace the progress stored in this browser with the imported file?')) return;
      try { localStorage.setItem(KEY, JSON.stringify(j)); } catch { msg.textContent = 'Storage is blocked in this browser.'; return; }
      msg.textContent = 'Progress replaced from the file.';
    } else { msg.textContent = 'Not a ./prove progress line or an exported progress file.'; return; }
    render();
  };
  tools.addEventListener('click', (e) => {
    const a = e.target.closest('[data-action]')?.dataset.action;
    if (a === 'export') {
      const blob = new Blob([JSON.stringify(load(), null, 2)], { type: 'application/json' });
      const link = h('a', { href: URL.createObjectURL(blob), download: 'prove-it-progress.json' });
      document.body.append(link);
      link.click();
      setTimeout(() => { URL.revokeObjectURL(link.href); link.remove(); }, 1000);
      msg.textContent = 'Exported prove-it-progress.json.';
    } else if (a === 'import') ingest($('#import-text').value);
    else if (a === 'erase') {
      if (!window.confirm('Erase this course’s progress from this browser? Other courses are not affected.')) return;
      try { localStorage.removeItem(KEY); } catch { /* blocked */ }
      applyTheme('auto');
      applyLens('both', true);
      applyHints(false);
      msg.textContent = 'Erased.';
      render();
    }
  });
  const file = $('input[data-action="import-file"]', tools);
  file?.addEventListener('change', async () => {
    const f = file.files?.[0];
    if (!f) return;
    if (f.size > 1024 * 1024) { msg.textContent = 'That file is larger than 1 MB.'; return; }
    ingest(await f.text());
    file.value = '';
  });
}

/* ---------------- mastery page (§5.3) ---------------- */

// Marks each item of /mastery/ from the imported ./prove progress results: an item is met when one
// of its ids passed; a gate also needs a pass with no hint 3 or 4 opened (here or with ./prove hint).
// On a path with variants, the items of the reader's base path show (pickVia); the reader's own
// path comes first and the others fold away.
function initMastery() {
  const secs = $$('[data-mastery-path]');
  if (!secs.length) return;
  const st = load();
  // the reader's own Mastery section first, the others in a fold (once)
  const mineSec = secs.find((x) => x.dataset.masteryPath === st.path);
  if (mineSec && !mineSec.dataset.placed) {
    mineSec.dataset.placed = '1';
    const first = secs[0];
    if (mineSec !== first) first.before(mineSec);
    for (const other of secs.filter((x) => x !== mineSec)) {
      const title = $('h2', other)?.textContent || 'Another Mastery path';
      const d = h('details', { class: 'fold m-other' }, h('summary', {}, h('span', { class: 'fold-q', text: `${title}: not your path` })));
      other.before(d);
      d.append(other);
    }
  }
  const passedIds = new Map();
  for (const imp of st.imports) for (const r of imp.results || []) if (verdictOk(r.verdict)) passedIds.set(r.id, true);
  for (const sec of secs) {
    const vias = (sec.dataset.vias || '').split(' ').filter(Boolean);
    const via = vias.length ? pickVia(st, vias) : null;
    let met = 0, all = 0;
    for (const li of $$('li[data-m]', sec)) {
      const on = !li.dataset.via || !via || li.dataset.via.split(' ').includes(via);
      li.hidden = !on;
      const n = $('.m-via', li);
      if (n) n.hidden = !!via;
      if (!on) continue;
      const ids = li.dataset.m.split(' ').filter(Boolean);
      const passed = ids.filter((id) => passedIds.has(id));
      const clean = li.dataset.kind === 'gate' ? passed.filter((id) => !helpedOn(st, id)) : passed;
      const ok = clean.length > 0;
      all++;
      if (ok) met++;
      li.classList.toggle('ok', ok);
      $('.g', li).textContent = ok ? '✓' : passed.length ? '◐' : '○';
      $('.m-state', li).textContent = ok ? ' (met)' : passed.length ? ' (passed with help: pass it or its twin without hint 3 or 4)' : ' (not yet)';
      $('.m-state', li).classList.toggle('vh', ok || !passed.length);
    }
    const mine = st.path === sec.dataset.masteryPath;
    const viaTitle = via ? $(`input[value="${via}"]`, sec)?.parentElement?.textContent.trim() : '';
    $('.m-sum', sec).textContent = `${met} of ${all} items met${mine ? ' · your path' : ''}${viaTitle ? `, through ${viaTitle}` : ''}.`;
    let thirds = {};
    try { thirds = JSON.parse(sec.dataset.thirds || '{}'); } catch { thirds = {}; }
    const third = new Set(via && thirds[via] ? thirds[via] : (sec.dataset.third || '').split(' ').filter(Boolean));
    const keys = Object.keys(st.commits).filter((k) => third.has(k.slice(0, 5)));
    const rows = [60, 75, 90].map((c) => {
      const ks = keys.filter((k) => Number(st.confidence[k]) === c);
      if (!ks.length) return null;
      const right = ks.filter((k) => st.commits[k].first?.correct).length;
      const [lo, hi] = wilson(right, ks.length);
      return h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '·' }), `${right} of ${ks.length} at ${c} %, likely ${pct(lo)}–${pct(hi)}`);
    }).filter(Boolean);
    const firstRight = keys.filter((k) => st.commits[k].first?.correct).length;
    // delayed transfer (§5.3 item 5): the probes of this path's checkpoints the reader recorded
    const cps = $$('li[data-kind="set"]', sec).filter((li) => !li.hidden).flatMap((li) => li.dataset.m.split(' ')).filter((id) => /^CP/.test(id));
    const probes = Object.entries(st.probes || {}).filter(([k, r]) => cps.some((cp) => k.startsWith(`${cp}-`)) && typeof r?.right === 'boolean');
    const probeRight = probes.filter(([, r]) => r.right).length;
    const acc = h('p', { class: 'muted small' },
      keys.length ? `First-attempt accuracy in this part of the path: ${firstRight} of ${keys.length}. ` : 'No predictions in this part of the path yet. ',
      probes.length ? `Delayed transfer, the checkpoint probes you recorded: ${probeRight} of ${probes.length} right.` : 'Delayed transfer: no checkpoint probe recorded yet; note each one on its checkpoint’s page after you check it.');
    $('.m-cal', sec).replaceChildren(rows.length
      ? h('div', {}, h('ul', { class: 'checklist' }, rows), acc)
      : h('div', {}, h('p', { class: 'muted', text: 'No predictions at 60, 75 or 90 % in the last third of this path yet.' }), acc));
  }
}

/** The base-path switch of a path with variants (mastery-math), on its path page and on /mastery/. */
function initViaPick() {
  $$('fieldset[data-via-for]').forEach((f) => {
    const vias = $$('input[type="radio"]', f).map((i) => i.value);
    const paint = () => { const via = pickVia(load(), vias); $$('input[type="radio"]', f).forEach((i) => { i.checked = i.value === via; }); };
    f.hidden = false;
    paint();
    f.addEventListener('change', (e) => {
      const v = e.target.closest('input')?.value;
      if (!v) return;
      update((s) => { s.via = v; });
      announce(`Saved: you come through ${e.target.parentElement.textContent.trim()}.`);
      $$('fieldset[data-via-for]').forEach((g) => { if (g !== f) $$('input', g).forEach((i) => { i.checked = i.value === v; }); });
      initMastery();
    });
  });
}

/** A checkpoint's transfer probes (§5.3 item 5): the reader notes each result here, in this browser only. */
function initProbes() {
  $$('.probe-rec[data-probes]').forEach((box) => {
    const cp = box.dataset.probes;
    const n = Number(box.dataset.n) || 0;
    if (!n) return;
    const st = load();
    const rows = [];
    for (let k = 1; k <= n; k++) {
      const id = `${cp}-${k}`;
      const name = `probe-${id}`;
      const cur = st.probes[id]?.right;
      const opt = (val, text) => h('label', { class: 'opt' }, h('input', { type: 'radio', name, value: val, checked: typeof cur === 'boolean' && cur === (val === 'right') }), text);
      const f = h('fieldset', { class: 'probe-row' }, h('legend', { text: `Probe ${k}` }), opt('right', 'Right'), opt('missed', 'Missed'));
      f.addEventListener('change', (e) => {
        const right = e.target.value === 'right';
        update((s) => { s.probes[id] = { right, at: Date.now() }; });
        announce(`Probe ${k} noted as ${right ? 'right' : 'missed'}.`);
      });
      rows.push(f);
    }
    box.replaceChildren(h('p', { class: 'muted small', text: 'After you check your answers against the answer file, note each probe here. It stays in this browser; ./prove records nothing, and the mastery page shows how many you got right.' }), ...rows);
    box.hidden = false;
  });
}

/* ---------------- course map filter and stepped figures ---------------- */

function initMapFilter() {
  const box = $('.map-filter');
  if (!box) return;
  box.hidden = false;
  const sel = $('select[data-filter="path"]', box);
  const set = (name) => {
    sel.value = [...sel.options].some((o) => o.value === name) ? name : '';
    const v = sel.value;
    const on = (el) => !v || (el.dataset.paths || '').split(' ').includes(v);
    $$('li[data-paths]').forEach((li) => { li.hidden = !on(li); });
    $$('.chapters > li.ch').forEach((li) => { if (!li.hidden) li.hidden = !!v && !$$('li[data-paths]', li).some((x) => !x.hidden) && !on(li); });
    $$('.coming-g').forEach((g) => { g.hidden = !!v && !$$('.chapters > li.ch', g).some((li) => !li.hidden); });
    $$('section.part').forEach((sec) => { sec.hidden = !!v && !$$('.chapters > li.ch', sec).some((li) => !li.hidden); });
  };
  set(load().path || '');
  sel.addEventListener('change', () => {
    update((s) => { s.path = sel.value || null; });
    set(sel.value);
    announce(sel.value ? `Showing the ${sel.selectedOptions[0].textContent} path` : 'Showing every lesson');
  });
}

/**
 * The generated course map (figure I38) shows one path at a time: each lesson dot carries the
 * paths that include it as bits (data-p) over the figure's list. On the home page the map's own
 * path control drives it; elsewhere the figure gets a control of its own.
 */
function initFigureMap() {
  $$('figure[data-paths-list]').forEach((fig) => {
    let names;
    try { names = JSON.parse(fig.dataset.pathsList); } catch { return; }
    const set = (name) => {
      const k = names.findIndex(([n]) => n === name);
      $$('circle[data-p]', fig).forEach((c) => c.classList.toggle('off', k >= 0 && !(Number(c.dataset.p) & (1 << k))));
    };
    let sel = $('select[data-filter="path"]');
    if (!sel) {
      const id = `${fig.id}-path`;
      sel = h('select', { id, class: 'btn tt-sel' }, h('option', { value: '', text: 'Every lesson' }), names.map(([n, t]) => h('option', { value: n, text: t })));
      fig.querySelector('figcaption').before(h('p', { class: 'fig-filter' }, h('label', { for: id, class: 'lbl', text: 'Show one path' }), sel));
      sel.value = names.some(([n]) => n === load().path) ? load().path : '';
    }
    sel.addEventListener('change', () => set(sel.value));
    set(sel.value);
  });
}

/* ---------------- choose your way in, and "make this my path" ---------------- */

const LENS_WORD = { code: 'Code', math: 'Math', both: 'Both' };
const hours = (m) => (m < 60 ? `${m} min` : `${Math.floor(m / 60)} h${m % 60 ? ` ${m % 60} min` : ''}`);

/** §10.3: four questions recommend a path, a lens and the fast lane; only the choice is stored. */
function recommend(a) {
  const why = [];
  let path = 'essentials';
  if (a.goal === 'code') { path = 'software'; why.push('you want to verify code, and the Software branch is about exactly that'); }
  else if (a.goal === 'math') {
    path = a.proof === 'lots' ? 'math-express' : 'math';
    why.push(a.proof === 'lots' ? 'you write proofs already, so the express road reaches Mathlib sooner' : 'you want to formalize mathematics, and the Mathematics branch builds up to Mathlib');
  } else if (a.goal === 'master') {
    path = a.proof === 'lots' && a.code !== 'daily' ? 'mastery-math' : 'mastery-software';
    why.push('Mastery goes past using Lean to how it works: dependent types, the kernel, macros and tactics');
  } else why.push('Essentials is the shortest complete route, with a real ending');
  let lens = 'both';
  if (a.code === 'daily' && a.proof !== 'lots') lens = 'code';
  else if (a.proof === 'lots' && a.code !== 'daily') lens = 'math';
  why.push(lens === 'both' ? 'the Both lens keeps code and math examples in their written order' : `the ${LENS_WORD[lens]} lens puts the ${lens} example first and opens the matching side notes`);
  const fast = a.proof === 'lots' && a.code !== 'daily';
  if (fast) why.push('the math fast lane (lessons 01-00 and 02-00) replaces the programming basics of chapters 01 and 02');
  if (a.code === 'none' && a.proof === 'none') why.push('the course assumes some programming or some proofs; chapter 00 needs neither, so start there and see how it feels');
  return { path, lens, fast, why };
}

async function initWayIn() {
  const form = $('form.way-in');
  if (!form) return;
  const out = $('.way-out');
  let course;
  try { course = await getJson(`${BASE}assets/data/course.json`); } catch { return; }
  form.hidden = false;
  const answers = () => Object.fromEntries($$('fieldset[data-q]', form).map((f) => [f.dataset.q, $('input:checked', f)?.value || null]));
  const show = () => {
    const a = answers();
    if (Object.values(a).some((v) => !v)) { out.hidden = true; return; }
    const r = recommend(a);
    const p = course.paths.find((x) => x.name === r.path);
    if (!p) return;
    const L = p.lens[r.lens];
    const maxH = Math.ceil((L.lessons * course.cap) / 60);
    const weeks = Math.ceil(maxH / Number(a.hours));
    const st = load();
    const mine = st.path === r.path && st.lens === r.lens;
    const use = h('button', { type: 'button', class: 'btn primary', text: mine ? 'This is your path and lens' : 'Make this my path and lens', disabled: mine });
    use.addEventListener('click', () => {
      update((s) => { s.path = r.path; s.lens = r.lens; });
      applyLens(r.lens, false);
      use.textContent = 'This is your path and lens';
      use.disabled = true;
      announce(`Saved in this browser: ${p.title}, ${LENS_WORD[r.lens]} lens. The course map now shows this path.`);
      const sel = $('select[data-filter="path"]');
      if (sel) { sel.value = r.path; sel.dispatchEvent(new Event('change')); }
    });
    out.replaceChildren(
      h('p', { class: 'lbl', text: 'Suggested' }),
      h('p', { class: 'way-pick' }, h('a', { href: p.href, text: p.title }), `, ${LENS_WORD[r.lens]} lens${r.fast ? ', with the math fast lane' : ''}`),
      h('ul', { class: 'way-why' }, r.why.map((w) => h('li', { text: w.charAt(0).toUpperCase() + w.slice(1) + '.' }))),
      h('p', {}, `${L.lessons} lessons on this route, each at most ${course.cap} minutes of core time: at most ${maxH} hours of lessons, plus checkpoints and a capstone. At about ${a.hours} hours a week, that is at most ${weeks} weeks.`),
      h('p', { class: 'muted small', text: `Written so far: ${L.written} of these lessons, ${hours(L.minutes)} on this lens.` }),
      h('p', { class: 'way-act' }, use, ' ', h('a', { href: p.href, text: 'See the whole path' })));
    out.hidden = false;
  };
  form.addEventListener('change', show);
  show();
}

function initUsePath() {
  $$('[data-use-path]').forEach((b) => {
    const name = b.dataset.usePath;
    const state = b.parentElement.querySelector('.use-state');
    const paint = () => {
      const mine = load().path === name;
      b.textContent = mine ? 'This is your path' : 'Make this my path';
      b.disabled = mine;
      if (state) state.textContent = mine ? 'Saved in this browser.' : '';
    };
    b.hidden = false;
    // a path with variants (mastery-math) remembers the base path the reader leaves (st.via)
    const vias = $$(`fieldset[data-via-for="${name}"] input`).map((i) => i.value);
    b.addEventListener('click', () => {
      update((s) => { if (vias.includes(s.path)) s.via = s.path; s.path = name; });
      paint();
      $$(`fieldset[data-via-for="${name}"] input`).forEach((i) => { i.checked = i.value === pickVia(load(), vias); });
      announce('Saved in this browser as your path.');
    });
    paint();
  });
}

/** The strip's "Tactics so far" card follows the viewer's path when the build knows it (§10.2). */
function initSoFar() {
  const d = $('.sofar[data-by-path]');
  if (!d) return;
  const path = load().path;
  let map;
  try { map = JSON.parse(d.dataset.byPath); } catch { return; }
  if (!path || !map[path]) return;
  const p = $('.sf-tac', d);
  const note = $('.sf-note', d);
  if (!p) return;
  p.replaceChildren(...map[path].tactics.flatMap((t, k) => [k ? ' ' : '', h('code', { text: t })]));
  if (note) note.textContent = `On your path, ${map[path].title}.`;
}

/**
 * Deep links (/x/<ID>, ./prove hint URLs) land on their target and stay there while labs mount
 * above it: smooth scrolling is only for in-page clicks, never the first jump; a closed <details>
 * that holds the target opens; and until the reader scrolls or clicks, every change in the page's
 * height scrolls the target back into view (open-site-fixer §11).
 */
function initHashTarget() {
  const root = document.documentElement;
  const smooth = () => root.classList.add('smooth');
  let id = '';
  try { id = decodeURIComponent(location.hash.slice(1)); } catch { id = ''; }
  const t = id && document.getElementById(id);
  if (!t) { if (document.readyState === 'complete') smooth(); else window.addEventListener('load', smooth, { once: true }); return; }
  for (let d = t.closest('details'); d; d = d.parentElement && d.parentElement.closest('details')) d.open = true;
  let done = false;
  let ro = null;
  const fix = () => { if (!done) t.scrollIntoView({ block: 'start', behavior: 'auto' }); };
  const quit = () => {
    if (done) return;
    done = true;
    if (ro) ro.disconnect();
    for (const ev of ['wheel', 'touchstart', 'keydown', 'mousedown']) window.removeEventListener(ev, quit, true);
    smooth();
  };
  for (const ev of ['wheel', 'touchstart', 'keydown', 'mousedown']) window.addEventListener(ev, quit, { capture: true, passive: true });
  if ('ResizeObserver' in window) { ro = new ResizeObserver(fix); ro.observe(document.body); }
  fix();
  window.addEventListener('load', fix, { once: true });
  setTimeout(quit, 10000);
}
window.addEventListener('hashchange', () => {
  let id = '';
  try { id = decodeURIComponent(location.hash.slice(1)); } catch { return; }
  const t = id && document.getElementById(id);
  if (!t) return;
  const d = t.closest('details');
  if (d && !d.open) { for (let x = d; x; x = x.parentElement && x.parentElement.closest('details')) x.open = true; t.scrollIntoView({ block: 'start' }); }
});

/**
 * Previous and Next follow the reader's path and lens when one is saved (open-site-fixer §1): the
 * build gives each lesson its neighbours on every route, checkpoints and capstones included. On a
 * lesson off the route, the course-order links stay and say when they leave the path too.
 */
function initPathNav() {
  const nav = $('nav.pn[data-pn]');
  if (!nav) return;
  const st = load();
  if (!st.path) return;
  let map;
  try { map = JSON.parse(nav.dataset.pn); } catch { return; }
  // a further variant of the reader's path (mastery-math through math-express) has keys of its own
  let vias = {};
  try { vias = JSON.parse(nav.dataset.vias || '{}'); } catch { vias = {}; }
  const via = pickVia(st, vias[st.path] || []);
  const pk = via && map[`${st.path}~${via} both`] ? `${st.path}~${via}` : st.path;
  const v = map[`${pk} ${st.lens}`] || map[`${pk} both`];
  if (!v) return;
  const what = { checkpoint: 'checkpoint', capstone: 'capstone', drills: 'page', gate: 'gate' }[nav.dataset.what] || 'lesson';
  const off = () => h('span', { class: 'pn-off muted small', text: 'Not on your path' });
  const link = (cls, word, it) => {
    const kids = [h('span', { class: 'lbl', text: word })];
    if (it[3] === 'lesson') kids.push(h('span', { class: 'lid', text: it[1] }), ` ${it[2]}`); else kids.push(it[2]);
    return h('a', { class: cls, href: it[0] }, kids);
  };
  if (v.off) {
    const [prevOn, nextOn] = v.off;
    const p = $('a.prev', nav), n = $('a.next', nav);
    if (p && !prevOn) p.append(off());
    if (n && !nextOn) n.append(off());
    // A lesson another lens of the path takes is skipped by this lens, not off the path.
    const LN = { code: 'Code', math: 'Math', both: 'Both' };
    const others = (v.lenses || []).map((l) => LN[l] || l);
    const said = others.length
      ? `Your ${LN[st.lens] || 'chosen'} lens skips this lesson; the ${others.join(' and ')} lens${others.length > 1 ? 'es take' : ' takes'} it.`
      : `This ${what} is not on your path. Your path page lists the steps it takes.`;
    nav.before(h('p', { class: 'pn-note muted small', text: said }));
    return;
  }
  const prev = v.p ? link('prev', 'Previous', v.p) : h('span');
  const next = v.n ? link('next', 'Next', v.n) : h('a', { class: 'next', href: BASE }, h('span', { class: 'lbl', text: 'Next' }), 'Back to the course map');
  nav.replaceChildren(prev, next);
  const more = nav.nextElementSibling;
  if (more && more.classList.contains('pn-more')) more.hidden = true;
}

// Stepped figures (§3.6): frames stack without JS; with JS, Previous/Next show one at a time.
function initFrames() {
  $$('.fig-frames').forEach((ol) => {
    const frames = $$('.fig-frame', ol);
    if (frames.length < 2) return;
    let k = 0;
    const lbl = h('span', { class: 'lbl', 'aria-live': 'polite' });
    const prev = h('button', { type: 'button', class: 'btn', text: '← Previous' });
    const next = h('button', { type: 'button', class: 'btn', text: 'Next →' });
    const go = (j) => {
      k = Math.max(0, Math.min(frames.length - 1, j));
      frames.forEach((f, i) => { f.hidden = i !== k; });
      lbl.textContent = `Frame ${k + 1} of ${frames.length}`;
      prev.disabled = k === 0;
      next.disabled = k === frames.length - 1;
    };
    prev.addEventListener('click', () => go(k - 1));
    next.addEventListener('click', () => go(k + 1));
    ol.after(h('p', { class: 'fig-step' }, prev, next, lbl));
    go(0);
  });
}

/* ---------------- boot ---------------- */

function boot() {
  initHashTarget();
  initPrefs();
  initCopy();
  $$('.commit[data-commit]').forEach(initCommit);
  initCommitOrder();
  initPractice();
  initRecall();
  initReviewApp();
  initMap();
  initProgress();
  initMastery();
  initViaPick();
  initProbes();
  initMapFilter();
  initFigureMap();
  initWayIn();
  initUsePath();
  initSoFar();
  initPathNav();
  initFrames();
  // If the runtime cannot load, every lab shows its static view again (labs.css hides it while JS runs).
  if ($('.lab[data-src]')) import('./labs/runtime.js').then((m) => m.init()).catch(() => document.querySelectorAll('.lab').forEach((f) => f.classList.add('lab-failed')));
}
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
