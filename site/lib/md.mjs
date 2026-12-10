// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The course's own small markdown renderer (AUTHORING §3.2, §7.3, §7.4). Ported from the
// TLA+ course's generator. It accepts only the subset authors may use and reports anything else.
//
//   parseFrontMatter(src)          restricted YAML subset
//   render(md, ctx)                markdown + directives + data blocks + {{…}}
//   splitBeats(body)               lesson body -> [{ name, line, text }]
//   parseCommit / parseCard        data blocks
//
// ctx (all optional except where noted):
//   file           repo path of the source, for messages and relative links
//   line0          line number of md's first line in the file
//   error(msg, line) / warn(msg, line)
//   fact(key, field, o)            -> string     ({{fact}})
//   output(key, o)                 -> html       ({{output}}, :::expected; o.expected)
//   readError(key, bodyHtml, o)    -> html       (:::read-the-error)
//   builtBut(key, bodyHtml, o)     -> html       (:::built-but)
//   state(key, anchor, which, o)   -> html       (:::state)
//   steps(key, o)                  -> html       (:::steps, {{steps}})
//   tree(key, o)                   -> html       (:::tree)
//   goals(key, anchor, o)          -> html       ({{goals}})
//   figure(id, kv, o)              -> html       (:::figure)
//   misconception(id, o)           -> { belief, truth } | null
//   tactic(name, o) / name(c, o)   -> { href, title } | null  ({{tactic}}, {{name}})
//   time(chapter, lens, o)         -> string     ({{time NN code|math|both}}; {{time CPn}} passes lens null)
//   live(key, decl, o)             -> html       ({{live}})
//   version(what, o)               -> string     ({{version}}, {{date build}})
//   lesson(id)                     -> { href, title } | null
//   link(href, file)               -> { href } | { repo, exists } | null
//   lab(id, args, line)            -> html       (:::lab)
//   exercises(line)                -> html       (:::exercises)
//   lessonId                       data-lesson on commit blocks
//   base                           the site base path, default /learn/prove-it/
//   collect                        object that receives commits, cards, fences, directives, allows, subs

import { escapeHtml, glyphs, codeGlyphs, glyphAt, highlightLabelled, emojiWords, hasEmoji } from './lean-highlight.mjs';

export { escapeHtml };

/* ------------------------------------------------------------------ */
/* Front matter                                                        */
/* ------------------------------------------------------------------ */

const FM_KEY = /^([a-z_][a-z0-9_]*):(.*)$/;

function fmScalar(raw) {
  const v = raw.trim();
  if (/^".*"$/.test(v) || /^'.*'$/.test(v)) return v.slice(1, -1);
  if (/^-?\d+$/.test(v)) return Number(v);
  return v;
}

/** Drop a trailing " # comment" that sits outside quotes. */
function fmStripComment(v) {
  let q = null;
  for (let k = 0; k < v.length; k++) {
    const c = v[k];
    if (q) { if (c === q) q = null; continue; }
    if (c === '"') { q = c; continue; }
    if (c === '#' && k > 0 && /\s/.test(v[k - 1]) && (k + 1 === v.length || /\s/.test(v[k + 1]))) return v.slice(0, k).trimEnd();
  }
  return v;
}

/**
 * The items of a flow list's inner text, split at the commas outside double quotes, as the
 * engine's reader (tools/Common/FrontMatter.lean) splits them. A double-quoted item may hold `,`,
 * `[`, `]`, `{` and `}` (`"{ x := … }"`, `"⟨hp, hq⟩"`) and is compared without its quotes; an
 * unquoted item may hold anything but a comma, and may not start with `[` (no nested lists).
 * Returns { items, error }.
 */
export function splitFlowList(inner) {
  const raw = [];
  let cur = '';
  let q = false;
  for (const ch of inner) {
    if (ch === '"') q = !q;
    if (ch === ',' && !q) { raw.push(cur); cur = ''; } else cur += ch;
  }
  if (q) return { items: [], error: 'a quoted item is not closed' };
  raw.push(cur);
  if (raw.length === 1 && !raw[0].trim()) return { items: [], error: null };
  const items = [];
  for (const r of raw) {
    const t = r.trim();
    if (!t) return { items, error: raw.length > 1 && r === raw[raw.length - 1] ? 'a flow list ends with a comma' : 'a flow list item is empty' };
    if (t.startsWith('"')) {
      if (!/^"[^"]*"$/.test(t)) return { items, error: `text after a quoted item: ${t}` };
      items.push({ text: t.slice(1, -1), quoted: true });
    } else {
      if (t.startsWith('[')) return { items, error: `nested lists are not allowed: ${t}` };
      if (t.includes('"')) return { items, error: `a double quote inside an unquoted item: ${t}` };
      items.push({ text: t, quoted: false });
    }
  }
  return { items, error: null };
}

/**
 * Parse the restricted front-matter subset: "key: value" lines whose value is a
 * string, an integer or a flow list [a, b]. A trailing " # comment" is dropped.
 * Flow-list items may be double-quoted to hold `,`, `[`, `]`, `{` or `}`.
 * Returns { data, body, bodyLine, errors }.
 */
