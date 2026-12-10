// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lints run by site/build.mjs (ported from the TLA+ course). Errors fail the build; warnings print.
//   - front matter (lessons, chapter READMEs, exercise READMEs) against chapter.json   §7.3, §9.4
//   - lesson anatomy, commit/card blocks, directives, lean fragments, figures          §3.1, §3.2, §3.6
//   - prose: banned words §2.8, overclaims §12.7, hand-typed numbers, goals, errors    §9.7
//   - built HTML/JS: CSP compliance, asset paths, links                               §10.8
//   - byte budgets, token contrast, accent hue distance (with the waiver list)       §10.7, §10.8

import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, relative } from 'node:path';
import { gzipSync } from 'node:zlib';
import { BEATS, BANDS, stripInline } from './md.mjs';

export class Report {
  constructor() { this.errors = []; this.warnings = []; }
  error(file, line, msg) { this.errors.push({ file, line, msg }); }
  warn(file, line, msg) { this.warnings.push({ file, line, msg }); }
  print(log = console.log) {
    const f = (x) => `${x.file}${x.line ? `:${x.line}` : ''}  ${x.msg}`;
    for (const w of this.warnings) log(`warning  ${f(w)}`);
    for (const e of this.errors) log(`error    ${f(e)}`);
  }
}

/* ------------------------------------------------------------------ */
/* Front matter                                                        */
/* ------------------------------------------------------------------ */

// 1 = required, 0 = optional (§7.3).
const LESSON_KEYS = {
  id: 1, title: 1, minutes: 1, track: 1, branch: 1, lane: 1, for_paths: 0, experimental: 0, explain: 1, introduces: 1,
  constructs: 1, requires: 1, lens: 1, lab: 1, lab_model: 0, figures: 1, recall: 1, skills: 1, milestone: 1,
};
// `part` is required only of a chapter whose chapter.json has one (spine parts); a branch or Mastery
// chapter may leave it out or write `part: ""` (DECISIONS/open-36-requests §1).
const CHAPTER_KEYS = { chapter: 1, title: 1, part: 0, branch: 1, package: 1, skills: 1, gate: 1 };
const EXERCISE_KEYS = { id: 1, tier: 1, minutes: 1, lesson: 1 };
export const TIERS = ['warm-up', 'core', 'stretch', 'review', 'mixed', 'read-state', 'gate', 'twin', 'ai', 'statement'];
const list = (x) => (Array.isArray(x) ? x.map(String) : []);
const sameList = (a, b) => a.length === b.length && a.every((x, k) => x === b[k]);

function keysCheck(data, spec, file, report) {
  for (const k of Object.keys(data)) if (!(k in spec)) report.error(file, 1, `unknown front-matter key "${k}"`);
  for (const [k, req] of Object.entries(spec)) if (req && !(k in data)) report.error(file, 1, `missing front-matter key "${k}"`);
}

/** Figure IDs: I<n>, or I<n>b for a variant of a registered figure (as scripts/ci/split-check.mjs accepts). */
export const FIGURE_ID = /^I\d+b?$/;

/** A library constant (Or.inl, Nat.dvd_add) is listed in `constructs` but does not count toward the six (§3.7). */
export const isLibraryConstant = (c) => /^[A-Z][\w'!?]*(\.[\w'!?]+)+$/.test(String(c));

/**
 * Does a `constructs` item count toward the cap of six (§3.7 rule 1)? The construct registry
 * decides through its `counts` field (`Nat`, `true`, `\and` and `f(x, y)` do not count); an item
 * the registry does not list yet counts unless it is a dotted library constant.
 * `counts` maps a registry name to true when any entry of that name counts.
 */
export function constructCounts(item, counts) {
  const k = String(item);
  if (counts && counts.has(k)) return counts.get(k);
  return !isLibraryConstant(k);
}

/** "missing …; not in the schedule …; same items, another order" for two lists that differ. */
export function listDifference(have, want) {
  const missing = want.filter((x) => !have.includes(x));
  const extra = have.filter((x) => !want.includes(x));
  const dup = have.filter((x, k) => have.indexOf(x) !== k);
  const parts = [];
  if (missing.length) parts.push(`missing ${missing.map((x) => `"${x}"`).join(', ')}`);
  if (extra.length) parts.push(`not in the schedule ${extra.map((x) => `"${x}"`).join(', ')}`);
  if (dup.length) parts.push(`repeated ${dup.map((x) => `"${x}"`).join(', ')}`);
  if (!parts.length) parts.push('the same items in another order');
  return parts.join('; ');
}

/**
 * @param fm     parsed front matter
 * @param entry  the lesson's row in chapter.json (the schedule data), or null
 * @param opts   { counts: Map(name -> bool) from the construct registry,
 *                 replaced: [the chapter.json rows of the lessons a fast-lane lesson replaces] }
 */
export function lintLessonFrontMatter(fm, file, expectId, cfg, entry, report, opts = {}) {
  keysCheck(fm, LESSON_KEYS, file, report);
  if (fm.id !== expectId) report.error(file, 1, `id "${fm.id}" does not match the file path (expected ${expectId})`);
  if (!Number.isInteger(fm.minutes) || fm.minutes < 1 || fm.minutes > 45) report.error(file, 1, 'minutes must be an integer from 1 to 45 (core minutes, §3.1)');
  if (!['essentials', 'core', 'mastery'].includes(fm.track)) report.error(file, 1, 'track must be essentials, core or mastery');
  if (!['spine', 'software', 'math', 'mastery'].includes(fm.branch)) report.error(file, 1, 'branch must be spine, software, math or mastery');
  if (!['none', 'math-fast', 'first-time', 'bridge'].includes(fm.lane)) report.error(file, 1, 'lane must be none, math-fast, first-time or bridge');
  if (!['proof', 'program'].includes(fm.explain)) report.error(file, 1, 'explain must be proof or program (§3.1)');
  if (!['both', 'software', 'math'].includes(fm.lens)) report.error(file, 1, 'lens must be both, software or math');
  if ('experimental' in fm && !['true', 'false'].includes(String(fm.experimental))) report.error(file, 1, 'experimental must be true or false');
  if (String(fm.experimental) === 'true' && fm.track !== 'mastery') report.error(file, 1, 'experimental lessons are track: mastery (§4.2)');
  for (const k of ['introduces', 'constructs', 'requires', 'figures', 'recall', 'skills']) if (k in fm && !Array.isArray(fm[k])) report.error(file, 1, `${k} must be a list`);
  if (list(fm.introduces).length > 4) report.error(file, 1, `at most four new tactics per lesson (introduces has ${list(fm.introduces).length}, §3.7)`);
  const counted = [...new Set(list(fm.constructs).filter((c) => constructCounts(c, opts.counts)))];
  if (fm.lane === 'math-fast') {
    // §3.7 rule 1 (DECISIONS/0006 #3): a fast-lane lesson is exempt from the six, but may list only
    // items that the lessons it replaces introduce.
    const pool = new Set((opts.replaced || []).flatMap((r) => list(r.constructs)));
    const extra = list(fm.constructs).filter((c) => !pool.has(c));
    if (extra.length) report.error(file, 1, `a fast-lane lesson may list only constructs the lessons it replaces introduce (${(opts.replaced || []).map((r) => r.id).join(', ') || 'none found'}); not among them: ${extra.join(', ')} (§3.7)`);
  } else if (counted.length > 6) report.error(file, 1, `at most six new constructs per lesson, aside from items the construct registry does not count (found ${counted.length}: ${counted.join(', ')}; §3.7)`);
  const labs = cfg.labs.map((l) => l.id);
  if (fm.lab !== 'none' && !labs.includes(fm.lab)) report.error(file, 1, `unknown lab "${fm.lab}"`);
  if (fm.lab && fm.lab !== 'none' && !fm.lab_model) report.error(file, 1, 'lab_model is required when lab is not none');
  if (!list(fm.skills).length) report.error(file, 1, 'skills must be a non-empty list');
  // A recall item is a card id, or per-lane substitutes joined by | (02-01-a|02-00-b).
  for (const r of list(fm.recall)) if (!r.split('|').every((x) => /^\d\d-\d\d-[a-z]$/.test(x))) report.error(file, 1, `recall id "${r}" is not a card id (NN-LL-x), or card ids joined by | for per-lane substitutes`);
  for (const r of list(fm.requires)) if (!/^\d\d-\d\d$/.test(r)) report.error(file, 1, `requires entry "${r}" is not a lesson ID`);
  for (const f of list(fm.figures)) if (!FIGURE_ID.test(f)) report.error(file, 1, `figures entry "${f}" is not a figure ID (I<n>, or I<n>b for a variant)`);
  if (!Number.isInteger(fm.milestone) || fm.milestone < 0 || fm.milestone > 8) report.error(file, 1, 'milestone must be 0, or 1 to 8 on a milestone lesson');
  // The schedule data is the source; front matter must agree with it (§9.4).
  if (!entry) { report.error(file, 1, `${expectId} is not in this chapter's chapter.json`); return; }
  const chk = (k, a, b) => { if (a !== b) report.error(file, 1, `${k} "${a}" differs from chapter.json ("${b}")`); };
  chk('title', String(fm.title), String(entry.title));
  chk('track', String(fm.track), String(entry.track));
  chk('branch', String(fm.branch), String(entry.branch));
  chk('lane', String(fm.lane), String(entry.lane ?? 'none'));
  if (Number(fm.milestone) !== Number(entry.milestone ?? 0)) report.error(file, 1, `milestone ${fm.milestone} differs from chapter.json (${entry.milestone ?? 0})`);
  for (const k of ['introduces', 'constructs']) {
    if (!sameList(list(fm[k]), list(entry[k]))) report.error(file, 1, `${k} differs from the schedule in chapter.json: ${listDifference(list(fm[k]), list(entry[k]))} (front matter [${list(fm[k]).join(', ')}]; §4.3)`);
  }
  const want = list((entry.figures || []).map((f) => f.id)).sort();
  if (!sameList(list(fm.figures).sort(), want)) report.warn(file, 1, `figures [${list(fm.figures).join(', ')}] differ from the register placements in chapter.json [${want.join(', ')}] (§4.10)`);
}

