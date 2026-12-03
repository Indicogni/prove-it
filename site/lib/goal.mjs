// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Server-side rendering of generated proof states (AUTHORING §3.5, §9.2, §10.4) in the Infoview
// look: `:::state`, `:::steps`, `{{goals}}`, `{{steps}}` and the Proof Theater's static fallback.
// The goal text is exactly the `text` field Lean printed; this file only adds markup around it
// (case tags, hypothesis names, ✝ names, ?_ holes) and the spoken readings of glyphs.

import { glyphs, codeGlyphs, escapeHtml, highlightLean, stripLabels, labelBadge, splitHtmlLines, emojiWords } from './lean-highlight.mjs';
import { stepDelta, stepTree, shownGoals, theoremTally } from './state-parse.mjs';

export const EXPLAIN = {
  dagger: 'A name with ✝ was made up by Lean (for example by intro without a name). You cannot type it; name it yourself with intro, rename_i or next.',
  case: 'The case tag says which branch this goal came from. Use case or next to work on it by name.',
  hole: '?_ is a hole: a part of the term still to be filled, shown as a new goal.',
  inst: 'An instance-implicit hypothesis: Lean found it by type class search.',
};

function markLine(line) {
  let html = codeGlyphs(line);
  html = html.replace(/\?_/g, `<span class="iv-hole" title="${escapeHtml(EXPLAIN.hole)}">?_</span>`);
  // Names ending in ✝ (the glyph is already wrapped; match the wrapped form).
  html = html.replace(/([\p{L}\p{N}_']+)(<span class="u"><span aria-hidden="true">✝<\/span>.*?<\/span><\/span>)/gu,
    (all, name, dag) => `<span class="iv-dag" title="${escapeHtml(EXPLAIN.dagger)}">${name}${dag}</span>`);
  return html;
}

/**
 * `labels="case=case tag; p q r=objects; goal=the goal"` on :::state: each key names a line by its
 * hypothesis names (all of them, or the first), `case` or `goal` (DECISIONS/open-04-annotated-state).
 * Returns { map: Map(key -> label), problems }.
 */
export function parseLabels(spec) {
  const map = new Map();
  const problems = [];
  for (const part of String(spec || '').split(';').map((x) => x.trim()).filter(Boolean)) {
    const k = part.indexOf('=');
    if (k <= 0 || !part.slice(k + 1).trim()) { problems.push(`label "${part}" is not name=text`); continue; }
    map.set(part.slice(0, k).trim(), part.slice(k + 1).trim());
  }
  return { map, problems };
}

const labelFor = (labels, line, names, used) => {
  if (!labels) return '';
  const keys = /^case\s/.test(line) ? ['case'] : /^⊢/.test(line) ? ['goal'] : names ? [names.trim(), names.trim().split(/\s+/)[0]] : [];
  const k = keys.find((x) => labels.has(x));
  if (!k) return '';
  used.add(k);
  return ` <span class="iv-lab"><span aria-hidden="true">◂ </span>${glyphs(labels.get(k))}</span>`;
};

/** One goal as the Infoview shows it, from its exact `text`; `labels` annotates lines (:::state labels=). */
export function goalHtml(g, labels = null, used = new Set()) {
  const lines = String(g.text).split('\n');
  const out = [];
  let inTarget = false;
  for (const line of lines) {
    let cls = 'iv-l';
    let html;
    let names = null;
    if (/^case\s/.test(line) && !inTarget) {
      cls += ' iv-case';
      html = `<span title="${escapeHtml(EXPLAIN.case)}">${markLine(line)}</span>`;
    } else if (/^⊢/.test(line) || inTarget) {
      if (/^⊢/.test(line)) inTarget = true;
      cls += ' iv-tgt';
      html = markLine(line);
    } else if (/^\s/.test(line) && out.length) {
      cls = out[out.length - 1].cls;
      html = markLine(line);
    } else {
      const m = /^(.*?)( : )([\s\S]*)$/.exec(line);
      if (m) {
        if (/^inst/.test(m[1])) cls += ' iv-inst';
        names = m[1];
        html = `<span class="iv-hn">${markLine(m[1])}</span>${m[2]}${markLine(m[3])}`;
      } else html = markLine(line);
    }
    out.push({ cls, html: html + labelFor(labels, line, names, used) });
  }
  return `<pre class="iv-text" tabindex="0">${out.map((l) => `<span class="${l.cls}">${l.html}</span>`).join('\n')}</pre>`;
}

const countWord = (n) => (n === 1 ? '1 goal' : `${n} goals`);

/** A goal list: a count badge, then one card per goal; the first card is the one tactics act on. */
export function goalsHtml(goals, opts = {}) {
  if (!goals.length) {
    return `<div class="iv iv-empty"><p class="iv-none"><span class="g" aria-hidden="true">✓</span> No goals <span class="muted">· closed</span></p></div>`;
  }
  return `<div class="iv"><p class="iv-count"><span class="lbl">${escapeHtml(opts.label || 'Goals')}</span> <span class="badge count">${countWord(goals.length)}</span></p>` +
    `<ol class="iv-goals">${goals.map((g, k) => `<li class="iv-goal${k === 0 ? ' main' : ''}">${goalHtml(g, opts.labels, opts.used)}</li>`).join('')}</ol></div>`;
}

export function badgeHtml(label) {
  if (label === 'safe') return '<span class="badge safe" title="SAFE: this kind of move never loses a provable goal."><span class="shape" aria-hidden="true"></span>SAFE</span>';
  if (label === 'choice') return '<span class="badge choice" title="CHOICE: this kind of move can lose a provable goal if chosen badly."><span class="shape" aria-hidden="true"></span>CHOICE</span>';
  return '';
}

export function messagesHtml(msgs) {
  if (!msgs.length) return '';
  return `<div class="msgs">${msgs.map((m) => `<div class="msg sev-${escapeHtml(m.severity)}"><p class="lbl"><span class="g" aria-hidden="true">${m.severity === 'error' ? '✗' : m.severity === 'warning' ? '!' : 'i'}</span> ${escapeHtml(m.severity)}</p><pre tabindex="0">${emojiWords(codeGlyphs(m.text))}</pre></div>`).join('')}</div>`;
}

function deltaHtml(step, failedBefore = false, info = null) {
  const d = stepDelta(step, info);
  // With a failed case or another open goal in the declaration, "no goals left" would read as a proved theorem.
  if (failedBefore) d.words = d.words.map((w) => (w === 'goal closed, no goals left' ? 'case closed' : w));
  if (!d.words.length) return '';
  return `<span class="delta">${d.words.map((w) => `<span>${glyphs(w)}</span>`).join('')}</span>`;
}

/** Render a :::state panel. which: before | after | both. `labels` (a Map) annotates lines; `used` collects the keys that matched. */
export function stateHtml(step, { key, which = 'after', anchor, labels = null, used = new Set() }) {
  const parts = [];
  if (which === 'before' || which === 'both') parts.push(goalsHtml(step.before, { label: which === 'both' ? 'Before' : 'Goals', labels, used }));
  if (which === 'after' || which === 'both') parts.push(goalsHtml(step.after, { label: which === 'both' ? 'After' : 'Goals', labels, used }));
  const where = step.range ? ` · line ${step.range[0]}` : '';
  return `<figure class="state" data-key="${escapeHtml(key)}" data-anchor="${escapeHtml(anchor)}">` +
    `<figcaption><span class="lbl">Infoview</span> <span class="state-at">${which === 'before' ? 'before' : which === 'after' ? 'after' : 'around'} <code>${codeGlyphs(step.tactic.split('\n')[0])}</code></span> ${badgeHtml(step.label)}` +
    `<code class="path">${escapeHtml(key)}@${escapeHtml(anchor)}${where}</code></figcaption>` +
    `<div class="state-body${which === 'both' ? ' two' : ''}">${parts.join('')}</div>${messagesHtml(step.messages)}</figure>`;
}

const plural = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`;

/** "The whole theorem: 1 case failed, 0 goals open" (open-00-proof-theater-failed-decl §1). */
export function theoremLine(t) {
  return `The whole theorem: ${t.failed ? `${plural(t.failed, 'case')} failed, ` : ''}${plural(t.open, 'goal')} open`;
}

/** An ordered list of every step, before and after (static Proof Theater, :::steps, {{steps}}). */
export function stepsHtml(decl, opts = {}) {
  const tree = stepTree(decl.steps);
  const tally = theoremTally(decl.steps, tree);
  const glosses = opts.glosses || {};
  const items = decl.steps.map((s, k) => {
    const t = tally[k + 1];
    const info = tree[k];
    // An alt step shows the state its case starts from, a block step the cases it opens (open-24-theater-alt-steps).
    const shown = shownGoals(decl.steps, tree, k + 1);
    // After a failed step a closed case is not a proved theorem: never "No goals · closed" then.
    const after = t.notRun ? '<p class="iv-fail notrun"><span class="g" aria-hidden="true">–</span> Not run: the step above failed.</p>'
      : s.failed ? '<p class="iv-fail"><span class="g" aria-hidden="true">✗</span> This step failed; the goals stay as they were.</p>'
        : !shown.length && t.failed ? `<p class="iv-fail"><span class="g" aria-hidden="true">✗</span> This case is closed; the theorem has a failed case.</p>`
          : goalsHtml(shown, { label: info.alt ? 'Case starts' : info.block ? 'Cases' : 'After' });
    const whole = t.failed || (opts.theorem && t.open !== shown.length && !s.failed) ? `<p class="pt-whole muted small">${theoremLine(t)}</p>` : '';
    const gloss = s.anchor && glosses[s.anchor] ? `<p class="pt-gloss"><span class="lbl">In words</span> ${escapeHtml(glosses[s.anchor])}</p>` : '';
    return `<li class="step${s.failed ? ' failed' : ''}${t.notRun ? ' notrun' : ''}" data-k="${k}"${s.anchor ? ` data-anchor="${escapeHtml(s.anchor)}"` : ''}>` +
      `<p class="step-h"><span class="lbl">Step ${k + 1}${s.range ? ` · line ${s.range[0]}` : ''}</span> <code class="step-t">${highlightLean(s.tactic)}</code> ${badgeHtml(s.label)} ${deltaHtml(s, t.failed > 0 || (t.open > 0 && !shown.length), info)}</p>` +
      `<div class="step-ba"><div class="step-b">${goalsHtml(s.before, { label: 'Before' })}</div>` +
      `<div class="step-a">${after}${whole}${gloss}</div></div>` +
      `${messagesHtml(s.messages)}</li>`;
  }).join('');
  const link = opts.theaterHref ? `<p class="steps-link"><a href="${escapeHtml(opts.theaterHref)}">Open this proof in Proof Theater</a></p>` : '';
  return `<div class="steps-wrap"><p class="steps-h"><span class="lbl">Steps</span> <code>${escapeHtml(decl.decl)}</code></p><ol class="steps">${items}</ol>${link}</div>`;
}

/** {{goals key@anchor}}: the goals after the anchored step, inline. */
export function inlineGoalsHtml(step) {
  if (!step.after.length) return '<span class="goal-inline none">no goals</span>';
  return step.after.map((g) => `<code class="goal-inline">${codeGlyphs(`⊢ ${g.target}`)}</code>`).join(' and ');
}

/**
 * The source panel of Proof Theater: highlighted, one span per line (numbered as in the file), so
 * the lab can mark a step's lines. Course labels become badges (§3.5); `opts.hide` is a set of
 * line numbers left out of the pane (the `#guard_msgs` pins that would answer the lab's
 * prediction), shown as one elision row per run.
 */
export function sourceHtml(src, firstLine = 1, opts = {}) {
  const { text, labels } = stripLabels(String(src).replace(/\s+$/, ''));
  const lines = splitLines(highlightLean(text));
  const hide = opts.hide || new Set();
  const out = [];
  lines.forEach((l, k) => {
    const n = k + firstLine;
    if (opts.drop && opts.drop.has(n)) return; // the file header (SPDX, copyright, -- @ markers)
    if (hide.has(n)) {
      if (!hide.has(n - 1)) out.push(`<span class="ln elided" data-elided="${n}"><span class="c">${escapeHtml(opts.hideNote || '…')}</span></span>`);
      return;
    }
    const b = labels[k]?.label ? ` ${labelBadge(labels[k].label, labels[k].anchor)}` : '';
    out.push(`<span class="ln" data-line="${n}">${l || ' '}${b}</span>`);
  });
  return `<pre class="pt-src" tabindex="0"><code>${out.join('\n')}</code></pre>`;
}

/** Split highlighted HTML into lines, closing and reopening spans that cross a line break. */
export const splitLines = splitHtmlLines;