export function parseFrontMatter(src) {
  const text = String(src).replace(/\r\n?/g, '\n');
  const errors = [];
  if (!text.startsWith('---\n')) return { data: null, body: text, bodyLine: 1, errors };
  const end = text.indexOf('\n---\n', 3);
  const endAtEof = end < 0 && text.endsWith('\n---');
  if (end < 0 && !endAtEof) {
    errors.push({ line: 1, msg: 'front matter is not closed with ---' });
    return { data: null, body: text, bodyLine: 1, errors };
  }
  const block = text.slice(4, end < 0 ? text.length - 4 : end);
  const data = {};
  const lines = block.split('\n');
  lines.forEach((raw, k) => {
    const line = k + 2;
    if (!raw.trim()) return;
    if (/^\s/.test(raw)) { errors.push({ line, msg: 'front matter does not allow nesting or indented lines' }); return; }
    const m = FM_KEY.exec(raw);
    if (!m) { errors.push({ line, msg: `front matter line is not "key: value": ${raw}` }); return; }
    const v = fmStripComment(m[2].trim()).trim();
    if (!v) { errors.push({ line, msg: `front matter key "${m[1]}" has no value` }); return; }
    if (/^[&*!|>{]/.test(v)) { errors.push({ line, msg: `front matter value for "${m[1]}" uses YAML features outside the subset` }); return; }
    if (m[1] in data) { errors.push({ line, msg: `front matter key "${m[1]}" is repeated` }); return; }
    if (v.startsWith('[')) {
      if (!v.endsWith(']')) { errors.push({ line, msg: `flow list for "${m[1]}" is not closed` }); return; }
      const { items, error } = splitFlowList(v.slice(1, -1));
      if (error) { errors.push({ line, msg: `flow list for "${m[1]}" may hold only scalars: ${error}` }); return; }
      data[m[1]] = items.map((x) => (x.quoted ? x.text : fmScalar(x.text)));
    } else data[m[1]] = fmScalar(v);
  });
  const bodyStart = end < 0 ? text.length : end + 5;
  const bodyLine = text.slice(0, bodyStart).split('\n').length;
  return { data, body: text.slice(bodyStart), bodyLine, errors };
}

/* ------------------------------------------------------------------ */
/* Helpers                                                             */
/* ------------------------------------------------------------------ */

export function slugify(s) {
  // GitHub-style heading anchors (used for HINTS.md anchors too).
  return String(s).trim().toLowerCase().replace(/<[^>]+>/g, '').replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
}

export function stripInline(s) {
  return String(s).replace(/`([^`]*)`/g, '$1').replace(/\*\*?([^*]+)\*\*?/g, '$1').replace(/\[([^\]]*)\]\([^)]*\)/g, '$1');
}

/**
 * Lesson and chapter titles may hold code spans (`` `rw` is find and replace ``): pages show them
 * as <code> (DECISIONS/open-09-title-backticks); <title>, descriptions and JSON get plain text.
 */
export function titleHtml(t) {
  return String(t).split(/(`[^`]+`)/).map((p) => (/^`[^`]+`$/.test(p) ? `<code>${codeGlyphs(p.slice(1, -1))}</code>` : glyphs(p))).join('');
}
export const titleText = (t) => String(t).replace(/`([^`]+)`/g, '$1');

/**
 * Inline text for a <summary>: a link there navigates instead of toggling the fold, and axe reports
 * it as nested-interactive (Phase 5, 12-06), so {{lesson}} references and links become plain text.
 */
export function summaryInline(s, ctx, line) {
  return renderInline(s, ctx, line).replace(/<a\b([^>]*)>/g, (all, attrs) => `<span class="${/class="lesson-ref"/.test(attrs) ? 'lesson-ref' : 'sum-ref'}">`).replace(/<\/a>/g, '</span>');
}

/** Parse directive arguments: positional words and key=value / key="quoted value". */
export function parseArgs(s) {
  const pos = [];
  const kv = {};
  const rx = /([A-Za-z_][\w-]*)=("([^"]*)"|'([^']*)'|(\S+))|"([^"]*)"|(\S+)/g;
  let m;
  while ((m = rx.exec(s || ''))) {
    if (m[1]) kv[m[1]] = m[3] ?? m[4] ?? m[5];
    else pos.push(m[6] ?? m[7]);
  }
  return { pos, kv };
}

const NOOP = () => {};

/* ------------------------------------------------------------------ */
/* Inline                                                              */
/* ------------------------------------------------------------------ */

const ESCAPABLE = '\\`*_{}[]()#+-.!|<>';

function findClose(s, from, tok) {
  for (let j = from; j < s.length; j++) {
    if (s[j] === '\\') { j++; continue; }
    if (s[j] === '`') {
      let k = j; while (s[k] === '`') k++;
      const run = s.slice(j, k);
      const e = s.indexOf(run, k);
      if (e < 0) return -1;
      j = e + run.length - 1;
      continue;
    }
    if (s.startsWith(tok, j)) {
      if (tok === '*' && (s[j + 1] === '*' || s[j - 1] === '*')) { if (s[j + 1] === '*') j++; continue; }
      return j;
    }
  }
  return -1;
}

export function renderInline(s, ctx = {}, line) {
  const err = ctx.error || NOOP;
  let out = '';
  let i = 0;
  while (i < s.length) {
    const c = s[i];
    if (c === '`') {
      let k = i; while (s[k] === '`') k++;
      const run = s.slice(i, k);
      const e = s.indexOf(run, k);
      if (e > 0) {
        let code = s.slice(k, e);
        if (/^ .* $/.test(code) && code.trim()) code = code.slice(1, -1);
        // "turns `\forall` into `∀`" already says what to type: no input-hint gloss repeats it (Phase 5, /start/).
        const said = /\\[A-Za-z_]+`?\s+(?:into|to|becomes)\s+$/.test(s.slice(Math.max(0, i - 40), i));
        out += `<code>${said ? codeGlyphs(code).replace(/<span class="ih"[^>]*>[^<]*<\/span>/g, '') : codeGlyphs(code)}</code>`;
        i = e + run.length;
        continue;
      }
      out += escapeHtml(run); i = k; continue;
    }
    if (c === '\\' && ESCAPABLE.includes(s[i + 1] || '\0')) { out += escapeHtml(s[i + 1]); i += 2; continue; }
    if (c !== '<' && c !== '>' && c !== '&' && c !== '"' && /[^\x00-\x7f]/.test(c)) {
      const cp = String.fromCodePoint(s.codePointAt(i));
      const n = cp.length + (s[i + cp.length] === '¹' ? 1 : 0);
      // `·` between digits reads "times"; elsewhere in prose it has no reading (lean-highlight readingAt).
      out += n > cp.length ? glyphs(s.slice(i, i + n)) : glyphAt(s, i, 'prose');
      i += n;
      continue;
    }
    if (s.startsWith('{{', i)) {
      const e = s.indexOf('}}', i);
      if (e > 0) { out += substitute(s.slice(i + 2, e), ctx, line, false); i = e + 2; continue; }
    }
    if (s.startsWith('**', i)) {
      const e = findClose(s, i + 2, '**');
      if (e > i + 2) { out += `<strong>${renderInline(s.slice(i + 2, e), ctx, line)}</strong>`; i = e + 2; continue; }
    }
    if (c === '*' && s[i + 1] !== ' ' && s[i + 1] !== '*') {
      const e = findClose(s, i + 1, '*');
      if (e > i + 1) { out += `<em>${renderInline(s.slice(i + 1, e), ctx, line)}</em>`; i = e + 1; continue; }
    }
    if (c === '[') {
      const close = findClose(s, i + 1, ']');
      if (close > 0 && s[close + 1] === '(') {
        const pe = s.indexOf(')', close + 2);
        if (pe > 0) {
          const text = s.slice(i + 1, close);
          const href = s.slice(close + 2, pe).trim();
          out += renderLink(text, href, ctx, line);
          i = pe + 1;
          continue;
        }
      }
    }
    if (s.startsWith('<!--', i)) {
      const e = s.indexOf('-->', i);
      const body = e > 0 ? s.slice(i + 4, e).trim() : '';
      if (e > 0 && /^lint-allow:/.test(body)) {
        if (ctx.collect) (ctx.collect.allows ||= []).push({ line, text: body });
        i = e + 3;
        continue;
      }
      // the bounds of a table generated from ai/TAXONOMY.md (scripts/ci/taxonomy.mjs): invisible
      if (e > 0 && /^\/?taxonomy\b/.test(body)) { i = e + 3; continue; }
    }
    if (c === '<' && /^<\/?[A-Za-z!][^>]*>/.test(s.slice(i))) err('raw HTML is not allowed in lesson markdown', line);
    out += escapeHtml(c);
    i++;
  }
  return out;
}

function renderLink(text, href, ctx, line) {
  const inner = renderInline(text, ctx, line);
  const err = ctx.error || NOOP;
  if (/^https?:\/\//.test(href)) return `<a class="ext" href="${escapeHtml(href)}" rel="noopener noreferrer">${inner}</a>`;
  if (/^mailto:/.test(href)) return `<a href="${escapeHtml(href)}">${inner}</a>`;
  const base = ctx.base || BASE;
  if (href.startsWith('#') || href.startsWith(base)) return `<a href="${escapeHtml(href)}">${inner}</a>`;
  if (href.startsWith('/')) { err(`root-absolute link outside ${base}: ${href}`, line); return inner; }
  const r = ctx.link ? ctx.link(href, ctx.file) : null;
  if (r && r.href) return `<a href="${escapeHtml(r.href)}">${inner}</a>`;
  if (r && r.repo) {
    if (!r.exists) err(`link to a repository path that does not exist: ${href}`, line);
    return `<span class="repolink">${inner} <code class="path" title="in the course repository">${escapeHtml(r.repo)}</code></span>`;
  }
  err(`cannot resolve link: ${href}`, line);
  return inner;
}

const BASE = '/learn/prove-it/';

/** Substitution kinds (§3.2). An unknown kind or key fails the build. */
export const SUBSTITUTIONS = ['fact', 'output', 'goals', 'steps', 'lesson', 'tactic', 'name', 'live', 'version', 'date', 'time'];

function substitute(expr, ctx, line, block) {
  const err = ctx.error || NOOP;
  const parts = expr.trim().split(/\s+/);
  const [kind, key, field] = parts;
  const fail = (msg) => { err(msg, line); return `<span class="subst-missing">[${escapeHtml(expr)}]</span>`; };
  if (ctx.collect) (ctx.collect.subs ||= []).push({ kind, key, field, line });
  const need = (n, shape) => (parts.length === n ? null : fail(`{{${kind}}} takes ${shape}: {{${expr}}}`));
  switch (kind) {
    case 'fact': {
      const bad = need(3, 'a key and a field'); if (bad) return bad;
      if (!ctx.fact) return fail('facts are not available here');
      const v = ctx.fact(key, field, { line });
      if (v === null || v === undefined) return `<span class="subst-missing">[${escapeHtml(expr)}]</span>`;
      return `<span class="fact" data-fact="${escapeHtml(key + ' ' + field)}">${escapeHtml(v)}</span>`;
    }
    case 'lesson': {
      const bad = need(2, 'one lesson ID'); if (bad) return bad;
      const l = ctx.lesson ? ctx.lesson(key, { line }) : null;
      if (!l) return fail(`unknown lesson in {{lesson ${key}}}`);
      // A planned lesson (scheduled, not written yet) is named without a link (DECISIONS/open-00-requests §22).
      if (!l.href) return `<span class="lesson-ref planned"${l.planned ? ' title="in preparation"' : ''}><span class="lid">${escapeHtml(key)}</span>${l.title ? ` ${titleHtml(l.title)}` : ''}${l.planned ? ' <span class="prep">in preparation</span>' : ''}</span>`;
      return `<a class="lesson-ref" href="${escapeHtml(l.href)}"><span class="lid">${escapeHtml(key)}</span> ${titleHtml(l.title)}</a>`;
    }
    case 'output': case 'steps': {
      // {{output <key> lean}} shows only Lean's own messages, without the checker's lines (open-04-output-wrapper).
      const lean = kind === 'output' && parts.length === 3 && field === 'lean';
      const bad = lean ? null : need(2, kind === 'output' ? 'one key, optionally followed by lean' : 'one key'); if (bad) return bad;
      // Inside a sentence (a card's q or a), {{output <key>}} and {{output <key> lean}} quote Lean's first
      // message (open-11-integrator-requests §5, open-24-engine-messages §5).
      if (!block && kind === 'output' && ctx.outputInline) return ctx.outputInline(key, { line }) ?? '';
      if (!block) return fail(`{{${kind}}} must stand on its own line${kind === 'output' ? ' (inside a card, write {{output <key> lean}})' : ''}`);
      const f = ctx[kind];
      if (!f) return fail(`${kind} is not available here`);
      return f(key, { line, lean }) ?? '';
    }
    case 'goals': {
      const bad = need(2, 'key@anchor'); if (bad) return bad;
      const m = /^(.+)@([A-Za-z][\w-]*)$/.exec(key);
      if (!m) return fail(`{{goals}} needs key@anchor: {{${expr}}}`);
      if (!ctx.goals) return fail('proof states are not available here');
      return ctx.goals(m[1], m[2], { line }) ?? '';
    }
    case 'tactic': {
      const bad = need(2, 'one tactic name'); if (bad) return bad;
      const r = ctx.tactic ? ctx.tactic(key, { line }) : null;
      if (!r) return fail(`unknown tactic in {{tactic ${key}}}`);
      return `<a class="tactic-ref" href="${escapeHtml(r.href)}"${r.title ? ` title="${escapeHtml(r.title)}"` : ''}><code>${codeGlyphs(key)}</code></a>`;
    }
    case 'name': {
      const bad = need(2, 'one constant name'); if (bad) return bad;
      const r = ctx.name ? ctx.name(key, { line }) : null;
      if (!r) return fail(`unknown constant in {{name ${key}}}`);
      return `<a class="name-ref" href="${escapeHtml(r.href)}"${r.title ? ` title="${escapeHtml(r.title)}"` : ''}><code>${codeGlyphs(key)}</code></a>`;
    }
    case 'time': {
      // {{time NN code|math|both}}: the generated core time of a chapter for one lens (§3.4).
      // {{time CPn}}: the generated time of a checkpoint, the sum of its parts' own estimates
      // (DECISIONS/open-CP3M-requests §9), so a set's README quotes the figure its page shows.
      if (parts.length === 2) {
        if (!/^CP\d+(-[SM])?$/.test(key)) return fail(`{{time}} with one argument takes a checkpoint ID (CP1, CP2, CP3-S, …): {{${expr}}}`);
        const v = ctx.time ? ctx.time(key, null, { line }) : null;
        if (v === null || v === undefined) return fail(`no generated time for checkpoint ${key}`);
        return `<span class="fact" data-time="${escapeHtml(key)}">${escapeHtml(v)}</span>`;
      }
      const bad = need(3, 'a chapter number and a lens (code, math or both), or one checkpoint ID'); if (bad) return bad;
      if (!/^\d\d$/.test(key) || !['code', 'math', 'both'].includes(field)) return fail(`{{time}} takes a chapter number and code, math or both: {{${expr}}}`);
      const v = ctx.time ? ctx.time(key, field, { line }) : null;
      if (v === null || v === undefined) return fail(`no generated time for chapter ${key}`);
      return `<span class="fact" data-time="${escapeHtml(key + ' ' + field)}">${escapeHtml(v)}</span>`;
    }
    case 'live': {
      const bad = need(2, 'key or key#decl'); if (bad) return bad;
      const [k, decl] = key.split('#');
      if (!ctx.live) return fail('live links are not available here');
      return ctx.live(k, decl || null, { line, block }) ?? '';
    }
    case 'version': case 'date': {
      const bad = need(2, kind === 'date' ? '"build"' : '"lean" or "mathlib"'); if (bad) return bad;
      const ok = kind === 'date' ? key === 'build' : ['lean', 'mathlib'].includes(key);
      if (!ok) return fail(`unknown {{${kind} ${key}}}`);
      const v = ctx.version ? ctx.version(kind === 'date' ? 'date' : key, { line }) : null;
      if (v === null || v === undefined) return fail(`no ${kind === 'date' ? 'build date in the generated/facts/ headers' : key === 'lean' ? 'Lean version in lean-toolchain' : 'Mathlib version in math/lake-manifest.json'}`);
      return `<span class="fact">${escapeHtml(v)}</span>`;
    }
    default:
      return fail(`unknown substitution {{${expr}}}`);
  }
}

/** Replace {{fact …}} inside data blocks with the plain value. */
function substituteData(s, ctx, line) {
  return s.replace(/\{\{\s*fact\s+(\S+)\s+(\S+)\s*\}\}/g, (all, key, field) => {
    const v = ctx.fact ? ctx.fact(key, field, { line, raw: true }) : null;
    return v === null || v === undefined ? all : String(v);
  });
}

/* ------------------------------------------------------------------ */
/* Data blocks                                                         */
/* ------------------------------------------------------------------ */

function dataLines(text, line0) {
  return text.split('\n').map((raw, k) => ({ raw, line: line0 + k }))
    .filter((l) => l.raw.trim() && !/^\s*#/.test(l.raw))
    .map((l) => {
      const m = /^([a-z_]+):\s?(.*)$/.exec(l.raw.replace(/\s{2,}#\s.*$/, '').trimEnd());
      return m ? { key: m[1], value: m[2].trim(), line: l.line } : { key: null, value: l.raw, line: l.line };
    });
}

const splitBar = (v) => v.split(/\s\|\s/).map((x) => x.trim());

export const BANDS = ['exact', 'close', 'low', 'high', 'other'];

export function parseCommit(text, line0, err = NOOP) {
  const c = { id: null, kind: null, prompt: null, choices: [], feedback: {}, answer: null, bands: {}, values: [], exact: false, line: line0 };
  for (const l of dataLines(text, line0)) {
    if (!l.key) { err(`commit block line is not "key: value": ${l.value}`, l.line); continue; }
    switch (l.key) {
      case 'id': case 'kind': case 'prompt': case 'answer':
        if (c[l.key] !== null) err(`commit key "${l.key}" is repeated`, l.line);
        c[l.key] = l.value; break;
      case 'choice': {
        const [key, label, ...flags] = splitBar(l.value);
        const ch = { key, label, correct: false, misc: null, line: l.line };
        for (const f of flags) {
          if (f === 'correct') ch.correct = true;
          else if (f.startsWith('misc=')) ch.misc = f.slice(5);
          else err(`unknown choice flag "${f}"`, l.line);
        }
        if (!key || !label) err('choice needs "key | text"', l.line);
        c.choices.push(ch); break;
      }
      case 'feedback': {
        const [key, ...rest] = splitBar(l.value);
        if (!key || !rest.length) err('feedback needs "key | text"', l.line);
        c.feedback[key] = rest.join(' | '); break;
      }
      case 'band': {
        const [name, text2, ...flags] = splitBar(l.value);
        const b = { text: text2 || '', misc: null, line: l.line };
        for (const f of flags) {
          if (f.startsWith('misc=')) b.misc = f.slice(5);
          else err(`unknown band flag "${f}"`, l.line);
        }
        // A per-value band (`band: =3 | … | misc=…`) catches one wrong answer exactly; it is
        // matched before the percentage bands (DECISIONS/open-00-requests §19).
        if (/^=/.test(name || '')) {
          if (!/^=-?\d+$/.test(name)) err(`a per-value band is "=" and a whole number (got "${name}")`, l.line);
          else if (c.values.some((v) => v.value === Number(name.slice(1)))) err(`band "${name}" is repeated`, l.line);
          else c.values.push({ ...b, value: Number(name.slice(1)) });
          break;
        }
        if (!BANDS.includes(name)) err(`unknown band "${name}" (use ${BANDS.join(', ')}, or =<number> for one value)`, l.line);
        c.bands[name] = b; break;
      }
      case 'exact':
        // `exact: true`: only the exact answer is right; a guess within 10 % is still wrong (open-01-number-commit-close).
        if (!['true', 'false'].includes(l.value)) err('commit key "exact" is true or false', l.line);
        c.exact = l.value === 'true'; break;
      default: err(`unknown commit key "${l.key}"`, l.line);
    }
  }
  return c;
}

export function parseCard(text, line0, err = NOOP) {
  const c = { id: null, q: null, a: null, line: line0 };
  for (const l of dataLines(text, line0)) {
    if (!l.key || !['id', 'q', 'a'].includes(l.key)) { err(`card block allows only id, q and a: ${l.value}`, l.line); continue; }
    if (c[l.key] !== null) err(`card key "${l.key}" is repeated`, l.line);
    c[l.key] = l.value;
  }
  return c;
}

const BAND_LABEL = { exact: 'Exactly right', close: 'Within 10 %', low: 'Under by more than half', high: 'More than double', other: 'Anything else' };
// Below zero "half" and "double" read the wrong way; the bands are distances there (open-33-02-requests §3).
const BAND_LABEL_NEG = { low: 'Below it by more than half its size', high: 'Above it by more than its size' };

/**
 * The band of a whole-number guess, by distance so that it reads the same way for a negative answer:
 * exact; close (within 10 % of the answer's size); low (below it by more than half its size); high
 * (above it by more than its size); other. For an answer of 0 or more this is the old rule (low under
 * half, high over double). course.js bandFor is a copy of it.
 */
export function bandOf(guess, answer) {
  const g = Number(guess), a = Number(answer);
  if (g === a) return 'exact';
  const d = Math.abs(g - a), m = Math.abs(a);
  if (d <= m * 0.1) return 'close';
  if (g < a && d > m / 2) return 'low';
  if (g > a && d > m) return 'high';
  return 'other';
}

/**
 * Can some whole-number guess land in this band (course.js bandFor: exact, then within 10 %, then
 * under half, then over double, then anything else)? "close" needs a whole number other than the
 * answer within 10 % of it; "other" needs one between half and double that is not close
 * (open-site-fixer §16).
 */
export function bandReachable(band, answer) {
  const a = Number(answer);
  if (!Number.isInteger(a)) return true;
  const close = (g) => g !== a && Math.abs(g - a) <= Math.abs(a) * 0.1;
  if (band === 'exact' || band === 'low' || band === 'high') return true;
  if (band === 'close') return Math.floor(Math.abs(a) * 0.1) >= 1;
  if (band === 'other') {
    const m = Math.abs(a);
    for (let g = Math.ceil(a - m / 2); g <= Math.floor(a + m); g++) if (bandOf(g, a) === 'other') return true;
    return false;
  }
  return true;
}

function renderCommit(c, ctx) {
  const id = escapeHtml(c.id || 'x');
  const attrs = [`class="commit"`, `id="commit-${id}"`, `data-commit="${id}"`, `data-kind="${escapeHtml(c.kind || '')}"`];
  if (ctx.lessonId) attrs.push(`data-lesson="${escapeHtml(ctx.lessonId)}"`);
  const inl = (s) => renderInline(s || '', ctx, c.line);
  let body = '';
  let answers = '';
  if (c.kind === 'choice') {
    const letters = 'ABCDEFGHIJ';
    body = `<ol class="choices">` + c.choices.map((ch, k) =>
      `<li data-choice="${escapeHtml(ch.key)}"${ch.correct ? ' data-correct=""' : ''}${ch.misc ? ` data-misc="${escapeHtml(ch.misc)}"` : ''}>` +
      `<span class="ck" aria-hidden="true">${letters[k] || k + 1}</span><span class="ct">${inl(ch.label)}</span></li>`).join('') + `</ol>`;
    const right = c.choices.findIndex((ch) => ch.correct);
    answers = `<p class="answer-line"><span class="lbl">Answer</span> ${right >= 0 ? `<span class="ck" aria-hidden="true">${letters[right]}</span> <span class="answer-text">${inl(c.choices[right].label)}</span>` : ''}</p>` +
      `<dl class="feedback">` + c.choices.map((ch, k) => {
        const fb = ch.correct ? (c.feedback[ch.key] || '') : c.feedback[ch.key];
        if (!fb) return '';
        return `<div data-for="${escapeHtml(ch.key)}"><dt>If you picked ${letters[k]}</dt><dd>${inl(fb)}</dd></div>`;
      }).join('') + `</dl>`;
  } else if (c.kind === 'number') {
    attrs.push(`data-answer="${escapeHtml(c.answer ?? '')}"`);
    if (c.exact) attrs.push('data-exact=""');
    body = `<p class="numhint">Your answer is a whole number.</p>`;
    const label = (b) => (b === 'close' && c.exact ? 'Within 10 %, but not exact' : Number(c.answer) < 0 && BAND_LABEL_NEG[b] ? BAND_LABEL_NEG[b] : BAND_LABEL[b]);
    // The exact explanation shows; the band the learner hit is copied beside it (course.js); every
    // other band waits behind "Other answers". A band no whole number can reach is left out.
    const reach = (b) => bandReachable(b, c.answer);
    const rest = BANDS.filter((b) => c.bands[b] && b !== 'other' && b !== 'exact' && reach(b)).map((b) =>
      `<div data-for="${b}"><dt>${label(b)}</dt><dd>${inl(c.bands[b].text)}</dd></div>`).join('') +
      c.values.map((v) => `<div data-for="=${v.value}"><dt>If you said ${v.value}</dt><dd>${inl(v.text)}</dd></div>`).join('') +
      (c.bands.other && reach('other') ? `<div data-for="other"><dt>${BAND_LABEL.other}</dt><dd>${inl(c.bands.other.text)}</dd></div>` : '');
    answers = `<p class="answer-line"><span class="lbl">Answer</span> <span class="answer-text fact">${escapeHtml(c.answer ?? '')}</span></p>` +
      `<dl class="feedback">${c.bands.exact ? `<div data-for="exact"><dt>${label('exact')}</dt><dd>${inl(c.bands.exact.text)}</dd></div>` : ''}</dl>` +
      `<dl class="feedback band-hit"></dl>` +
      (rest ? `<details class="fold other-bands"><summary><span class="fold-q">Other answers</span></summary><div class="fold-body"><dl class="feedback">${rest}</dl></div></details>` : '');
  }
  return `<div ${attrs.join(' ')}>` +
    `<p class="kicker"><span>Commit</span> <span class="cid">${id}</span></p>` +
    `<p class="prompt">${inl(c.prompt)}</p>${body}` +
    `<div class="commit-answers" data-answers="${id}">${answers}</div></div>`;
}

/* ------------------------------------------------------------------ */
/* Directives                                                          */
/* ------------------------------------------------------------------ */

export const DIRECTIVES = ['reveal', 'fold', 'math', 'lean', 'misconception', 'paper', 'read-the-error', 'not-proved', 'built-but',
  'familiar', 'from-code', 'from-math', 'deeper', 'preview', 'two-handed', 'lab', 'state', 'steps', 'tree', 'figure', 'exercises', 'expected', 'workbench', 'instances', 'deps'];
/** §3.2: these have no body and no closing :::. `:::workbench` embeds the reference page's editor card. */
export const SELF_CLOSING = new Set(['exercises', 'expected', 'state', 'figure', 'workbench', 'instances', 'deps']);
/** Retired names from the draft and the TLA+ course, with the directive that replaced them. */
const RETIRED = { 'did-not-show': 'not-proved', 'doesnt-buy': 'not-proved scope=system', 'first-time': 'a first-time lesson NN-00 (§2.7)', tlc: 'lean', lying: 'built-but' };

const CALLOUT = {
  math: { label: 'Math', glyph: '∀', cls: 'callout math' },
  lean: { label: 'Lean', glyph: '⊢', cls: 'callout lean' },
  paper: { label: 'On paper', glyph: '¶', cls: 'callout paper' },
  'not-proved': { label: 'What this proof does not establish', glyph: '◌', cls: 'callout np' },
  'not-proved-system': { label: 'What this does not buy the system around it', glyph: '◌', cls: 'callout np system' },
};
const LENS_LABEL = { code: 'Familiar if you program: skim this', math: 'Familiar if you write proofs: skim this' };
const PERSONA = {
  'from-code': { k: 'From code', lens: 'code' },
  'from-math': { k: 'From math', lens: 'math' },
  deeper: { k: 'Deeper', lens: '' },
  preview: { k: 'Read, do not write yet', lens: '' },
};

function renderSource(src, ctx, line) {
  if (!src) return '';
  if (/^https?:\/\//.test(src)) {
    return `<p class="src"><span class="lbl">Source</span> <a class="ext" href="${escapeHtml(src)}" rel="noopener noreferrer">${escapeHtml(src.replace(/^https?:\/\//, ''))}</a></p>`;
  }
  const r = ctx.link ? ctx.link(src, ctx.file, { root: true }) : null;
  if (r && r.href) return `<p class="src"><span class="lbl">Source</span> <a href="${escapeHtml(r.href)}">${escapeHtml(src)}</a></p>`;
  if (r && r.repo && !r.exists) (ctx.error || NOOP)(`src= path does not exist in the repository: ${src}`, line);
  return `<p class="src"><span class="lbl">Source</span> <code class="path" title="in the course repository">${escapeHtml(r?.repo || src)}</code></p>`;
}

function renderDirective(name, argStr, bodyLines, line, ctx) {
  const err = ctx.error || NOOP;
  const { pos, kv } = parseArgs(argStr);
  const col = ctx.collect;
  if (col) (col.directives ||= []).push({ name, args: { pos, kv }, raw: argStr || '', line, body: bodyLines.join('\n') });
  const inner = () => renderBlocks(bodyLines, { ...ctx, line0: line + 1, inDirective: name });
  const o = { line };
  switch (name) {
    case 'reveal': {
      const id = pos[0];
      if (!id) err(':::reveal needs a commit id', line);
      const rid = escapeHtml(id || 'x');
      return `<section class="reveal" id="reveal-${rid}" data-reveal-for="${rid}" aria-labelledby="reveal-${rid}-h">` +
        `<h3 class="reveal-h" id="reveal-${rid}-h" tabindex="-1"><span class="lbl">Reveal</span> for commit ${rid}</h3>${inner()}</section>`;
    }
    case 'fold': {
      const title = (argStr || '').trim();
      if (!title) err(':::fold needs a title', line);
      const m = /^(Write something before opening)\s*:?\s*(.*)$/.exec(title);
      const sum = m ? `<span class="fold-k">${m[1]}</span><span class="fold-q">${summaryInline(m[2], ctx, line)}</span>`
        : `<span class="fold-q">${summaryInline(title, ctx, line)}</span>`;
      return `<details class="fold"><summary>${sum}</summary><div class="fold-body">${inner()}</div></details>`;
    }
    case 'math': case 'lean': case 'paper': case 'not-proved': {
      const sys = name === 'not-proved' && kv.scope === 'system';
      if (name === 'not-proved' && kv.scope && kv.scope !== 'system') err(':::not-proved takes only scope=system', line);
      const k = CALLOUT[sys ? 'not-proved-system' : name];
      if ((name === 'math' || name === 'lean') && !kv.src) err(`:::${name} needs src=<path${name === 'math' ? ' or URL' : ''}>`, line);
      if (name === 'lean' && kv.src && /^https?:/.test(kv.src)) err(':::lean src= must be a committed demo in the repository', line);
      return `<aside class="${k.cls}"><p class="callout-h"><span class="g" aria-hidden="true">${k.glyph}</span>${k.label}</p>` +
        `${inner()}${renderSource(kv.src, ctx, line)}</aside>`;
    }
    case 'misconception': {
      const id = pos[0];
      if (!id || !/^M\d+$/.test(id)) { err(':::misconception needs an M-ID (M<n>)', line); return ''; }
      if (!kv.src) err(':::misconception needs src=<path>', line);
      const m = ctx.misconception ? ctx.misconception(id, o) : null;
      if (!m) err(`unknown misconception ${id} (site/misconceptions/${id}.json)`, line);
      // data-misc lets the page hold the callout back until a commit that tests it is answered (§4.9).
      return `<aside class="callout misc" id="misc-${escapeHtml(id.toLowerCase())}" data-misc="${escapeHtml(id)}"><p class="callout-h"><span class="g" aria-hidden="true">✗</span>Misconception <span class="lid">${escapeHtml(id)}</span></p>` +
        (m ? `<p class="misc-belief"><span class="lbl">The belief</span> ${renderInline(m.belief, ctx, line)}</p><p class="misc-truth"><span class="lbl">What Lean does</span> ${renderInline(m.truth, ctx, line)}</p>` : '') +
        `${inner()}${renderSource(kv.src, ctx, line)}</aside>`;
    }
    case 'read-the-error': {
      if (!pos[0]) { err(':::read-the-error needs an output key (generated/out/<key>.txt)', line); return ''; }
      if (!ctx.readError) { err('generated output is not available here', line); return ''; }
      return ctx.readError(pos[0], inner(), o) || '';
    }
    case 'built-but': {
      if (!ctx.builtBut) { err(':::built-but is not available here', line); return ''; }
      if (!kv.prompt) err(':::built-but needs prompt="…" (the question the learner answers before the explanation opens)', line);
      return ctx.builtBut(pos[0] || null, kv.prompt || '', inner(), o) || '';
    }
    case 'familiar': {
      const lens = pos[0];
      if (!LENS_LABEL[lens]) err(':::familiar takes code or math', line);
      return `<div class="familiar" data-lens="${escapeHtml(lens || '')}"><p class="fam-k"><span class="lbl">${escapeHtml(LENS_LABEL[lens] || 'Familiar')}</span></p>${inner()}</div>`;
    }
    case 'from-code': case 'from-math': case 'deeper': case 'preview': {
      const k = PERSONA[name];
      const title = (argStr || '').trim();
      return `<details class="fold side ${name}"${k.lens ? ` data-lens="${k.lens}"` : ''}><summary><span class="fold-k">${k.k}</span>` +
        `${title ? `<span class="fold-q">${summaryInline(title, ctx, line)}</span>` : ''}</summary><div class="fold-body">${inner()}</div></details>`;
    }
    case 'two-handed': {
      const lens = pos[0];
      if (lens !== 'code' && lens !== 'math') err(':::two-handed takes code or math, then name="…"', line);
      if (!kv.name) err(':::two-handed needs name="…" (prose refers to the example by this name, never by position)', line);
      return `<section class="hand" data-lens="${escapeHtml(lens || '')}"><p class="hand-k"><span class="lbl">${lens === 'math' ? 'Math example' : 'Code example'}</span> <span class="hand-n">${renderInline(kv.name || '', ctx, line)}</span></p>${inner()}</section>`;
    }
    case 'lab': {
      if (!ctx.lab) { err('labs are not available here', line); return ''; }
      return ctx.lab(pos[0], kv, line, inner()) || '';
    }
    case 'state': {
      const m = /^(.+)@([A-Za-z][\w-]*)$/.exec(pos[0] || '');
      if (!m) { err(':::state needs <key>@<anchor>', line); return ''; }
      const which = pos[1] || 'after';
      if (!['before', 'after', 'both'].includes(which)) err(`:::state takes before, after or both (got "${which}")`, line);
      if (!ctx.state) { err('proof states are not available here', line); return ''; }
      return ctx.state(m[1], m[2], which, { ...o, labels: kv.labels }) || '';
    }
    case 'steps': case 'tree': {
      if (!pos[0]) { err(`:::${name} needs a states key`, line); return ''; }
      if (!ctx[name]) { err('proof states are not available here', line); return ''; }
      const intro = bodyLines.some((l) => l.trim()) ? inner() : '';
      return intro + (ctx[name](pos[0], { ...o, kv }) || '');
    }
    case 'figure': {
      if (!pos[0] || !/^I\d+b?$/.test(pos[0])) { err(':::figure needs a figure ID (I<n>, or I<n>b for a variant)', line); return ''; }
      if (!ctx.figure) { err('figures are not available here', line); return ''; }
      return ctx.figure(pos[0], kv, o) || '';
    }
    case 'exercises':
      if (!ctx.exercises) { err('exercise cards are not available here', line); return ''; }
      return ctx.exercises(line) || '';
    case 'instances': {
      // :::instances <key>[#n]: the instance-search tree of the n-th pinned synthInstance trace in chapters/<key>.lean.
      if (!pos[0]) { err(':::instances needs a demo key, optionally #n for its n-th pinned trace', line); return ''; }
      if (!ctx.instances) { err('instance-search trees are not available here', line); return ''; }
      return ctx.instances(pos[0], kv, o) || '';
    }
    case 'deps': {
      // :::deps <key> [stage=N]: one stage of generated/deps/<key>.json (Blueprint Viewer data), default the last.
      if (!pos[0]) { err(':::deps needs a blueprint key (generated/deps/<key>.json)', line); return ''; }
      if (!ctx.deps) { err('blueprint data is not available here', line); return ''; }
      return ctx.deps(pos[0], { ...o, kv }) || '';
    }
    case 'workbench':
      // The editor workbench card, from one source (site/pages/workbench.md) shared with the reference page.
      if (!ctx.workbench) { err('the workbench card is not available here', line); return ''; }
      return ctx.workbench(line) || '';
    case 'expected': {
      if (!pos[0]) { err(':::expected needs an output key', line); return ''; }
      if (!ctx.output) { err('generated output is not available here', line); return ''; }
      return ctx.output(pos[0], { line, expected: true }) || '';
    }
    default:
      err(RETIRED[name] ? `:::${name} is retired; use :::${RETIRED[name]}` : `unknown directive :::${name}`, line);
      return '';
  }
}

/* ------------------------------------------------------------------ */
/* Blocks                                                              */
/* ------------------------------------------------------------------ */

const RX = {
  fence: /^(`{3,}|~{3,})\s*([^\s`]*)\s*(.*)$/,
  dirOpen: /^:::([a-z][a-z-]*)(?:\s+(.*))?$/,
  dirClose: /^:::\s*$/,
  heading: /^(#{1,6})\s+(.*?)\s*#*\s*$/,
  blockSub: /^\{\{\s*(output|steps|live)\s+(\S+(?:\s+lean)?)\s*\}\}$/,
  bullet: /^([-*])\s+(.*)$/,
  ordered: /^(\d{1,3})[.)]\s+(.*)$/,
  nested: /^\s{2,}([-*]|\d+[.)])\s+/,
  quote: /^>\s?(.*)$/,
  tableSep: /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/,
  comment: /^<!--/,
  hr: /^(\*\s*){3,}$|^(-\s*){3,}$|^(_\s*){3,}$/,
};

/** The one exception to "directives never nest": a body-less :::figure in a :::deeper or :::preview fold (open-02-05 §2). */
const nestable = (outer, inner) => (inner === 'figure' || inner === 'instances') && (outer === 'deeper' || outer === 'preview');

function isBlockStart(line) {
  return RX.fence.test(line) || RX.dirOpen.test(line) || RX.dirClose.test(line) || RX.heading.test(line) ||
    RX.bullet.test(line) || RX.ordered.test(line) || RX.quote.test(line) || RX.comment.test(line) || RX.blockSub.test(line);
}

function splitRow(row) {
  let r = row.trim();
  if (r.startsWith('|')) r = r.slice(1);
  if (r.endsWith('|') && !r.endsWith('\\|')) r = r.slice(0, -1);
  const cells = [];
  let cur = '', code = false;
  for (let k = 0; k < r.length; k++) {
    const ch = r[k];
    if (ch === '`') code = !code;
    if (ch === '\\' && r[k + 1] === '|') { cur += '|'; k++; continue; }
    if (ch === '|' && !code) { cells.push(cur.trim()); cur = ''; continue; }
    cur += ch;
  }
  cells.push(cur.trim());
  return cells;
}

function renderBlocks(lines, ctx) {
  const err = ctx.error || NOOP;
  const line0 = ctx.line0 || 1;
  const col = ctx.collect;
  let out = '';
  let i = 0;
  let lastHand = null;
  const L = (k) => line0 + k;
  while (i < lines.length) {
    const line = lines[i];
    if (!line.trim()) { i++; continue; }

    // HTML comments: SPDX and lint-allow markers only.
    if (RX.comment.test(line)) {
      let j = i, text = line;
      while (!text.includes('-->') && j + 1 < lines.length) text += '\n' + lines[++j];
      const body = text.replace(/^<!--/, '').replace(/-->[\s\S]*$/, '').trim();
      if (/^lint-allow:/.test(body)) { if (col) (col.allows ||= []).push({ line: L(i), text: body }); }
      else if (!/^SPDX-License-Identifier:/.test(body) && !/^\/?taxonomy\b/.test(body)) err('HTML comments other than SPDX, lint-allow and taxonomy markers are not allowed', L(i));
      i = j + 1;
      continue;
    }

    // Fenced code and data blocks
    let m = RX.fence.exec(line);
    if (m) {
      const fence = m[1];
      const lang = m[2] || '';
      const info = parseArgs(m[3]);
      const start = i;
      const body = [];
      i++;
      const closeRx = new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`);
      while (i < lines.length && !closeRx.test(lines[i])) body.push(lines[i++]);
      if (i >= lines.length) err('code fence is not closed', L(start));
      i++;
      const code = body.join('\n');
      if (lang === 'commit') {
        const c = parseCommit(substituteData(code, ctx, L(start)), L(start) + 1, err);
        c.rawAnswer = (/^answer:\s*(.*)$/m.exec(code) || [])[1] || null;
        if (col) (col.commits ||= []).push(c);
        out += renderCommit(c, ctx);
      } else if (lang === 'card') {
        const c = parseCard(code, L(start) + 1, err);
        if (col) (col.cards ||= []).push(c);
      } else {
        if (col) (col.fences ||= []).push({ lang, src: info.kv.src || null, code, line: L(start), dir: ctx.inDirective || null });
        if (lang && !FENCES.includes(lang)) err(`code fence language "${lang}" is not one of ${FENCES.join(', ')}, commit, card`, L(start));
        if (!lang) err(`code fence needs a language (${FENCES.join(', ')})`, L(start));
        const isLean = lang === 'lean';
        // lines=A-B with no body: an excerpt of the src file, read by the build, so it stays verbatim
        // (open-30-requests §16.2: a shorter part of a long pinned trace).
        let src0 = code;
        if (isLean && info.kv.lines !== undefined) {
          const lm = /^(\d+)-(\d+)$/.exec(info.kv.lines);
          if (!info.kv.src) err('lines= needs src=<path>', L(start));
          else if (code.trim()) err('a lean fence with lines= takes its text from src=; leave its body empty', L(start));
          else if (!lm || Number(lm[1]) < 1 || Number(lm[2]) < Number(lm[1])) err(`lines=${info.kv.lines}: write lines=<first>-<last>`, L(start));
          else if (!ctx.excerpt) err('excerpts are not available here', L(start));
          else src0 = ctx.excerpt(info.kv.src, Number(lm[1]), Number(lm[2]), L(start)) ?? '';
        }
        // Lean: course labels (-- @at s1 -- @safe) become SAFE/CHOICE badges and never reach the copy text.
        const hl = isLean ? highlightLabelled(src0) : null;
        const text = isLean ? hl.text : lang === 'toml' ? code : substituteData(code, ctx, L(start));
        // Emoji in Lean's pinned output show as words; the copy text keeps them (open-30-requests §16.2).
        const html = emojiWords(isLean ? hl.html : escapeHtml(text));
        const label = { lean: 'Lean', toml: 'toml', sh: 'shell', text: 'text' }[lang] || lang;
        const src = info.kv.src ? `<span class="code-src">${escapeHtml(info.kv.src)}</span>` : '';
        // the page shows Lean's trace marks as [ok], [failed], [error]; the copy keeps Lean's bytes, and says so (open-43-site-glyphs)
        const emoNote = hasEmoji(text) ? '<span class="code-note muted small">the copy keeps Lean’s marks, which show here as [ok], [failed] and [error]</span>' : '';
        out += `<div class="code" data-lang="${escapeHtml(lang)}"><div class="codebar"><span class="code-lang">${label}</span>${src}${emoNote}` +
          `<button type="button" class="copy" hidden>Copy</button></div>` +
          `<pre tabindex="0" data-src="${escapeHtml(text)}"><code>${html}</code></pre></div>`;
      }
      continue;
    }

    // Directives
    m = RX.dirOpen.exec(line);
    if (m) {
      const name = m[1];
      if (ctx.inDirective && !nestable(ctx.inDirective, name)) err(`directives never nest (:::${name} inside :::${ctx.inDirective})`, L(i));
      if (SELF_CLOSING.has(name)) { out += renderDirective(name, m[2], [], L(i), ctx); i++; continue; }
      const start = i;
      const body = [];
      i++;
      let fenced = null;
      while (i < lines.length) {
        const f = RX.fence.exec(lines[i]);
        if (f && !fenced) fenced = f[1]; else if (fenced && lines[i].startsWith(fenced)) fenced = null;
        if (!fenced && RX.dirClose.test(lines[i])) break;
        if (!fenced && RX.dirOpen.test(lines[i]) && !nestable(name, RX.dirOpen.exec(lines[i])[1])) err(`directives never nest (:::${RX.dirOpen.exec(lines[i])[1]} inside :::${name})`, L(i));
        body.push(lines[i++]);
      }
      if (i >= lines.length) err(`:::${name} is not closed with :::`, L(start));
      i++;
      const html = renderDirective(name, m[2], body, L(start), ctx);
      // Two adjacent :::two-handed blocks form one pair; the lens switch reorders the pair (§2.7).
      if (name === 'two-handed' && lastHand && lastHand.end === out.length) {
        if (lastHand.paired) out = out.slice(0, -'</div>'.length) + html + '</div>';
        else out = out.slice(0, lastHand.start) + `<div class="pair">${out.slice(lastHand.start)}${html}</div>`;
        lastHand = { start: lastHand.start, end: out.length, paired: true, lenses: [...lastHand.lenses, m[2]?.trim().split(/\s+/)[0]], line: lastHand.line };
        if (col) col.pairs[col.pairs.length - 1] = { line: lastHand.line, lenses: lastHand.lenses };
      } else {
        const startAt = out.length;
        out += html;
        lastHand = name === 'two-handed' ? { start: startAt, end: out.length, paired: false, lenses: [m[2]?.trim().split(/\s+/)[0]], line: L(start) } : null;
        if (lastHand && col) (col.pairs ||= []).push({ line: L(start), lenses: lastHand.lenses });
      }
      continue;
    }
    if (RX.dirClose.test(line)) { err('stray ::: with no open directive', L(i)); i++; continue; }

    // Headings
    m = RX.heading.exec(line);
    if (m) {
      const level = m[1].length;
      if (level < 2 || level > 4) err(`only ## to #### headings are allowed (found ${'#'.repeat(level)})`, L(i));
      const lv = Math.min(4, Math.max(2, level));
      const id = slugify(stripInline(m[2]));
      out += `<h${lv} id="${escapeHtml((ctx.idPrefix || '') + id)}">${renderInline(m[2], ctx, L(i))}</h${lv}>`;
      i++;
      continue;
    }

    // Block substitutions
    m = RX.blockSub.exec(line.trim());
    if (m) { out += substitute(`${m[1]} ${m[2]}`, ctx, L(i), true); i++; continue; }

    if (RX.hr.test(line.trim())) {
      // Repository documents (checkpoint and capstone task files, read first in a terminal) may use
      // rules and nested lists, which lessons may not (ctx.doc).
      if (ctx.doc) out += '<hr>'; else err('horizontal rules are not part of the markdown subset', L(i));
      i++;
      continue;
    }

    // Tables
    if (line.trim().startsWith('|') && i + 1 < lines.length && RX.tableSep.test(lines[i + 1].trim())) {
      const head = splitRow(line);
      const align = splitRow(lines[i + 1]).map((c) => (/^:-+:$/.test(c) ? 'c' : /-+:$/.test(c) ? 'r' : ''));
      const start = i;
      i += 2;
      const rows = [];
      while (i < lines.length && lines[i].trim().startsWith('|')) rows.push(splitRow(lines[i++]));
      // A cell that is only code (code spans, or one {{fact … eval}}, which is Lean's output) keeps
      // its code on one line; the table then scrolls in its box at phone width (open-02-site-tables).
      const evalOnly = /^\{\{\s*fact\s+\S+\s+eval\s*\}\}$/;
      const codeOnly = (c) => evalOnly.test(c.trim()) || /^(`[^`]+`\s*)+$/.test(c.trim());
      const cell = (tag, c, k) => {
        const cls = [align[k] ? `a${align[k]}` : '', codeOnly(c) ? 'cc' : ''].filter(Boolean).join(' ');
        const html = renderInline(c, ctx, L(start));
        return `<${tag}${cls ? ` class="${cls}"` : ''}>${evalOnly.test(c.trim()) ? `<code>${html}</code>` : html}</${tag}>`;
      };
      // The wrapper scrolls at phone width, so keyboards must reach it: focusable, a region named by
      // the first header (Phase 5, axe scrollable-region-focusable). An empty header cell is a <td>
      // (axe empty-table-header).
      const name = head.map((c) => stripInline(c).replace(/\{\{[^}]*\}\}/g, '').trim()).find(Boolean);
      out += `<div class="table-wrap" tabindex="0" role="region" aria-label="${escapeHtml(name ? `Table: ${name}` : 'Table')}"><table><thead><tr>${head.map((c, k) => cell(c.trim() ? 'th' : 'td', c, k)).join('')}</tr></thead><tbody>` +
        rows.map((r) => `<tr>${r.map((c, k) => cell('td', c, k)).join('')}</tr>`).join('') + `</tbody></table></div>`;
      continue;
    }

    // Blockquotes
    if (RX.quote.test(line)) {
      const start = i;
      const body = [];
      while (i < lines.length && RX.quote.test(lines[i])) body.push(RX.quote.exec(lines[i++])[1]);
      out += `<blockquote>${renderBlocks(body, { ...ctx, line0: L(start) })}</blockquote>`;
      continue;
    }

    // Lists (one level deep)
    const bm = RX.bullet.exec(line), om = RX.ordered.exec(line);
    if (bm || om) {
      const ordered = !!om;
      const rx = ordered ? RX.ordered : RX.bullet;
      const items = [];
      const startNum = ordered ? Number(om[1]) : 1;
      const start = i;
      while (i < lines.length) {
        const l = lines[i];
        const im = rx.exec(l);
        if (im && !(ctx.doc && /^\s{2,}/.test(l))) { items.push({ text: im[2], line: L(i), sub: [] }); i++; continue; }
        if (!l.trim()) {
          // A blank line continues the list only if another item follows.
          if (i + 1 < lines.length && rx.test(lines[i + 1])) { i++; continue; }
          break;
        }
        if (RX.nested.test(l)) {
          if (ctx.doc && items.length) { items[items.length - 1].sub.push({ text: l.trim().replace(/^([-*]|\d+[.)])\s+/, ''), line: L(i) }); i++; continue; }
          err('lists may be only one level deep', L(i)); i++; continue;
        }
        if (ctx.doc && /^\s+\S/.test(l) && items.length && items[items.length - 1].sub.length) { const sub = items[items.length - 1].sub; sub[sub.length - 1].text += ' ' + l.trim(); i++; continue; }
        // An indented table under an item ends the list; the table renders after it.
        if (/^\s+\|/.test(l) && i + 1 < lines.length && RX.tableSep.test(lines[i + 1].trim())) break;
        if (/^\s+\S/.test(l) && items.length) { items[items.length - 1].text += ' ' + l.trim(); i++; continue; }
        if (isBlockStart(l)) break;
        if (items.length) { items[items.length - 1].text += ' ' + l.trim(); i++; continue; }
        break;
      }
      const tag = ordered ? 'ol' : 'ul';
      const st = ordered && startNum !== 1 ? ` start="${startNum}"` : '';
      out += `<${tag}${st}>` + items.map((it) => `<li>${renderInline(it.text, ctx, it.line)}${it.sub && it.sub.length ? `<ul>${it.sub.map((x) => `<li>${renderInline(x.text, ctx, x.line)}</li>`).join('')}</ul>` : ''}</li>`).join('') + `</${tag}>`;
      void start;
      continue;
    }

    // Paragraph
    const start = i;
    const para = [];
    while (i < lines.length && lines[i].trim() && !(para.length && isBlockStart(lines[i])) &&
      !(lines[i].trim().startsWith('|') && i + 1 < lines.length && RX.tableSep.test(lines[i + 1].trim()))) {
      para.push(lines[i].trim());
      i++;
    }
    out += `<p>${renderInline(para.join(' '), ctx, L(start))}</p>`;
  }
  return out;
}

/** Render markdown (subset + directives + data blocks + substitutions) to HTML. */
export function render(md, ctx = {}) {
  const lines = String(md).replace(/\r\n?/g, '\n').split('\n');
  return renderBlocks(lines, { ...ctx, line0: ctx.line0 || 1 });
}

/* ------------------------------------------------------------------ */
/* Lessons                                                             */
/* ------------------------------------------------------------------ */

export const BEATS = ['RECALL', 'COMMIT', 'LAB', 'REASON', 'IN YOUR EDITOR', 'PRACTICE', 'EXPLAIN IT', 'YOUR THEOREM', 'CARDS'];
export const FENCES = ['lean', 'text', 'sh', 'toml'];

/** Split a lesson body on its "## BEAT" headings. Fenced code is respected. */
export function splitBeats(body, line0 = 1) {
  const lines = String(body).replace(/\r\n?/g, '\n').split('\n');
  const beats = [];
  let pre = { name: null, line: line0, lines: [] };
  let cur = pre;
  let fence = null;
  lines.forEach((l, k) => {
    const f = /^(`{3,}|~{3,})/.exec(l);
    if (f && !fence) fence = f[1]; else if (fence && l.startsWith(fence) && !l.slice(fence.length).trim()) fence = null;
    const m = !fence && /^##\s+(.+?)\s*$/.exec(l);
    if (m) { cur = { name: m[1], line: line0 + k, lines: [] }; beats.push(cur); return; }
    cur.lines.push(l);
  });
  return { pre: { ...pre, text: pre.lines.join('\n') }, beats: beats.map((b) => ({ name: b.name, line: b.line, text: b.lines.join('\n') })) };
}