export function lintChapterFrontMatter(fm, file, chapter, report) {
  keysCheck(fm, CHAPTER_KEYS, file, report);
  if (String(fm.chapter).padStart(2, '0') !== chapter.chapter) report.error(file, 1, `chapter ${fm.chapter} does not match the folder ${chapter.slug}`);
  if (fm.title !== chapter.title) report.error(file, 1, `title "${fm.title}" differs from chapter.json "${chapter.title}"`);
  const noPart = (x) => x === undefined || x === null || x === '';
  if (!noPart(chapter.part) && !('part' in fm)) report.error(file, 1, 'missing front-matter key "part"');
  else if (!(noPart(fm.part) && noPart(chapter.part)) && fm.part !== chapter.part) report.error(file, 1, `part ${fm.part} differs from chapter.json part ${chapter.part}`);
  if (fm.package !== chapter.package) report.error(file, 1, `package ${fm.package} differs from chapter.json package ${chapter.package}`);
  if (!['true', 'false'].includes(String(fm.gate))) report.error(file, 1, 'gate must be true or false');
  else if (String(fm.gate) !== String(!!chapter.gate)) report.error(file, 1, `gate ${fm.gate} differs from chapter.json (${!!chapter.gate})`);
}

export function lintExerciseFrontMatter(fm, file, expectId, report) {
  keysCheck(fm, EXERCISE_KEYS, file, report);
  if (fm.id !== expectId) report.error(file, 1, `id "${fm.id}" does not match the folder (expected ${expectId})`);
  if (!TIERS.includes(fm.tier)) report.error(file, 1, `unknown tier "${fm.tier}"`);
  if (!Number.isInteger(fm.minutes) || fm.minutes < 1) report.error(file, 1, 'minutes must be a positive integer');
  if (!/^\d\d-\d\d$/.test(String(fm.lesson))) report.error(file, 1, 'lesson must be a lesson ID (NN-LL)');
}

/* ------------------------------------------------------------------ */
/* Prose                                                               */
/* ------------------------------------------------------------------ */

/**
 * Extract prose from markdown source for the prose lints. Returns blocks of
 * { line, text } with code, data blocks, {{…}}, comments and URLs removed, plus
 * the lint-allow markers found.
 */
const FOLDS = ['fold', 'from-code', 'from-math', 'deeper', 'preview'];

export function extractProse(src, line0 = 1) {
  const lines = String(src).replace(/\r\n?/g, '\n').split('\n');
  const blocks = [];
  const allows = [];
  let cur = null;
  let fence = null;
  let inComment = false;
  let inFold = false;
  const flush = () => { if (cur) blocks.push(cur); cur = null; };
  lines.forEach((raw, k) => {
    const line = line0 + k;
    if (fence) { if (new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`).test(raw)) fence = null; return; }
    const f = /^(`{3,}|~{3,})/.exec(raw);
    if (f) { flush(); fence = f[1]; return; }
    let text = raw;
    if (inComment) { if (text.includes('-->')) { inComment = false; text = text.slice(text.indexOf('-->') + 3); } else return; }
    text = text.replace(/<!--([\s\S]*?)-->/g, (all, body) => { if (/^\s*lint-allow:/.test(body)) allows.push({ line, text: body.trim() }); return ' '; });
    if (text.includes('<!--')) { const b = text.slice(text.indexOf('<!--') + 4); if (/^\s*lint-allow:/.test(b)) allows.push({ line, text: b.trim() }); text = text.slice(0, text.indexOf('<!--')); inComment = true; }
    if (inFold && /^:::\s*$/.test(text)) { flush(); inFold = false; return; }
    const d = /^:::([a-z-]+)\s*(.*)$/.exec(text);
    if (d && inFold && (d[1] === 'figure' || d[1] === 'instances')) {
      // A figure inside a fold stays off the core clock with the fold (open-02-05 §2).
      for (const attr of ['caption', 'misread']) {
        const cap = new RegExp(`${attr}="([^"]*)"`).exec(d[2]);
        if (cap) blocks.push({ line, text: cap[1], kind: 'fold' });
      }
      return;
    }
    if (d) {
      flush();
      // Folds are off the core clock (§3.2): their bodies are prose (and linted), but kind "fold".
      inFold = FOLDS.includes(d[1]);
      if (FOLDS.includes(d[1]) && d[2]) blocks.push({ line, text: d[2], kind: 'fold' });
      for (const attr of ['caption', 'misread', 'prompt', 'name']) {
        const cap = new RegExp(`${attr}="([^"]*)"`).exec(d[2]);
        if (cap) blocks.push({ line, text: cap[1], kind: attr });
      }
      return;
    }
    if (!text.trim()) { flush(); return; }
    text = text.replace(/`+[^`]*`+/g, ' ').replace(/\{\{[^}]*\}\}/g, ' ').replace(/\]\([^)]*\)/g, '] ').replace(/https?:\/\/\S+/g, ' ');
    if (!cur) cur = inFold ? { line, text: '', kind: 'fold' } : { line, text: '' };
    cur.text += (cur.text ? '\n' : '') + text;
  });
  flush();
  return { blocks, allows };
}

function allowFor(allows, kind, line, report, file) {
  // A marker covers its own line and the paragraph that follows it (up to 8 lines).
  return allows.some((a) => {
    const m = /^lint-allow:\s*([a-z-]+)\s*(.*)$/.exec(a.text);
    if (!m) return false;
    if (!/reason=\S/.test(m[2])) { report.error(file, a.line, 'lint-allow markers need reason=…'); return false; }
    return m[1] === kind && line >= a.line && line <= a.line + 8;
  });
}

// §9.7: counts that are never hand-typed. "line" alone is a position, not a count.
const NUM_NEAR = /^(goals?|cases|errors?|warnings?|axioms?|lines|steps?|heartbeats?|theorems?|lemmas?|sorries)$/i;
const NEG = /\b(not|never|no|cannot|can't|doesn't|don't|isn't|won't|without|nothing|neither|nor)\b|n't\b/i;

const BANNED = [
  [/\b(simply|obviously|trivially|clearly|crazy)\b/gi, (m) => `banned word "${m}" (§2.8)`, 'banned'],
  [/\bof course\b/gi, () => 'banned phrase "of course" (§2.8)', 'banned'],
  [/\b(easy|easily)\b/gi, (m) => `"${m}" as a judgement is banned (§2.8); use lint-allow: banned if it is not one`, 'banned'],
  [/\bsanity[- ]checks?\b/gi, () => 'write "vacuity check" or "quick check", not "sanity check" (§2.8)', 'banned'],
  [/\b(slave|whitelist|blacklist)\b|\bmaster[\s/-]+slave\b/gi, (m) => `banned word "${m}" (§2.8; write allow-list or deny-list)`, 'banned'],
  [/\bas every (programmer|mathematician) knows\b|\bfor beginners\b|\badvanced readers may skip\b/gi, (m) => `banned phrase "${m}" (§2.8)`, 'banned'],
  [/\b(tamper-proof|unforgeable|bulletproof)\b/gi, (m) => `banned word "${m}" (§2.8, §8.6)`, 'banned'],
  [/\bjust\b(?!\s+(enough|as|now|before|after)\b)/gi, () => '"just" as a minimiser is banned (§2.8); use lint-allow: just if it is not one', 'just'],
];
const OVERCLAIM = /\b(provably correct|verified correct|fully verified|bug-free|guarantees?|guaranteed|AI[- ]proved|proved by AI|exactly[- ]once|the future of|is secure|are secure)\b/gi;

export function lintProse(file, src, line0, report, extra = []) {
  const { blocks, allows } = extractProse(src, line0);
  const allAllows = [...allows, ...extra];
  for (const b of blocks) {
    const lineAt = (idx) => b.line + (b.text.slice(0, idx).match(/\n/g) || []).length;
    const t = b.text;
    for (const [rx, msg, kind] of BANNED) {
      for (const m of t.matchAll(rx)) {
        const ln = lineAt(m.index);
        if (!allowFor(allAllows, kind, ln, report, file)) report.error(file, ln, msg(m[0]));
      }
    }
    for (const m of t.matchAll(OVERCLAIM)) {
      const ln = lineAt(m.index);
      const before = t.slice(Math.max(0, m.index - 60), m.index);
      const quoted = (before.split('"').length - 1) % 2 === 1 || /[“‘][^”’]*$/.test(before);
      const negated = NEG.test(before.split(/\s+/).slice(-5).join(' '));
      if (quoted || negated) continue;
      if (!allowFor(allAllows, 'claim', ln, report, file)) report.error(file, ln, `overclaim "${m[0]}" (§12.7); reword, or add lint-allow: claim with a reason recorded in AUDIT-LOG`);
    }
    // Hand-typed counts (§9.7), sentence by sentence.
    for (const sent of t.split(/(?<=[.!?])\s+/)) {
      const words = sent.split(/\s+/).filter(Boolean);
      const constants = new Set([...sent.matchAll(/\b[A-Za-z][A-Za-z0-9_]*\s*:?=\s*(\d+)/g)].map((x) => x[1]));
      words.forEach((w, k) => {
        if (!/\d/.test(w)) return;
        // A code span that starts with a letter is a name (`case1`, `h2`, `Nat.le_of_lt_succ`), never a count.
        if (/^[([]?`[A-Za-z_]/.test(w)) return;
        const bare = w.replace(/[^\w%.-]/g, '');
        if (/^\d\d-\d\d(-[\w-]+)?$/.test(bare) || /^(CP\d(-[SM])?|M\d+|D\d|I\d+b?|g\d+|s\d+)$/i.test(bare) || /^\d\d-(mx|gate|review|ai\d)/.test(bare)) return;
        if (/^(chapters?|lessons?|part|milestone|level|hint|line|Lean|CP|Mathlib)$/i.test((words[k - 1] || '').replace(/\W/g, ''))) return;
        const digits = bare.match(/\d+/g) || [];
        if (digits.every((d) => constants.has(d))) return;
        const near = words.slice(Math.max(0, k - 5), k + 6).some((x) => NUM_NEAR.test(x.replace(/[^\w]/g, '')));
        if (!near) return;
        const idx = t.indexOf(sent) + sent.indexOf(w);
        const ln = lineAt(Math.max(0, idx));
        if (!allowFor(allAllows, 'number', ln, report, file)) report.error(file, ln, `hand-typed number "${w}" near a count word (§9.7); use {{fact …}} or lint-allow: number`);
      });
    }
  }
  return blocks;
}

