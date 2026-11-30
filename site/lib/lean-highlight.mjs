// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Build-time Lean 4 highlighter (AUTHORING §10.7: no runtime highlighter). It emits
// <span class> only, never inline styles.
//
// Every Unicode glyph with a spoken reading is rendered as (§10.3)
//   <span class="u"><span aria-hidden="true">∀</span><span class="vh">for all</span><span class="ih" aria-hidden="true">\forall</span></span>
// .vh is read by screen readers; .ih (the editor abbreviation) shows only when the
// input-hints toggle sets html[data-input-hints]. Copy buttons copy the real source from
// the <pre data-src> attribute, never the rendered text.
//
// Classes: k keyword or command, t tactic, d declared name, s string, n number,
// c comment (an anchor or label comment also gets "an"), w sorry, o other operator.

/** Glyph, editor abbreviation, spoken reading. Also feeds the reference page's Unicode table. */
export const UNICODE = [
  ['∀', '\\forall', 'for all'],
  ['∃', '\\exists', 'there exists'],
  ['→', '\\to', 'implies, or to'],
  ['←', '\\l', 'from (rewrite right to left)'],
  ['↔', '\\iff', 'if and only if'],
  ['∧', '\\and', 'and'],
  ['∨', '\\or', 'or'],
  ['¬', '\\not', 'not'],
  ['≠', '\\ne', 'is not equal to'],
  ['≤', '\\le', 'is at most'],
  ['≥', '\\ge', 'is at least'],
  ['∣', '\\mid', 'divides'],
  ['⊢', '\\|-', 'the goal is'],
  ['∈', '\\in', 'is in'],
  ['∉', '\\notin', 'is not in'],
  ['⊆', '\\sub', 'is a subset of'],
  ['∪', '\\union', 'union'],
  ['∩', '\\inter', 'intersection'],
  ['∅', '\\empty', 'the empty set'],
  ['λ', '\\fun', 'fun'],
  ['↦', '\\mapsto', 'maps to'],
  ['⟨', '\\<', 'open anonymous constructor'],
  ['⟩', '\\>', 'close anonymous constructor'],
  ['×', '\\x', 'times (pairs)'],
  ['∘', '\\comp', 'composed with'],
  ['↑', '\\u', 'cast'],
  ['▸', '\\t', 'rewrite with'],
  ['·', '\\.', 'focus on the next goal'],
  ['ℕ', '\\N', 'the natural numbers'],
  ['ℤ', '\\Z', 'the integers'],
  ['ℚ', '\\Q', 'the rationals'],
  ['ℝ', '\\R', 'the reals'],
  ['≡', '\\equiv', 'is congruent to'],
  ['∑', '\\sum', 'the sum over'],
  ['∏', '\\prod', 'the product over'],
  ['⁻¹', '\\inv', 'inverse'],
  ['✝', '\\dag', 'inaccessible name'],
  ['⊤', '\\top', 'top'],
  ['⊥', '\\bot', 'bottom'],
  ['≃', '\\equiv', 'is equivalent to'],
];
const GLYPH = new Map(UNICODE.map(([g, ab, say]) => [g, { ab, say }]));
// Longest first, so ⁻¹ wins over a lone ⁻.
const GLYPH_RX = new RegExp(`(${[...GLYPH.keys()].sort((a, b) => b.length - a.length).map((g) => g.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|')})`, 'gu');

