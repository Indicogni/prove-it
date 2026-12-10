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

/**
 * Glyph, editor abbreviation, spoken reading, and (optional) where the reading changes. Also feeds
 * the reference page's Unicode table and the spoken-reading card in each lesson's strip.
 */
export const UNICODE = [
  ['∀', '\\forall', 'for all'],
  ['∃', '\\exists', 'there exists'],
  ['→', '\\to', 'implies, or to'],
  ['←', '\\l', 'from', 'inside the brackets of rw, rewrite or simp: from, rewriting right to left'],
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
  ['⊆', '\\subseteq', 'is a subset of'],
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
  ['·', '\\.', 'focus on the next goal', 'inside parentheses, as in (· + 1): the argument of this small function; between digits in prose: times'],
  ['ℕ', '\\N', 'the natural numbers'],
  ['ℤ', '\\Z', 'the integers'],
  ['ℚ', '\\Q', 'the rationals'],
  ['ℝ', '\\R', 'the reals'],
  ['≡', '\\==', 'is congruent to'],
  ['∑', '\\sum', 'the sum over'],
  ['∏', '\\prod', 'the product over'],
  ['⁻¹', '\\inv', 'inverse'],
  ['✝', '\\textdied', 'inaccessible name'],
  ['⊤', '\\top', 'top'],
  ['⊥', '\\bot', 'bottom'],
  ['≃', '\\equiv', 'is equivalent to'],
  // Chapters 32 and 35 (open-32-integrator-requests §8, open-35-engine-and-site §2). Every input below
  // was checked against the Lean 4 editor extension's abbreviations.json (2026-12-02).
  ['ᶜ', '\\compl', 'complement'],
  ['≈', '\\approx', 'is related to'],
  ['⟦', '\\[[', 'the class of'],
  ['⟧', '\\]]', 'close class'],
  ["''", "''", 'image of', "only with a space on both sides, as in f '' s; a name like h'' is not read"],
  ["⁻¹'", "\\inv'", 'inverse image of'],
  ['ε', '\\epsilon', 'epsilon'],
  ['δ', '\\delta', 'delta'],
  ['∀ᶠ', '\\forall\\^f', 'for all, eventually'],
  ['ᶠ', '\\^f', 'eventually'],
  ['⨆', '\\supr', 'the supremum over'],
  ['₁', '\\1', 'one'],
  ['₂', '\\2', 'two'],
  // Gate 43 and its twin (open-43-site-glyphs; inputs checked against the extension's abbreviations.json:
  // "_i": "ᵢ", "prec": "≺"). ∈ᵢ is the gate's own notation, read as one sign.
  ['∈ᵢ', '\\in\\_i', 'is in the range', 'Gate 43 defines it: x ∈ᵢ [lo, hi) says lo ≤ x and x < hi'],
  ['ᵢ', '\\_i', 'subscript i'],
  ['≺', '\\prec', 'comes before', 'Mathlib uses it for other orders, where it reads "precedes"'],
  ['|', '|', 'the absolute value of', 'only a bar written directly before a term, as in |x - L|; the bars of match, rcases and | cases are not read'],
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

const REWRITE_BRACKET = /\b(rw|rewrite|rwa|erw|nth_rewrite|nth_rw|simp_rw|simp|simpa|simp_all|dsimp|rw_mod_cast)\b[^\n[\]]*$/;

/**
 * The spoken reading of a glyph at position i of s. Two glyphs read by context
 * (DECISIONS/open-00-requests §11, open-03-dot-gloss, open-02-06-do-requests §4):
 *   `·` in code: at the start of a tactic line, "focus on the next goal"; inside parentheses
 *       (`(· + 1)`), "the argument of this small function". In prose: "times" between digits,
 *       otherwise no reading (it is a separator, as in "Chapter 01 · Values").
 *   `←`: "from"; inside the brackets of rw, rewrite or simp, "from, rewriting right to left".
 * Returns null for a glyph that is read as nothing.
 */
export function readingAt(s, i, code = true) {
  const g = ["⁻¹'", '⁻¹', "''", '∀ᶠ', '∈ᵢ'].find((x) => s.startsWith(x, i)) || String.fromCodePoint(s.codePointAt(i));
  const e = GLYPH.get(g);
  if (!e) return null;
  // f '' s: the image, only between spaces (h'' is a name). In prose neither '' nor | is read.
  if (g === "''") return code && /\s/.test(s[i - 1] || '') && /\s/.test(s[i + 2] || '') ? e.say : null;
  if (g === '|') {
    // The opening bar of |x|: written directly before a term, after a space, bracket or operator.
    // The bars of match, rcases and cases alternatives have a space after them; ||, |>. and <|> are operators.
    if (!code) return null;
    const prev = s[i - 1] || ' ', next = s[i + 1] || ' ';
    if (/[\s|>)\]},;]/.test(next) || /[|<\\]/.test(prev) || /[\w')\]}]/.test(prev)) return null;
    return e.say;
  }
  if (g === '·') {
    const lineStart = s.lastIndexOf('\n', i - 1) + 1;
    const before = s.slice(lineStart, i);
    const prev = before.trimEnd().slice(-1), next = s.slice(i + 1).trimStart()[0] || '';
    if (!code) return /\d/.test(prev) && /\d/.test(next) ? 'times' : null;
    if (/^\s*$/.test(before) || /(<;>|=>|\bby|;)\s*$/.test(before)) return e.say;
    const depth = [...before].reduce((n, c) => n + (c === '(' ? 1 : c === ')' ? -1 : 0), 0);
    if (depth > 0) return 'the argument of this small function';
    return /\d/.test(prev) && /\d/.test(next) ? 'times' : e.say;
  }
  if (g === '←') {
    let depth = 0;
    for (let k = i - 1; k >= 0; k--) {
      const c = s[k];
      if (c === ']') depth++;
      else if (c === '[') {
        if (depth) { depth--; continue; }
        return REWRITE_BRACKET.test(s.slice(Math.max(0, k - 80), k)) ? 'from, rewriting right to left' : e.say;
      }
    }
    return e.say;
  }
  return e.say;
}