/**
 * Hand-typed Lean output (§3.2, §9.7): a `⊢` goal in a fence or in prose, a "depends on axioms:"
 * line, or a Lean message. Generated output reaches pages only through :::state, {{goals}},
 * {{steps}}, :::expected, :::read-the-error and labs.
 */
export function lintHandTyped(file, src, line0, report, extra = []) {
  const lines = String(src).replace(/\r\n?/g, '\n').split('\n');
  const { allows } = extractProse(src, line0);
  const allAllows = [...allows, ...extra];
  let fence = null;
  lines.forEach((raw, k) => {
    const line = line0 + k;
    const f = /^(`{3,}|~{3,})(\S*)/.exec(raw);
    if (f && !fence) { fence = { tick: f[1], lang: f[2] }; return; }
    if (fence && new RegExp(`^\\${fence.tick[0]}{${fence.tick.length},}\\s*$`).test(raw)) { fence = null; return; }
    if (fence && (fence.lang === 'commit' || fence.lang === 'card')) {
      if (/⊢\s*[^`\s]/.test(raw.replace(/`[^`]*`/g, (m) => (/⊢\s*\S/.test(m) ? m : ' ')))) { if (!allowFor(allAllows, 'goal', line, report, file)) report.error(file, line, 'hand-typed proof state (⊢ …); show goals with :::state or {{goals}}'); }
      return;
    }
    if (fence && fence.lang === 'lean') return; // verbatim fragments of elaborated files; checked separately
    const proseGoal = !fence && /⊢\s*[^`\s|]/.test(raw);
    if ((fence && raw.includes('⊢')) || proseGoal) {
      if (!allowFor(allAllows, 'goal', line, report, file)) report.error(file, line, 'hand-typed proof state (⊢ …); show goals with :::state, {{goals}} or {{steps}} (§3.2)');
    }
    if (/depends on axioms:/.test(raw) && !allowFor(allAllows, 'axioms', line, report, file)) report.error(file, line, 'hand-typed axiom list; use :::expected or {{output}} (§9.7)');
    if (/\.lean:\d+:\d+:\s*(error|warning)|^\s*(error|warning): |unsolved goals|Type mismatch\b/.test(raw) && !allowFor(allAllows, 'message', line, report, file)) {
      report.error(file, line, 'hand-typed Lean message; quote it from generated/out/ with :::read-the-error or :::expected (§9.7)');
    }
  });
}

/**
 * CONCEPTS.md and HINTS.md are read in the terminal and are not rendered with substitutions, so
 * they quote Lean output in `text` fences. Each such fence must be a verbatim part of a file under
 * generated/out/ (DECISIONS/open-05-engine-requests §5.6). `outs` is the normalised text of those files.
 */