export const KEYWORDS = new Set([
  'theorem', 'lemma', 'def', 'abbrev', 'example', 'instance', 'structure', 'class', 'inductive', 'where', 'deriving',
  'namespace', 'section', 'end', 'open', 'variable', 'universe', 'import', 'if', 'then', 'else', 'match', 'with', 'fun',
  'let', 'have', 'show', 'from', 'by', 'do', 'return', 'for', 'in', 'at', 'calc', 'suffices', 'mutual', 'private',
  'protected', 'noncomputable', 'partial', 'unsafe', 'axiom', 'opaque', 'set_option', 'attribute', 'macro', 'syntax',
  'macro_rules', 'elab', 'notation', 'infix', 'infixl', 'infixr', 'prefix', 'postfix', 'termination_by',
  'decreasing_by', 'extends', 'Type', 'Prop', 'Sort', 'local', 'scoped', 'unless', 'mut', 'using', 'generalizing',
]);
export const TACTICS = new Set([
  'intro', 'intros', 'exact', 'apply', 'refine', 'rfl', 'simp', 'simp_all', 'simpa', 'omega', 'decide', 'cases', 'rcases',
  'obtain', 'induction', 'constructor', 'left', 'right', 'exists', 'use', 'rw', 'rewrite', 'rwa', 'unfold', 'assumption',
  'contradiction', 'exfalso', 'trivial', 'norm_num', 'ring', 'linarith', 'nlinarith', 'positivity', 'conv', 'funext',
  'ext', 'congr', 'specialize', 'generalize', 'subst', 'injection', 'split', 'by_cases', 'by_contra', 'push_neg',
  'contrapose', 'aesop', 'grind', 'bv_decide', 'native_decide', 'first', 'try', 'repeat', 'all_goals', 'any_goals',
  'focus', 'case', 'next', 'done', 'skip', 'nofun', 'nomatch', 'revert', 'clear', 'rename_i', 'change', 'symm', 'trans',
  'exact_mod_cast', 'norm_cast', 'field_simp', 'gcongr', 'interval_cases', 'fin_cases', 'nth_rewrite', 'admit',
  'exact?', 'apply?', 'rw?', 'simp?', 'constructor!', 'and_intros', 'iterate', 'fail', 'sorry',
]);
const DECL_KW = new Set(['theorem', 'lemma', 'def', 'abbrev', 'instance', 'structure', 'class', 'inductive', 'axiom', 'opaque']);