const glyphHtml = (g, say) => (say === null ? escapeHtml(g)
  : `<span class="u${g === '∣' ? ' u-mid' : ''}"><span aria-hidden="true">${escapeHtml(g)}</span><span class="vh"> ${escapeHtml(say)} </span><span class="ih" aria-hidden="true">${escapeHtml(GLYPH.get(g).ab)}</span></span>`);

/**
 * Escape text and give every known glyph its spoken reading and input hint. `mode` is 'prose'
 * (the default: lesson text, titles, captions) or 'code' (Lean source, goals, code spans); the two
 * read `·` and `←` differently (readingAt). `∣` also gets a class, so it never looks like `|`.
 */
export function glyphs(text, mode = 'prose') {
  let out = '';
  let last = 0;
  const s = String(text);
  for (const m of s.matchAll(GLYPH_RX)) {
    out += escapeHtml(s.slice(last, m.index));
    out += glyphHtml(m[0], readingAt(s, m.index, mode === 'code'));
    last = m.index + m[0].length;
  }
  return out + escapeHtml(s.slice(last));
}
/** Lean source, goals and code spans. */
export const codeGlyphs = (text) => glyphs(text, 'code');
/** The glyph at position i of s, read in its context ('prose' or 'code'); plain text if not a glyph. */
export function glyphAt(s, i, mode = 'prose') {
  const g = s.startsWith('⁻¹', i) ? '⁻¹' : String.fromCodePoint(s.codePointAt(i));
  return GLYPH.has(g) ? glyphHtml(g, readingAt(s, i, mode === 'code')) : escapeHtml(g);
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
  const what = label === 'safe' ? 'SAFE: this kind of move never loses a provable goal' : 'CHOICE: this kind of move can lose a provable goal if chosen badly';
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
  const span = (cls, text, mode = 'code') => `<span class="${cls}">${glyphs(text, mode)}</span>`;
  while (i < s.length) {
    const c = s[i];
    // Comments
    if (s.startsWith('--', i)) {
      const e = s.indexOf('\n', i);
      const text = s.slice(i, e < 0 ? s.length : e);
      out += span(/@(at|safe|choice|readonly)\b/.test(text) ? 'c an' : 'c', text, 'prose');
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
      out += span('c', s.slice(i, j), 'prose');
      i = j;
      continue;
    }
    // Strings and characters
    if (c === '"') {
      let j = i + 1;
      while (j < s.length && s[j] !== '"' && s[j] !== '\n') j += s[j] === '\\' ? 2 : 1;
      out += span('s', s.slice(i, j + 1), 'prose');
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
      else out += glyphs(word, 'code');
      i = j;
      continue;
    }
    if (c === '\n') expectDecl = false;
    // Everything else, one code point at a time (glyphs keep their reading).
    const cp = String.fromCodePoint(s.codePointAt(i));
    const two = s.slice(i, i + cp.length + 1);
    const three = s.slice(i, i + cp.length + 2);
    if (GLYPH.has(three)) { out += glyphHtml(three, readingAt(s, i)); i += three.length; continue; }
    if (GLYPH.has(two)) { out += glyphHtml(two, readingAt(s, i)); i += two.length; continue; }
    out += GLYPH.has(cp) ? glyphHtml(cp, readingAt(s, i)) : escapeHtml(cp);
    i += cp.length;
  }
  return out;
}

/**
 * Emoji that Lean prints in pinned output (hint's report, synthInstance traces) shown as words on the
 * page, for display only: the copied text and the pinned files keep Lean's text (DECISIONS/open-30-requests
 * §16.2; the course style has no emoji). `html` is already escaped.
 */
const EMOJI_WORDS = [[/\u{1F389}\u{FE0F}?/gu, 'closed'], [/\u{2705}\u{FE0F}?/gu, 'ok'], [/\u{274C}\u{FE0F}?/gu, 'failed'], [/\u{1F4A5}\u{FE0F}?/gu, 'error']];
/** Whether a text holds one of the emoji Lean prints (a trace's result marks): its copy keeps them, and the page says so. */
export const hasEmoji = (text) => EMOJI_WORDS.some(([rx]) => new RegExp(rx.source, 'u').test(String(text)));
export function emojiWords(html) {
  let out = String(html);
  for (const [rx, w] of EMOJI_WORDS) out = out.replace(rx, `<span class="emo-w" title="Lean prints an emoji here">[${w}]</span>`);
  return out;
}