const LOOKS_LIKE_OUTPUT = /\b(error|warning):|unsolved goals|Type mismatch|depends on axioms|does not depend on any axioms|⊢/;
export const normOutput = (t) => String(t).replace(/\r\n?/g, '\n').split('\n').map((l) => l.replace(/\s+$/, '')).join('\n').replace(/^\n+|\n+$/g, '');
export function lintCopiedOutput(file, src, outs, report) {
  const text = String(src).replace(/\r\n?/g, '\n');
  for (const m of text.matchAll(/^(`{3,}|~{3,})text[^\n]*\n([\s\S]*?)^\1\s*$/gm)) {
    const body = normOutput(m[2]);
    if (!body || !LOOKS_LIKE_OUTPUT.test(body)) continue;
    if (/<!--\s*lint-allow:\s*message\s+reason=\S/.test(text.slice(Math.max(0, m.index - 300), m.index))) continue;
    if (!outs.some((o) => o.includes(body))) {
      const line = text.slice(0, m.index).split('\n').length;
      report.error(file, line, 'this text fence looks like Lean output but is not a verbatim part of any file under generated/out/; copy it from there (§9.7)');
    }
  }
}

export function wordCount(s) {
  return stripInline(String(s)).split(/\s+/).filter((w) => /[\p{L}\p{N}]/u.test(w)).length;
}

/**
 * Reading-time floor of a lesson's core (AUDIT-LOG/09, fixer round 4). A lower bound on the minutes
 * a first pass takes, from fixed assumptions, so that a stated `minutes` below it is flagged before
 * any pilot measures it: every on-clock word, code included, at FLOOR_WPM (faster than the 130-150
 * words a minute of §3.2, so the floor stays a floor), plus FLOOR_COST.commit per commit block and
 * FLOOR_COST.lab per `:::lab`, plus the stated minutes of the on-clock practice (the Warm-ups and
 * one Core item per lens pair: a `…m` math variant counts instead of its code twin only when it is
 * shorter), plus FLOOR_COST.explain when the lesson has EXPLAIN IT. On-clock text excludes CARDS,
 * the bodies of folds (`:::fold`, `:::from-code`, `:::from-math`, `:::deeper`, `:::preview`) and
 * everything in a commit block but its `prompt:` and `choice:` text (a learner reads only one
 * `feedback:` line or `band:`; the keys and tags are data).
 *
 * @param beats [{ name, text }]   the lesson's beats (splitBeats)
 * @param exercises [{ id, tier, minutes }]   the exercise READMEs whose `lesson` is this lesson
 * @returns { floor, words, read, commits, labs, practice, explain }
 */
export const FLOOR_WPM = 200;
export const FLOOR_COST = { commit: 1, lab: 3, explain: 5 };
// In a commit block the learner reads the prompt and the choices before answering, then only one
// feedback line or one band, so those count as the per-choice feedback always has (not at all); keys,
// answers and misconception tags are data, never read.
const COMMIT_READ = /^(?:prompt|choice):\s*(?:[a-z0-9]+\s*\|\s*)?(.*?)(?:\s*\|\s*(?:correct|misc=\S+))?\s*$/;
export function onClockWords(text) {
  const out = [];
  let inFold = false;
  let fence = null;
  let lang = '';
  for (const l of String(text).replace(/\r\n?/g, '\n').split('\n')) {
    if (fence) {
      if (l.startsWith(fence) && !l.slice(fence.length).trim()) { fence = null; lang = ''; }
      else if (inFold) continue;
      else if (lang === 'commit') { const c = COMMIT_READ.exec(l); if (c) out.push(c[1]); }
      else out.push(l);
      continue;
    }
    const f = /^(`{3,}|~{3,})\s*([a-z-]*)/.exec(l);
    if (f) { fence = f[1]; lang = f[2]; continue; }
    const d = /^:::([a-z-]+)/.exec(l);
    if (d && FOLDS.includes(d[1])) { inFold = true; continue; }
    if (inFold) { if (/^:::\s*$/.test(l)) inFold = false; continue; }
    // A directive line is read only for its quoted text (a caption, a prompt); its keys and paths are not.
    out.push(d ? [...l.matchAll(/"([^"]*)"/g)].map((m) => m[1]).join(' ') : l);
  }
  return wordCount(out.join('\n'));
}
export function readingFloor(beats, exercises = []) {
  const on = beats.filter((b) => b.name !== 'CARDS');
  const words = on.reduce((n, b) => n + onClockWords(b.text), 0);
  const body = on.map((b) => b.text).join('\n');
  const commits = (body.match(/^```commit\b/gm) || []).length;
  const labs = (body.match(/^:::lab\s/gm) || []).length;
  const clock = exercises.filter((e) => ['warm-up', 'core'].includes(e.tier) && Number.isInteger(e.minutes));
  const byId = new Map(clock.map((e) => [String(e.id), e]));
  const practice = clock.reduce((n, e) => {
    const id = String(e.id);
    if (id.endsWith('m') && byId.has(id.slice(0, -1))) return n; // counted with its code twin
    const twin = byId.get(`${id}m`);
    return n + (twin ? Math.min(e.minutes, twin.minutes) : e.minutes);
  }, 0);
  const explain = beats.some((b) => b.name === 'EXPLAIN IT') ? FLOOR_COST.explain : 0;
  const read = Math.ceil(words / FLOOR_WPM);
  return { floor: read + commits * FLOOR_COST.commit + labs * FLOOR_COST.lab + practice + explain, words, read, commits, labs, practice, explain };
}

const POSITIONAL = /\b(the (example|proof|one) (above|below)|the (first|second|previous|next|other) example|the former|the latter)\b/gi;

/**
 * Route-aware back-references (§4.2; AUDIT-LOG/07 spine fix). A `{{lesson X}}` that points back
 * to a lesson some route through this lesson never visits (the fast lane skips 02-03; Essentials
 * skips 08-05 and 11-01; math-express skips 09, 11-01 and 12-04) reads as prior knowledge to a
 * reader who never met it. It must carry a qualifier in its paragraph ("on the core paths",
 * "on the fast lane", "if your path took it", …) or an alternative `{{lesson Y}}` in its sentence
 * that the uncovered routes do visit ("{{lesson 02-03}} (or {{lesson 02-00}} on the fast lane)").
 *
 * @param routes [{ name, ids }] every lens route of every path; only those containing `id` count.
 */
export const ROUTE_QUALIFIER = /\b(core paths?|(math )?fast lane|Essentials path|on Essentials|math-express|express path|on (your|some|every|the longer|other) (route|path)s?|if (you (did|took|read|have taken)|your (path|route) (took|takes|included|includes))|(off|not on) (your|some|the (Essentials|express)) (route|path)s?)\b/i;

export function lintRouteRefs(file, body, line0, id, routes, report) {
  // a route marked `soft` (a further variant of a path, mastery-math through math-express) warns
  // instead of failing the build, until its chapters' owners have answered (open-site-variant-routes)
  const mine = routes.filter((r) => r.ids.includes(id)).map((r) => ({ name: r.name, soft: !!r.soft, before: new Set(r.ids.slice(0, r.ids.indexOf(id))) }));
  if (!mine.length) return;
  const lines = String(body).replace(/\r\n?/g, '\n').split('\n');
  const paras = [];
  let cur = null;
  let fence = null;
  lines.forEach((raw, k) => {
    if (fence) { if (new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`).test(raw)) fence = null; return; }
    const f = /^(`{3,}|~{3,})/.exec(raw);
    if (f) { if (cur) paras.push(cur); cur = null; fence = f[1]; return; }
    if (!raw.trim() || /^:::/.test(raw)) { if (cur) paras.push(cur); cur = null; if (!/^:::/.test(raw)) return; }
    if (!cur) cur = { line: line0 + k, text: '' };
    cur.text += (cur.text ? '\n' : '') + raw;
  });
  if (cur) paras.push(cur);
  // `{{lesson X}}`, or a plain "lesson X" / "Lesson X" in prose (code spans removed first).
  const REF = /\{\{lesson (\d\d-\d\d)\}\}|\b[Ll]esson (\d\d-\d\d)\b/g;
  // An alternative stands next to the reference it replaces, joined by "or" or "and":
  // "{{lesson 02-03}} (or {{lesson 02-00}} on the fast lane)", "{{lesson 01-03}} and {{lesson 01-00}}".
  const JOIN = /^[\s,()]*(\(?or|and)\b[\s,()]*$/;
  for (const p of paras) {
    if (!/lesson \d\d-\d\d/i.test(p.text)) continue;
    // Code spans blanked to spaces of the same length, so offsets still match p.text.
    const plain = p.text.replace(/`[^`\n]*`/g, (m) => ' '.repeat(m.length));
    const qualified = ROUTE_QUALIFIER.test(plain);
    // Sentence boundaries: after . ? ! ; or :, before a capital, a brace or a parenthesis.
    const cuts = [0, ...[...plain.matchAll(/(?<=[.?!;:])\s+(?=[A-Z{(*])/g)].map((m) => m.index), Infinity];
    const sentenceOf = (at) => cuts.findIndex((c, k) => at >= c && at < cuts[k + 1]);
    const refs = [...plain.matchAll(REF)].map((m) => ({ x: m[1] || m[2], at: m.index, end: m.index + m[0].length, sen: sentenceOf(m.index) }));
    for (const ref of refs) {
      const x = ref.x;
      if (x >= id) continue; // forward pointers are not back-references
      const missing = mine.filter((r) => !r.before.has(x));
      if (!missing.length || qualified) continue;
      const alts = refs.filter((o) => o.sen === ref.sen && o.x !== x && JOIN.test(o.at > ref.at ? plain.slice(ref.end, o.at) : plain.slice(o.end, ref.at)));
      const uncovered = missing.filter((r) => !alts.some((o) => r.before.has(o.x)));
      if (!uncovered.length) continue;
      const ln = p.line + (p.text.slice(0, ref.at).match(/\n/g) || []).length;
      const say = uncovered.every((r) => r.soft) ? report.warn.bind(report) : report.error.bind(report);
      say(file, ln, `lesson ${x} is a back-reference to a lesson the route${uncovered.length > 1 ? 's' : ''} ${uncovered.map((r) => r.name).join(', ')} never visit${uncovered.length > 1 ? '' : 's'} before ${id}; add an alternative ("(or {{lesson …}} on the fast lane)") or a qualifier ("on the core paths, …") in its paragraph`);
    }
  }
}

/**
 * A hand-typed "lesson NN-LL" in lesson prose or commit text (AUDIT-LOG/03, spine review): it is
 * not a link, so the build's path checks never see it and a reader who skipped that lesson gets no
 * title. Write {{lesson NN-LL}}. Code spans, fences other than `commit`, HTML comments and
 * directive lines are not prose and stay as they are; `lint-allow: lesson-ref` covers a deliberate one.
 */
const PLAIN_LESSON = /\b[Ll]essons? \d\d-\d\d\b/g;
export function lintPlainLessonRefs(file, body, line0, report, extra = []) {
  const lines = String(body).replace(/\r\n?/g, '\n').split('\n');
  const { allows } = extractProse(body, line0);
  const allAllows = [...allows, ...extra];
  let fence = null;
  let inComment = false;
  lines.forEach((raw, k) => {
    const line = line0 + k;
    if (fence) { if (new RegExp(`^\\${fence.tick[0]}{${fence.tick.length},}\\s*$`).test(raw)) { fence = null; return; } if (fence.lang !== 'commit') return; }
    else {
      const f = /^(`{3,}|~{3,})(\S*)/.exec(raw);
      if (f) { fence = { tick: f[1], lang: f[2] }; return; }
      if (/^:::/.test(raw)) return;
    }
    let text = raw;
    if (inComment) { if (!text.includes('-->')) return; inComment = false; text = text.slice(text.indexOf('-->') + 3); }
    text = text.replace(/<!--[\s\S]*?-->/g, ' ');
    if (text.includes('<!--')) { text = text.slice(0, text.indexOf('<!--')); inComment = true; }
    text = text.replace(/`+[^`]*`+/g, ' ').replace(/\{\{[^}]*\}\}/g, ' ');
    for (const m of text.matchAll(PLAIN_LESSON)) {
      if (!allowFor(allAllows, 'lesson-ref', line, report, file)) report.error(file, line, `hand-typed "${m[0]}"; write {{lesson ${m[0].slice(-5)}}} so it links and the build checks it`);
    }
  });
}

/**
 * An exercise README is read as plain Markdown, on GitHub and in the editor, as well as on its
 * lesson page; a site placeholder (`{{lesson 43-02}}`, `{{name Nat.dvd_add}}`) shows there as raw
 * braces. Write plain text ("lesson 43-02", `Nat.dvd_add`). Code spans and fences are left alone.
 */
export function lintExerciseReadmePlain(file, body, line0, report) {
  let fence = null;
  String(body).replace(/\r\n?/g, '\n').split('\n').forEach((raw, k) => {
    const f = /^\s*(`{3,}|~{3,})/.exec(raw);
    if (fence) { if (f && f[1][0] === fence[0] && f[1].length >= fence.length) fence = null; return; }
    if (f) { fence = f[1]; return; }
    const m = /\{\{[^}]*\}?\}?/.exec(raw.replace(/`+[^`]*`+/g, ' '));
    if (m) report.error(file, line0 + k, `site placeholder "${m[0]}" in an exercise README, which learners read as plain Markdown; write plain text ("lesson 43-02", \`Nat.dvd_add\`)`);
  });
}

/** Words that say the course is still being written; README.md and START.md never carry them once it is released. */
const BUILD_PHASE_WORDS = /build-phase|being rebuilt|being built/i;
/**
 * README.md and START.md are the first pages a learner opens on GitHub, which renders the raw file,
 * so a build-phase note there says the released course is unfinished (Phase 5 docs triage). Applies
 * whenever `site.json` says a release state other than "build".
 */
export function lintReleasedDoc(file, text, releaseState, report) {
  if (releaseState === 'build') return;
  String(text).replace(/\r\n?/g, '\n').split('\n').forEach((raw, k) => {
    const m = BUILD_PHASE_WORDS.exec(raw);
    if (m) report.error(file, k + 1, `"${m[0]}" in ${file}: the course is released (site.json release_state "${releaseState}"); remove the build-phase note`);
  });
}

/* ------------------------------------------------------------------ */
/* Lessons                                                             */
/* ------------------------------------------------------------------ */

/**
 * @param o { file, id, fm, pre, beats, perBeat: {name: collect}, cfg, misc: Set, leanFiles: () => [{path, text}],
 *           exists(path), readRepo(path), chapterNum }
 */
export function lintLesson(o, report) {
  const { file, id, fm } = o;
  const chNum = Number(id.slice(0, 2));
  // Before the first beat: only the SPDX comment.
  const pre = o.pre.text.replace(/<!--\s*SPDX-License-Identifier:[^>]*-->/, '').trim();
  if (!/<!--\s*SPDX-License-Identifier:\s*CC-BY-NC-SA-4\.0\s*-->/.test(o.pre.text)) report.error(file, o.pre.line, 'the SPDX comment must follow the front matter');
  if (pre) report.error(file, o.pre.line, 'only the SPDX comment may come before ## RECALL');
  // Beats, in order.
  const names = o.beats.map((b) => b.name);
  let last = -1;
  for (const b of o.beats) {
    const k = BEATS.indexOf(b.name);
    if (k < 0) { report.error(file, b.line, `"## ${b.name}" is not a lesson beat (${BEATS.join(', ')})`); continue; }
    if (k <= last) report.error(file, b.line, `"## ${b.name}" is out of order or repeated`);
    last = Math.max(last, k);
  }
  for (const req of BEATS.filter((x) => x !== 'YOUR THEOREM')) if (!names.includes(req)) report.error(file, 1, `missing "## ${req}"`);
  const milestone = Number(fm.milestone) > 0;
  if (milestone && !names.includes('YOUR THEOREM')) report.error(file, 1, 'milestone lessons need "## YOUR THEOREM"');
  if (!milestone && names.includes('YOUR THEOREM')) report.error(file, 1, '"## YOUR THEOREM" belongs only in milestone lessons');

  const all = { commits: [], cards: [], directives: [], fences: [], pairs: [] };
  for (const [beat, c] of Object.entries(o.perBeat)) {
    for (const k of Object.keys(all)) for (const x of c[k] || []) all[k].push({ ...x, beat });
  }
  // Commits
  const commits = all.commits;
  const inCommit = commits.filter((c) => c.beat === 'COMMIT');
  // A fast-lane lesson's predictions double as its placement check: up to three (§3.1, DECISIONS/0006 #5).
  // A first-time lesson's predictions are its placement check too (§4.1): up to four, one per idea
  // the skip must test (DECISIONS/open-35-00-placement-commits.md).
  const maxCommits = fm.lane === 'math-fast' ? 3 : fm.lane === 'first-time' ? 4 : 2;
  const range = { 3: 'one to three commit blocks in a fast-lane lesson', 4: 'one to four commit blocks in a first-time lesson' }[maxCommits] || 'one or two commit blocks';
  if (inCommit.length < 1 || inCommit.length > maxCommits) report.error(file, 1, `COMMIT needs ${range} (found ${inCommit.length})`);
  for (const c of commits) if (c.beat !== 'COMMIT') report.error(file, c.line, 'commit blocks belong in ## COMMIT');
  const ids = new Set();
  const revealDirs = all.directives.filter((d) => d.name === 'reveal');
  const reveals = new Set(revealDirs.map((d) => d.args.pos[0]));
  for (const c of commits) {
    if (!c.id) report.error(file, c.line, 'commit block needs an id');
    else if (ids.has(c.id)) report.error(file, c.line, `commit id "${c.id}" is repeated`);
    ids.add(c.id);
    if (!c.prompt) report.error(file, c.line, 'commit block needs a prompt');
    else if (wordCount(c.prompt) > 60) report.warn(file, c.line, `COMMIT prompt has ${wordCount(c.prompt)} words (target at most 60)`);
    if (c.id && !reveals.has(c.id)) report.error(file, c.line, `commit "${c.id}" has no :::reveal ${c.id}`);
    if (c.kind === 'choice') {
      if (c.choices.length < 2) report.error(file, c.line, 'a choice commit needs at least two choices');
      const right = c.choices.filter((x) => x.correct);
      if (right.length !== 1) report.error(file, c.line, `a choice commit needs exactly one correct choice (found ${right.length})`);
      const keys = new Set();
      for (const x of c.choices) {
        if (keys.has(x.key)) report.error(file, x.line, `choice key "${x.key}" is repeated`);
        keys.add(x.key);
        if (x.correct) continue;
        if (!x.misc) report.error(file, x.line, `wrong choice "${x.key}" must name a misconception tag (misc=…)`);
        else if (!o.misc.has(x.misc)) report.error(file, x.line, `unknown misconception tag "${x.misc}" (site/misconceptions/, chapter.json local_tags or the AI taxonomy)`);
        if (!c.feedback[x.key]) report.error(file, x.line, `wrong choice "${x.key}" needs a feedback line`);
      }
      for (const k of Object.keys(c.feedback)) if (!keys.has(k)) report.error(file, c.line, `feedback for unknown choice "${k}"`);
      if (c.answer !== null || Object.keys(c.bands).length || (c.values || []).length || c.exact) report.error(file, c.line, 'a choice commit takes choices and feedback, not answer, band or exact');
    } else if (c.kind === 'number') {
      if (c.answer === null || !/^-?\d+$/.test(String(c.answer).trim())) report.error(file, c.line, `number commit answer must resolve to an integer (got "${c.answer}")`);
      if (c.answer !== null && !/\{\{\s*fact\s/.test(c.rawAnswer || '')) report.error(file, c.line, 'number commit answer must be {{fact …}}, never hand-typed (§3.2)');
      if (!c.bands.exact) report.error(file, c.line, 'number commit needs an exact band');
      const ans = Number(c.answer);
      // "close" (within 10 %) cannot fire when 10 % of the answer is below 1, and is never right
      // when the commit declares `exact: true`; either way it may be left out (open-00-requests §19).
      const closeOptional = c.exact || Math.abs(ans) * 0.1 < 1;
      // A close band no whole number can reach never shows; say so (open-site-fixer §16).
      if (c.bands.close && Math.abs(ans) * 0.1 < 1) report.warn(file, c.bands.close.line || c.line, `band "close" cannot fire: no whole number other than ${ans} is within 10 % of it; leave it out`);
      for (const b of BANDS) {
        const band = c.bands[b];
        if (!band) { if (b !== 'exact' && !(b === 'close' && closeOptional)) report.error(file, c.line, `number commit needs a "${b}" band with feedback${b === 'close' ? ' (or exact: true)' : ''}`); continue; }
        if (b !== 'exact' && !band.text) report.error(file, band.line, `band "${b}" needs written feedback`);
        // "other" may carry no tag when its feedback covers several beliefs.
        if (['low', 'high'].includes(b) || (b === 'close' && c.exact)) {
          if (!band.misc) report.error(file, band.line, `band "${b}" must name a misconception tag (misc=…)`);
          else if (!o.misc.has(band.misc)) report.error(file, band.line, `unknown misconception tag "${band.misc}"`);
        } else if (band.misc && !o.misc.has(band.misc)) report.error(file, band.line, `unknown misconception tag "${band.misc}"`);
      }
      for (const v of c.values || []) {
        if (v.value === ans) report.error(file, v.line, `band "=${v.value}" is the answer; per-value bands are for wrong answers`);
        if (!v.text) report.error(file, v.line, `band "=${v.value}" needs written feedback`);
        if (!v.misc) report.error(file, v.line, `band "=${v.value}" must name a misconception tag (misc=…)`);
        else if (!o.misc.has(v.misc)) report.error(file, v.line, `unknown misconception tag "${v.misc}"`);
      }
      if (c.choices.length) report.error(file, c.line, 'a number commit takes answer and band lines, not choices');
    } else report.error(file, c.line, `commit kind must be choice or number (got "${c.kind}")`);
  }
  // A registry misconception a commit tests here is placed here, so the reference page and the
  // coverage lint see it ({ lesson, note: "revisit" | "preview" }; open-site-fixer §7).
  if (o.miscData) {
    const tested = new Map();
    for (const c of commits) for (const x of [...c.choices, ...Object.values(c.bands), ...(c.values || [])]) if (x && /^M\d+$/.test(x.misc || '') && !tested.has(x.misc)) tested.set(x.misc, x.line || c.line);
    for (const [mid, line] of tested) {
      const m = o.miscData.get(mid);
      if (m && !(m.placements || []).some((p) => p && String(p.lesson) === id)) report.error(file, line, `misc=${mid} is tested here, but site/misconceptions/${mid}.json has no placement for ${id}; add { "lesson": "${id}", "note": "revisit" } (or "preview") there and in chapter.json`);
    }
  }
  for (const r of reveals) if (r && !ids.has(r)) report.error(file, 1, `:::reveal ${r} has no matching commit`);
  // Cards: exactly NN-LL-a and NN-LL-b.
  const cards = all.cards;
  if (cards.length !== 2) report.error(file, 1, `a lesson needs exactly two cards (found ${cards.length})`);
  const cardIds = cards.map((c) => c.id).sort();
  if (cards.length === 2 && (cardIds[0] !== `${id}-a` || cardIds[1] !== `${id}-b`)) report.error(file, 1, `card ids must be ${id}-a and ${id}-b (found ${cardIds.join(', ')})`);
  for (const c of cards) {
    if (c.beat !== 'CARDS') report.error(file, c.line, 'card blocks belong in ## CARDS');
    if (!c.q || !c.a) report.error(file, c.line, 'a card needs q and a');
  }
  // Directives
  const dirs = all.directives;
  const has = (n, f = () => true) => dirs.some((d) => d.name === n && f(d));
  const proving = fm.explain === 'proof';
  if (proving && !has('paper')) report.error(file, 1, 'a lesson that proves a theorem needs a :::paper block (§3.2)');
  // A first-time lesson with no Lean (CURRICULUM §4.5, 26-00) may waive the block with
  // <!-- lint-allow: read-the-error reason=… -->; no other lesson may (open-26-00-read-the-error-lint).
  const allows = Object.values(o.perBeat).flatMap((c) => c.allows || []);
  const waived = (kind) => allows.find((a) => new RegExp(`^lint-allow:\\s*${kind}\\s+reason=\\S`).test(a.text));
  const rteWaiver = waived('read-the-error');
  if (rteWaiver && fm.lane !== 'first-time') report.error(file, rteWaiver.line, 'lint-allow: read-the-error is accepted only on a lane: first-time lesson (§3.2)');
  else if (rteWaiver && has('read-the-error')) report.warn(file, rteWaiver.line, 'lint-allow: read-the-error is not needed: the lesson has a :::read-the-error block');
  if (chNum >= 4 && chNum < 50 && !has('read-the-error') && !(rteWaiver && fm.lane === 'first-time')) report.error(file, 1, 'every lesson from chapter 04 on needs a :::read-the-error block (§3.2); a lane: first-time lesson without Lean may carry <!-- lint-allow: read-the-error reason=… --> instead');
  if (proving && !has('not-proved')) report.error(file, 1, 'a lesson that ends in a green check needs a :::not-proved block (§3.2)');
  for (const d of dirs.filter((x) => x.name === 'not-proved')) {
    const body = d.body.replace(/```[\s\S]*?```/g, '').trim();
    if (/^Nothing new beyond \{\{lesson \d\d-\d\d\}\}( \(or \{\{lesson \d\d-\d\d\}\} on the fast lane\))?\.?$/.test(body)) continue;
    const w = wordCount(body.replace(/\{\{[^}]*\}\}/g, 'x'));
    if (w < 40 || w > 120) report.warn(file, d.line, `:::not-proved has ${w} words (target 40-120, or one line "Nothing new beyond {{lesson NN-LL}}")`);
  }
  // Labs
  const labs = dirs.filter((d) => d.name === 'lab');
  if (fm.lab && fm.lab !== 'none' && !labs.some((d) => d.args.pos[0] === fm.lab)) report.error(file, 1, `front matter names lab "${fm.lab}" but the lesson has no :::lab ${fm.lab}`);
  for (const d of labs) {
    if (d.args.pos[0] === fm.lab && d.args.kv.model !== fm.lab_model) report.error(file, d.line, `:::lab model=${d.args.kv.model} differs from lab_model "${fm.lab_model}"`);
    captionCheck(file, d.line, d.args.kv.caption, report);
  }
  // Folds and sidebars
  for (const d of dirs.filter((x) => x.name === 'fold')) {
    if (!/^Write something before opening/.test(d.raw.trim())) report.warn(file, d.line, 'Socratic folds should be marked "Write something before opening"');
  }
  const lensAllowed = !!waived('lens');
  if (has('from-code') && !has('from-math') && !lensAllowed) report.error(file, 1, 'a lesson with :::from-code also needs :::from-math, or <!-- lint-allow: lens reason=… --> (§2.7)');
  for (const d of dirs.filter((x) => x.name === 'deeper')) { const w = wordCount(d.body); if (w > 400) report.warn(file, d.line, `:::deeper has ${w} words (at most 400)`); }
  for (const d of dirs.filter((x) => x.name === 'from-code' || x.name === 'from-math')) {
    const n = (d.body.match(/[.!?](\s|$)/g) || []).length;
    if (n > 6) report.warn(file, d.line, `:::${d.name} has ${n} sentences (2-6)`);
  }
  // Two-handed pairs: one code and one math example, and no positional references (§2.7).
  for (const p of all.pairs) {
    if (p.lenses.length !== 2 || !p.lenses.includes('code') || !p.lenses.includes('math')) report.error(file, p.line, 'a two-handed pair is one :::two-handed code block next to one :::two-handed math block');
  }
  if (all.pairs.length) {
    const body = o.beats.map((b) => b.text).join('\n');
    for (const m of body.matchAll(POSITIONAL)) {
      const ln = o.beats[0].line + body.slice(0, m.index).split('\n').length;
      report.error(file, ln, `positional reference "${m[0]}" in a lesson with two-handed examples; the lens switch reorders them, so name the example (§2.7)`);
    }
  }
  // Skim markers: at most 40 % of core words per lens.
  const proseWords = (s) => wordCount(extractProse(s).blocks.filter((b) => b.kind !== 'fold').map((b) => b.text).join(' '));
  const core = o.beats.filter((b) => b.name !== 'CARDS').reduce((n, b) => n + proseWords(b.text), 0);
  for (const lens of ['code', 'math']) {
    const w = dirs.filter((d) => d.name === 'familiar' && d.args.pos[0] === lens).reduce((n, d) => n + proseWords(d.body), 0);
    if (core && w / core > 0.4) report.warn(file, 1, `:::familiar ${lens} covers ${Math.round((100 * w) / core)} % of core words (at most 40 %)`);
  }
  // Misconception callouts come after the reveal of the commit that tested them (§4.9).
  for (const d of dirs.filter((x) => x.name === 'misconception')) {
    const mid = d.args.pos[0];
    const testers = commits.filter((c) => c.choices.some((x) => x.misc === mid) || Object.values(c.bands).some((b) => b.misc === mid) || (c.values || []).some((b) => b.misc === mid));
    if (!testers.length) {
      // A revisit (an earlier placement, or a placement noted "revisit") needs no commit here (open-10-02-deciders §5).
      const pls = (o.miscData?.get(mid)?.placements || []).filter(Boolean);
      const revisit = pls.some((p) => p.lesson === id && p.note === 'revisit') || pls.some((p) => String(p.lesson) < id && !(p.note || '').startsWith('preview'));
      if (!revisit) report.warn(file, d.line, `:::misconception ${mid} is not tested by a commit in this lesson`);
      continue;
    }
    const rv = revealDirs.filter((r) => testers.some((c) => c.id === r.args.pos[0]));
    if (rv.length && !rv.some((r) => r.line < d.line)) report.error(file, d.line, `:::misconception ${mid} must come after the reveal of the commit that tested it (§4.9)`);
  }
  // Figures (§3.6): at least one per lesson; a concept figure where the lesson introduces something.
  for (const d of dirs.filter((x) => x.name === 'instances')) captionCheck(file, d.line, d.args.kv.caption, report);
  const figs = dirs.filter((d) => ['figure', 'state', 'steps', 'tree', 'lab', 'instances', 'deps'].includes(d.name));
  if (!figs.length) report.error(file, 1, 'every lesson needs at least one figure (:::figure, :::state, :::steps, :::tree or a lab) (§3.6)');
  if ((list(fm.introduces).length || list(fm.constructs).length) && !has('figure')) report.error(file, 1, 'a lesson whose introduces or constructs list is non-empty needs a concept figure (:::figure) (§3.6)');
  for (const d of dirs.filter((x) => x.name === 'figure')) {
    captionCheck(file, d.line, d.args.kv.caption, report);
    if (!d.args.kv.misread) report.error(file, d.line, ':::figure needs misread="…" (the wrong conclusion a reader might draw) (§3.6)');
  }
  for (const d of dirs.filter((x) => x.name === 'built-but')) if (d.args.kv.prompt && wordCount(d.args.kv.prompt) > 60) report.warn(file, d.line, 'built-but prompt is over 60 words');
  // lean fragments: verbatim from an elaborated file; @readonly files only in :::preview or :::deeper (§3.2, §3.7).
  const norm = (s) => s.replace(/\r\n?/g, '\n').split('\n').map((l) => l.trimEnd()).join('\n').trim();
  for (const f of all.fences.filter((x) => x.lang === 'lean')) {
    const frag = norm(f.code);
    let host = null;
    if (f.src) {
      if (!o.exists(f.src)) { report.error(file, f.line, `lean fence src= file not found: ${f.src}`); continue; }
      if (!norm(o.readRepo(f.src)).includes(frag)) { report.error(file, f.line, `lean fragment does not appear verbatim in ${f.src}`); continue; }
      host = { path: f.src, text: o.readRepo(f.src) };
    } else {
      host = o.leanFiles().find((t) => norm(t.text).includes(frag)) || null;
      if (!host) { report.error(file, f.line, 'lean fragment is not part of any committed .lean file; add src=<path> (§3.2)'); continue; }
    }
    if (/^--\s*@readonly\b/m.test(host.text.split('\n').slice(0, 4).join('\n')) && !['preview', 'deeper'].includes(f.dir)) {
      report.error(file, f.line, `fragment from the @readonly file ${host.path} may appear only in :::preview or :::deeper (§3.7)`);
    }
  }
  // Lengths (§3.2): warnings only.
  if (core < 1400 || core > 2800) report.warn(file, 1, `core prose is ${core} words (target 1,400-2,800)`);
  if (Number.isInteger(fm.minutes)) {
    const t = readingFloor(o.beats, o.exercises || []);
    if (fm.minutes < t.floor) report.warn(file, 1, `minutes: ${fm.minutes} is below the reading-time floor of ${t.floor} (${t.words} on-clock words at ${FLOOR_WPM} a minute = ${t.read}, ${t.commits} commit${t.commits === 1 ? '' : 's'} x ${FLOOR_COST.commit}, ${t.labs} lab${t.labs === 1 ? '' : 's'} x ${FLOOR_COST.lab}, practice ${t.practice}, EXPLAIN IT ${t.explain}); re-stamp the lesson, or move depth into folds or CONCEPTS.md (§3.4)`);
  }
  const reason = o.beats.find((b) => b.name === 'REASON');
  if (reason) { const w = proseWords(reason.text); if (w < 600 || w > 1600) report.warn(file, reason.line, `REASON is ${w} words (target 600-1,200, up to 1,600)`); }
  const folds = dirs.filter((d) => ['fold', 'from-code', 'from-math', 'deeper', 'preview'].includes(d.name)).reduce((n, d) => n + wordCount(d.body), 0);
  if (folds > 1500) report.warn(file, 1, `folds hold ${folds} words (at most 1,500 per lesson)`);
}

export function captionCheck(file, line, cap, report) {
  if (!/^What you['’]re looking at:/.test(cap || '')) report.error(file, line, 'caption must start with "What you\'re looking at:"');
  else if (wordCount(cap) > 40) report.warn(file, line, `caption has ${wordCount(cap)} words (target at most 40)`);
}

/** Chapter-level rules that no single lesson can satisfy alone (§3.2). */
export function lintChapterLessons(ch, lessonDirs, report) {
  const n = ch.chapter;
  const file = `${ch.folder}/README.md`;
  if (!lessonDirs.length) return;
  const all = lessonDirs.flat();
  const np = all.filter((d) => d.name === 'not-proved');
  const full = np.filter((d) => !/^Nothing new beyond \{\{lesson \d\d-\d\d\}\}( \(or \{\{lesson \d\d-\d\d\}\} on the fast lane\))?\.?$/.test(d.body.trim()));
  if (np.length && !full.length) report.error(file, 0, `chapter ${n} needs at least one full :::not-proved entry, not only "Nothing new beyond …" (§3.2)`);
  if (['22', '23', '24', '25', '26', '45'].includes(n) && !np.some((d) => d.args.kv.scope === 'system')) report.error(file, 0, `chapter ${n} needs a :::not-proved scope=system entry (§3.2)`);
  if (['05', '09', '12', '22', '24', '41', '45'].includes(n) && !all.some((d) => d.name === 'built-but')) report.error(file, 0, `chapter ${n} needs a :::built-but prediction card (§3.1)`);
  // §2.7: every spine chapter from 03 to 12 has a :::from-math live-link item that touches ℝ or
  // Mathlib, i.e. a {{live <chapter>/live/…}} link (a file of the math package) inside the fold.
  if (Number(n) >= 3 && Number(n) <= 12 && !all.some((d) => d.name === 'from-math' && LIVE_MATHLIB.test(d.body))) report.error(file, 0, `chapter ${n} needs a :::from-math fold with a Mathlib live link, {{live ${ch.folder.split('/').pop()}/live/<File>[#decl]}} to a file in math/${ch.folder}/live/ (§2.7)`);
}

/**
 * Choice commits render their choices as A, B, C, D in file order. When one letter holds most of a
 * chapter's correct answers (at least four choice commits), the answer can be guessed by position
 * (DECISIONS/open-21-integration.md §6: every 05 and 21 commit had it second). `commits` are the
 * parsed choice commits of the chapter's lessons, `{ choices: [{ correct }] }`.
 */
export function lintAnswerPositions(file, commits, report) {
  const pos = commits.filter((c) => c.kind === 'choice').map((c) => c.choices.findIndex((x) => x.correct)).filter((i) => i >= 0);
  if (pos.length < 4) return;
  const counts = new Map();
  for (const i of pos) counts.set(i, (counts.get(i) || 0) + 1);
  for (const [i, k] of counts) {
    if (k * 2 > pos.length) report.warn(file, 0, `${k} of the chapter's ${pos.length} choice commits have the correct answer at ${'ABCDEFGH'[i]}; vary its position so it cannot be guessed (§3.2)`);
  }
}

/** A {{live …}} key in a chapter's live/ folder: a Mathlib file of the math package (§2.7, §10.6). */
export const LIVE_MATHLIB = /\{\{live\s+[^\s}]*\/live\/[^}]*\}\}/;

/* ------------------------------------------------------------------ */
/* Built output                                                        */
/* ------------------------------------------------------------------ */

export function lintHtml(file, html, report, base = '/learn/prove-it/') {
  for (const m of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)) {
    if (!/\bsrc\s*=/.test(m[1]) || m[2].trim()) report.error(file, 0, 'inline <script> (CSP: script-src \'self\')');
  }
  if (/<style\b/i.test(html)) report.error(file, 0, 'inline <style> (CSP: style-src \'self\')');
  for (const m of html.matchAll(/<[a-z][^>]*>/gi)) {
    const tag = m[0];
    if (/\son[a-z]+\s*=/i.test(tag)) report.error(file, 0, `inline event handler: ${tag.slice(0, 80)}`);
    if (/\sstyle\s*=/i.test(tag)) report.error(file, 0, `inline style attribute: ${tag.slice(0, 80)}`);
  }
  if (/<iframe\b|<frame\b|<object\b|<embed\b/i.test(html)) report.error(file, 0, 'frames and embeds are not allowed (§10.6)');
  for (const m of html.matchAll(/\s(src|href|action|poster|data)\s*=\s*"([^"]*)"/gi)) {
    const [, attr, url] = m;
    if (/^javascript:/i.test(url)) report.error(file, 0, `javascript: URL in ${attr}`);
    if (attr.toLowerCase() !== 'href' && /^(https?:)?\/\//i.test(url)) report.error(file, 0, `external URL in ${attr}: ${url}`);
    if (/^\/(?!\/)/.test(url) && !url.startsWith(base)) report.error(file, 0, `root-absolute ${attr} outside ${base}: ${url}`);
    if (/^data:/i.test(url)) report.error(file, 0, `data: URL in ${attr} (CSP)`);
  }
}

export function lintJs(file, src, report) {
  const code = src.replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, '');
  const rules = [
    [/\beval\s*\(/, 'eval('],
    [/\bnew\s+Function\b|\bFunction\s*\(/, 'Function constructor'],
    [/setAttribute\(\s*['"]style['"]/, "setAttribute('style', …)"],
    [/localStorage\.clear\s*\(/, 'localStorage.clear() (the origin is shared with other courses)'],
    [/document\.write\s*\(/, 'document.write'],
    [/\.innerHTML\s*=|\.outerHTML\s*=|insertAdjacentHTML/, 'innerHTML (use textContent and DOM nodes)'],
    [/\bfetch\(\s*['"`]https?:/, 'fetch of an external URL'],
    [/\.cssText\s*=|\.style\s*=\s*['"`]/, 'string style assignment'],
  ];
  for (const [rx, what] of rules) if (rx.test(code)) report.error(file, 0, `forbidden in shipped JS: ${what}`);
}

function walk(dir, out = []) {
  for (const e of readdirSync(dir)) {
    const p = join(dir, e);
    if (statSync(p).isDirectory()) walk(p, out); else out.push(p);
  }
  return out;
}

/* ------------------------------------------------------------------ */
/* Claims that a ./prove command is missing                            */
/* ------------------------------------------------------------------ */

// The essentials capstone's documents said its grader was missing after it had shipped, so learners
// settled for `./prove axioms` (essentials capstone round 1). A course document may say a `./prove`
// command is not there only while the engine really lacks it.
export const MISSING_COMMAND = /\b(not (available|implemented|built)( in [^.,;:"]{1,40})? yet|not implemented|is not built|until it lands|(when|once) the grader lands)\b/i;

/**
 * What the engine at `root` implements: `stubs`, the command words whose handler is still a stub
 * (`notImplementedIO "Prove.cmdSandbox"` gives `sandbox`), and `sets`, whether `./prove check` grades
 * checkpoints, drills and capstones (tools/Prove/Sets.lean present and not a stub). Null without tools/Prove.
 */
export function engineCommands(root) {
  const dir = join(root, 'tools', 'Prove');
  if (!existsSync(dir)) return null;
  const stubs = new Set();
  for (const f of walk(dir).filter((p) => p.endsWith('.lean'))) {
    for (const m of readFileSync(f, 'utf8').matchAll(/notImplementedIO\s+"Prove\.cmd(\w+)"/g)) stubs.add(m[1].toLowerCase());
  }
  const setsFile = join(dir, 'Sets.lean');
  const sets = existsSync(setsFile) && !/notImplementedIO/.test(readFileSync(setsFile, 'utf8'));
  return { stubs, sets };
}

/** The set a course document belongs to: `CP2`, `capstone-essentials`, `D1`, or null for a chapter. */
export function setOfDoc(relPath) {
  const p = relPath.split(/[\\/]/);
  if (p[0] === 'checkpoints' && p[1]) { const m = /^(CP\d+)/.exec(p[1]); return m ? m[1] : null; }
  if (p[0] === 'capstones' && p[1] && p.length > 2) return `capstone-${p[1]}`;
  if (p[0] === 'drills' && p[1] === 'mastery' && p[2] && p.length > 3) return p[2];
  return null;
}

/**
 * One document: a line outside code fences that says something is not available yet is an error
 * when it names a `./prove` command the engine implements, or when it sits in the document of a set
 * whose grader has shipped (`pending` lists the set IDs site.json still marks as pending). A line that
 * names a stub command (`--sandbox`) is left alone. `<!-- lint-allow: command-claim reason=… -->` covers
 * the paragraph after it.
 */
export function lintCommandClaims(file, src, report, { setId = null, pending = [], engine = null } = {}) {
  if (!engine) return;
  if (setId && pending.includes(setId)) return;
  const { allows } = extractProse(src);
  const names = (line) => [...engine.stubs].some((s) => new RegExp(`(--|\\bprove\\s+)${s}\\b`).test(line));
  let fence = null;
  String(src).replace(/\r\n?/g, '\n').split('\n').forEach((line, k) => {
    if (fence) { if (new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`).test(line)) fence = null; return; }
    const f = /^\s*(`{3,}|~{3,})/.exec(line);
    if (f) { fence = f[1]; return; }
    // a quoted message (a function that throws "not implemented") is not a claim about a command
    const m = MISSING_COMMAND.exec(line.replace(/"[^"]*"|“[^”]*”/g, ' '));
    if (!m || names(line)) return;
    // while the engine does not grade sets yet, a line about a set flag may say so
    if (!engine.sets && /--(checkpoint|drill|capstone)\b/.test(line)) return;
    const cmd = /\.\/prove\s+[\w-]+/.exec(line);
    const setGraded = setId && engine.sets;
    if (!cmd && !setGraded) return;
    if (allowFor(allows, 'command-claim', k + 1, report, file)) return;
    const what = cmd && !setGraded ? `\`${cmd[0]}\`` : `the grader of ${setId}`;
    report.error(file, k + 1, `says "${m[0]}", but the engine implements ${what}: describe the command as it works today (tools/ARCHITECTURE.md)`);
  });
}

/**
 * Every course document under chapters/, checkpoints/, capstones/ and drills/, and the root README,
 * through lintCommandClaims; and every set in site.json `graders_pending` while the engine grades sets.
 */
export function lintCommandClaimsTree(root, pending, report) {
  const engine = engineCommands(root);
  if (!engine) return;
  if (engine.sets) {
    for (const id of pending) report.error('site/site.json', 0, `graders_pending lists ${id}, but \`./prove check\` grades checkpoints, drills and capstones (tools/Prove/Sets.lean): remove it`);
  }
  const skip = new Set(['impl', 'fixtures', 'mutants', 'node_modules', '.lake']);
  const docs = [];
  const visit = (dir) => {
    if (!existsSync(dir)) return;
    for (const e of readdirSync(dir)) {
      const p = join(dir, e);
      if (statSync(p).isDirectory()) { if (!skip.has(e)) visit(p); } else if (e.endsWith('.md')) docs.push(p);
    }
  };
  for (const d of ['chapters', 'checkpoints', 'capstones', 'drills']) visit(join(root, d));
  if (existsSync(join(root, 'README.md'))) docs.push(join(root, 'README.md'));
  for (const p of docs) {
    const r = relative(root, p).split('\\').join('/');
    lintCommandClaims(r, readFileSync(p, 'utf8'), report, { setId: setOfDoc(r), pending, engine });
  }
}

export function checkLinks(dist, redirects, report) {
  const files = walk(dist).filter((f) => f.endsWith('.html'));
  const idCache = new Map();
  const ids = (f) => {
    if (!idCache.has(f)) idCache.set(f, new Set([...readFileSync(f, 'utf8').matchAll(/\sid="([^"]+)"/g)].map((m) => m[1])));
    return idCache.get(f);
  };
  for (const f of files) {
    const html = readFileSync(f, 'utf8');
    const rel = relative(dist, f);
    for (const m of html.matchAll(/\s(href|src)="([^"]+)"/g)) {
      const url = m[2].replace(/&amp;/g, '&');
      if (/^(https?:|mailto:)/.test(url)) continue;
      const [path, frag] = url.split('#');
      if (!path) { if (frag && !ids(f).has(frag)) report.error(rel, 0, `link to missing fragment #${frag}`); continue; }
      if (!path.startsWith('/')) { report.error(rel, 0, `relative link not supported by the link check: ${url}`); continue; }
      if (redirects.has(path.replace(/\/$/, ''))) continue;
      let target = join(dist, path);
      if (path.endsWith('/')) target = join(target, 'index.html');
      if (!existsSync(target)) { report.error(rel, 0, `broken link: ${url}`); continue; }
      if (frag && target.endsWith('.html') && !ids(target).has(frag)) report.error(rel, 0, `link to missing fragment: ${url}`);
    }
  }
}

/** Byte budgets (§10.8): CSS ≤ 20 KB, shared lab runtime ≤ 30 KB gzipped, each lab model ≤ 150 KB gzipped. */
export function checkBudgets(assetsDir, report) {
  const out = {};
  const css = join(assetsDir, 'course.css');
  if (existsSync(css)) {
    out.css = statSync(css).size;
    if (out.css > 20 * 1024) report.error('assets/course.css', 0, `CSS is ${(out.css / 1024).toFixed(1)} KB (budget 20 KB)`);
  }
  const RUNTIME = ['runtime.js', 'lean-highlight.js'];
  const rt = RUNTIME.map((p) => join(assetsDir, 'labs', p)).filter(existsSync);
  out.runtimeGz = gzipSync(Buffer.concat(rt.map((p) => readFileSync(p)))).length;
  if (out.runtimeGz > 30 * 1024) report.error('assets/labs', 0, `shared lab runtime is ${(out.runtimeGz / 1024).toFixed(1)} KB gzipped (budget 30 KB)`);
  const labsDir = join(assetsDir, 'labs');
  out.labModules = existsSync(labsDir) ? readdirSync(labsDir).filter((f) => /\.(js|css)$/.test(f) && !RUNTIME.includes(f)).sort()
    .map((f) => ({ file: f, gz: gzipSync(readFileSync(join(labsDir, f))).length })) : [];
  for (const m of out.labModules) if (out.runtimeGz + m.gz > 30 * 1024) report.error(`assets/labs/${m.file}`, 0, `runtime plus ${m.file} is ${((out.runtimeGz + m.gz) / 1024).toFixed(1)} KB gzipped (budget 30 KB)`);
  // The code font (§10.8 has no font line; 64 KB per weight keeps a phone's first lesson light).
  const fonts = join(assetsDir, 'fonts');
  out.fonts = existsSync(fonts) ? readdirSync(fonts).filter((f) => f.endsWith('.woff2')).map((f) => ({ file: f, size: statSync(join(fonts, f)).size })) : [];
  for (const f of out.fonts) if (f.size > 64 * 1024) report.error(`assets/fonts/${f.file}`, 0, `font is ${(f.size / 1024).toFixed(1)} KB (budget 64 KB)`);
  out.models = [];
  const data = join(assetsDir, 'data');
  if (existsSync(data)) {
    for (const f of walk(data).filter((x) => x.endsWith('.json'))) {
      const buf = readFileSync(f);
      const gz = gzipSync(buf).length;
      const rel = relative(assetsDir, f);
      out.models.push({ file: rel, gz });
      if (/\/(cards|course)\.json$/.test(f)) continue;
      if (gz > 150 * 1024) report.error(rel, 0, `lab model is ${(gz / 1024).toFixed(1)} KB gzipped (budget 150 KB)`);
      try { JSON.parse(buf); } catch { report.error(rel, 0, 'lab model is not valid JSON'); }
    }
  }
  return out;
}

/* ------------------------------------------------------------------ */
/* Tokens                                                              */
/* ------------------------------------------------------------------ */

function hexRgb(h) {
  const m = /^#([0-9a-f]{6})$/i.exec(h.trim());
  if (!m) return null;
  const n = parseInt(m[1], 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
function lum([r, g, b]) {
  const f = (c) => { c /= 255; return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}
export function contrast(a, b) {
  const [x, y] = [lum(hexRgb(a)), lum(hexRgb(b))].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
}
export function hue(hex) {
  const [r, g, b] = hexRgb(hex).map((c) => c / 255);
  const max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min;
  if (!d) return 0;
  let h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
  h *= 60;
  return h < 0 ? h + 360 : h;
}
const hueDist = (a, b) => { const d = Math.abs(hue(a) - hue(b)) % 360; return d > 180 ? 360 - d : d; };

function tokenBlock(css, selectorRx) {
  const m = selectorRx.exec(css);
  if (!m) return null;
  const start = css.indexOf('{', m.index) + 1;
  let depth = 1, j = start;
  while (j < css.length && depth) { if (css[j] === '{') depth++; else if (css[j] === '}') depth--; j++; }
  const body = css.slice(start, j - 1);
  return Object.fromEntries([...body.matchAll(/--([a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\b/g)].map((x) => [x[1], x[2]]));
}

export const TEXT_PAIRS = [
  ['ink', 'paper'], ['muted', 'paper'], ['accent', 'paper'], ['good', 'paper'], ['bad', 'paper'], ['warn', 'paper'],
  ['ink', 'wash'], ['muted', 'wash'], ['accent', 'wash'], ['good', 'wash'], ['bad', 'wash'],
  ['ink', 'code'], ['muted', 'code'], ['hl-k', 'code'], ['hl-t', 'code'], ['hl-s', 'code'], ['hl-n', 'code'], ['hl-c', 'code'], ['hl-d', 'code'], ['bad', 'code'], ['warn', 'code'],
  ['accent-ink', 'accent'], ['ink', 'mark'], ['ink', 'iv'], ['muted', 'iv'], ['accent', 'iv'],
];

export function checkTokens(css, cfg, report) {
  const light = tokenBlock(css, /:root\s*\{/);
  const darkMedia = tokenBlock(css, /:root:not\(\[data-theme="light"\]\)\s*\{/);
  const dark = tokenBlock(css, /:root\[data-theme="dark"\]\s*\{/);
  const out = { pairs: [], hue: [] };
  if (!light || !dark || !darkMedia) { report.error('assets/course.css', 0, 'token blocks for light, auto-dark and forced-dark themes are required (§10.7)'); return out; }
  for (const [k, v] of Object.entries(dark)) if (darkMedia[k] !== v) report.error('assets/course.css', 0, `dark token --${k} differs between the media-query block and [data-theme="dark"]`);
  const root = { paper: '#FBF8F1', ink: '#1E2227', muted: '#5B616B', rule: '#E2DBCA' };
  const rootDark = { paper: '#0E1116', ink: '#E7E2D7', muted: '#9AA0A8', rule: '#262B33' };
  for (const [k, v] of Object.entries(root)) if ((light[k] || '').toUpperCase() !== v) report.error('assets/course.css', 0, `light token --${k} must be the root site's ${v}`);
  for (const [k, v] of Object.entries(rootDark)) if ((dark[k] || '').toUpperCase() !== v) report.error('assets/course.css', 0, `dark token --${k} must be the root site's ${v}`);
  if ((light.accent || '').toUpperCase() !== cfg.accent.light.toUpperCase()) report.error('assets/course.css', 0, `--accent must be ${cfg.accent.light}`);
  if ((dark.accent || '').toUpperCase() !== cfg.accent.dark.toUpperCase()) report.error('assets/course.css', 0, `dark --accent must be ${cfg.accent.dark}`);
  for (const [theme, t] of [['light', light], ['dark', dark]]) {
    for (const [fg, bg] of TEXT_PAIRS) {
      if (!t[fg] || !t[bg]) { report.error('assets/course.css', 0, `${theme} token --${!t[fg] ? fg : bg} is missing`); continue; }
      const r = contrast(t[fg], t[bg]);
      out.pairs.push({ theme, fg, bg, ratio: r });
      if (r < 4.5) report.error('assets/course.css', 0, `${theme}: --${fg} on --${bg} has contrast ${r.toFixed(2)}:1 (needs 4.5:1)`);
    }
  }
  const waived = new Map((cfg.accent_waivers || []).map((w) => [w.other.toUpperCase(), w.ruling]));
  out.hue = cfg.other_accents.map((o) => ({ other: o, dist: hueDist(cfg.accent.light, o), waiver: waived.get(o.toUpperCase()) || null }));
  for (const h of out.hue) if (h.dist < 35 && !h.waiver) report.error('assets/course.css', 0, `accent hue is ${h.dist.toFixed(1)}° from ${h.other} (needs 35°, or a recorded owner waiver)`);
  return out;
}