export function escapeHtml(s) {
  return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

/** Escape text and give every known glyph its spoken reading and input hint. */
export function glyphs(text) {
  let out = '';
  let last = 0;
  const s = String(text);
  for (const m of s.matchAll(GLYPH_RX)) {
    out += escapeHtml(s.slice(last, m.index));
    const g = GLYPH.get(m[0]);
    out += `<span class="u"><span aria-hidden="true">${escapeHtml(m[0])}</span><span class="vh"> ${escapeHtml(g.say)} </span><span class="ih" aria-hidden="true">${escapeHtml(g.ab)}</span></span>`;
    last = m.index + m[0].length;
  }
  return out + escapeHtml(s.slice(last));
}

/* ------------------------------------------------------------------ */
/* Course labels                                                       */
/* ------------------------------------------------------------------ */

// `-- @at s1 -- @safe` ends a line of a worked proof: `@at` names the line for the generated
// states, `@safe` / `@choice` is its SAFE or CHOICE label (§3.5). Pages show the label as a badge
// beside the line and never show or copy the comments themselves (DECISIONS/open-05-engine-requests §5.3).
const LABEL_TAIL = /(?:\s*--\s*@(?:at\s+[A-Za-z][\w-]*|safe|choice)\b)+\s*$/;

/** Split course labels off the end of each line. Returns the clean text and, per line, { anchor, label }. */
export function stripLabels(src) {
  const labels = [];
  const text = String(src).replace(/\r\n?/g, '\n').split('\n').map((line, k) => {
    const m = LABEL_TAIL.exec(line);
    if (!m) return line;
    const tail = m[0];
    const anchor = (/@at\s+([A-Za-z][\w-]*)/.exec(tail) || [])[1] || null;
    const label = /@safe\b/.test(tail) ? 'safe' : /@choice\b/.test(tail) ? 'choice' : null;
    labels[k] = { anchor, label };
    return line.slice(0, m.index).replace(/\s+$/, '');
  }).join('\n');
  return { text, labels };
}

/** The SAFE / CHOICE badge (word plus shape, never colour alone); same markup as the proof states. */
export function labelBadge(label, anchor) {
  if (label !== 'safe' && label !== 'choice') return '';
  const what = label === 'safe' ? 'SAFE: a reversible step; it cannot make the goal unprovable' : 'CHOICE: a creative step; a different choice can lead to a dead end';
  return `<span class="badge ${label} ln-badge" title="${escapeHtml(what)}${anchor ? ` (course label at anchor ${escapeHtml(anchor)})` : ''}"><span class="shape" aria-hidden="true"></span>${label === 'safe' ? 'SAFE' : 'CHOICE'}</span>`;
}

/**
 * Highlight Lean source whose lines may end in course labels: returns { html, text }, where `text`
 * is the source without the labels (for copy buttons and live links) and `html` carries a badge
 * at the end of each labelled line.
 */
export function highlightLabelled(src) {
  const { text, labels } = stripLabels(src);
  if (!labels.length) return { html: highlightLean(text), text, labels };
  const lines = splitHtmlLines(highlightLean(text));
  const html = lines.map((l, k) => (labels[k]?.label ? `${l} ${labelBadge(labels[k].label, labels[k].anchor)}` : l)).join('\n');
  return { html, text, labels };
}

/** Split highlighted HTML into lines, closing and reopening spans that cross a line break. */
export function splitHtmlLines(html) {
  const lines = [];
  const stack = [];
  let cur = '';
  for (const tok of html.split(/(<[^>]+>|\n)/)) {
    if (!tok) continue;
    if (tok === '\n') { lines.push(cur + '</span>'.repeat(stack.length)); cur = stack.join(''); continue; }
    if (tok.startsWith('</')) stack.pop(); else if (tok.startsWith('<')) stack.push(tok);
    cur += tok;
  }
  lines.push(cur);
  return lines;
}

const ID_START = /[\p{L}_«]/u;
const ID_CHAR = /[\p{L}\p{N}_'!?.₀-₉ₐ-ₜ«»]/u;

/** Highlight Lean 4 source. Returns HTML. */
export function highlightLean(src) {
  const s = String(src).replace(/\r\n?/g, '\n');
  let out = '';
  let i = 0;
  let expectDecl = false;
  const span = (cls, text) => `<span class="${cls}">${glyphs(text)}</span>`;
  while (i < s.length) {
    const c = s[i];
    // Comments
    if (s.startsWith('--', i)) {
      const e = s.indexOf('\n', i);
      const text = s.slice(i, e < 0 ? s.length : e);
      out += span(/@(at|safe|choice|readonly)\b/.test(text) ? 'c an' : 'c', text);
      i += text.length;
      continue;
    }
    if (s.startsWith('/-', i)) {
      let depth = 0, j = i;
      while (j < s.length) {
        if (s.startsWith('/-', j)) { depth++; j += 2; continue; }
        if (s.startsWith('-/', j)) { depth--; j += 2; if (!depth) break; continue; }
        j++;
      }
      out += span('c', s.slice(i, j));
      i = j;
      continue;
    }
    // Strings and characters
    if (c === '"') {
      let j = i + 1;
      while (j < s.length && s[j] !== '"' && s[j] !== '\n') j += s[j] === '\\' ? 2 : 1;
      out += span('s', s.slice(i, j + 1));
      i = j + 1;
      continue;
    }
    if (c === "'" && /^'(\\.|[^\\'\n])'/u.test(s.slice(i, i + 6))) {
      const m = /^'(\\.|[^\\'\n])'/u.exec(s.slice(i, i + 6));
      out += span('s', m[0]);
      i += m[0].length;
      continue;
    }
    // Commands such as #eval, #check, #guard_msgs
    if (c === '#' && /[a-z]/.test(s[i + 1] || '')) {
      const m = /^#[a-z_]+/.exec(s.slice(i));
      out += span('k', m[0]);
      i += m[0].length;
      continue;
    }
    // Numbers
    if (/[0-9]/.test(c) && !ID_CHAR.test(s[i - 1] || ' ')) {
      const m = /^(0x[0-9a-fA-F]+|0b[01]+|\d+(\.\d+)?)/.exec(s.slice(i));
      out += span('n', m[0]);
      i += m[0].length;
      continue;
    }
    // Identifiers, keywords, tactics
    if (ID_START.test(c)) {
      let j = i + 1;
      if (c === '«') { while (j < s.length && s[j] !== '»') j++; j++; } else while (j < s.length && ID_CHAR.test(s[j])) j++;
      let word = s.slice(i, j);
      // A trailing dot belongs to the punctuation, not the name.
      while (word.endsWith('.') && word.length > 1) { word = word.slice(0, -1); j--; }
      if (expectDecl && !KEYWORDS.has(word)) { out += span('d', word); expectDecl = false; } else if (word === 'sorry') out += span('w', word);
      else if (KEYWORDS.has(word)) { out += span('k', word); if (DECL_KW.has(word)) expectDecl = true; } else if (TACTICS.has(word)) out += span('t', word);
      else out += glyphs(word);
      i = j;
      continue;
    }
    if (c === '\n') expectDecl = false;
    // Everything else, one code point at a time (glyphs keep their reading).
    const cp = String.fromCodePoint(s.codePointAt(i));
    const two = s.slice(i, i + cp.length + 1);
    if (GLYPH.has(two)) { out += glyphs(two); i += two.length; continue; }
    out += GLYPH.has(cp) ? glyphs(cp) : escapeHtml(cp);
    i += cp.length;
  }
  return out;
}
