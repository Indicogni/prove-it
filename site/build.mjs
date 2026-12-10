#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Static site builder for "Prove It: Hands-On Mastery of Theorem Proving in Lean 4", ported from
// the TLA+ course's generator. Node 20+, zero npm runtime dependencies (AUTHORING §10.8).
//
//   node site/build.mjs                    build the course repository into dist/
//   node site/build.mjs --root <dir>       build another repo-shaped tree (test fixtures)
//   node site/build.mjs --out <dir>        write somewhere other than <repo>/dist
//   node site/build.mjs --quiet            no report (exit code only)
//   node site/build.mjs --times <file>     also write the per-lens minutes of every built lesson
//
// Output: <out>/learn/prove-it/** (asset paths equal request paths), plus <out>/404.html,
// <out>/_headers and <out>/_redirects. Exit code 1 on any lint error.
//
// Inputs: chapters/*/chapter.json (and math/chapters/*), lesson files, chapter READMEs,
// exercise READMEs, HINTS.md, figures/*.svg and figures.json, generated/ (facts, out, states,
// labs, schedule seeds), labs/models/ (Tier B), site/paths.json, site/misconceptions/.

import { readFileSync, writeFileSync, mkdirSync, existsSync, readdirSync, statSync, rmSync, copyFileSync } from 'node:fs';
import { join, dirname, relative, resolve, posix } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import { parseFrontMatter, render, splitBeats, escapeHtml, slugify, stripInline, renderInline, BEATS, titleHtml, titleText } from './lib/md.mjs';
import { highlightLean, highlightLabelled, splitHtmlLines, UNICODE, glyphs, codeGlyphs, stripLabels, emojiWords, hasEmoji, readingAt } from './lib/lean-highlight.mjs';
import { parseStates, stepAt } from './lib/state-parse.mjs';
import { goalsHtml, goalHtml, stateHtml, stepsHtml, inlineGoalsHtml, sourceHtml, messagesHtml, parseLabels } from './lib/goal.mjs';
import { validateFigure, figureWarnings, inlineFigure, goalTreeSvg, deltaText, courseMapSvg, spineSvg, tallClass, terminalSvg } from './lib/figgen.mjs';
import { liveLink, liveUrlLink, decodeLiveLink, liveSource, MAX_CODE, CAVEAT, PRACTICE_CAVEAT } from './lib/livelink.mjs';
import { toLean, show as showProp } from './lib/prop.mjs';
import { checkQuantModel, showStatement, toLean as quantLean } from './lib/quant.mjs';
import { checkEpsModel, evalSeq, show as showRat } from './lib/epsn.mjs';
import * as lint from './lib/lint.mjs';
import { checkPredictor, checkTruthModel, checkStepperModel, checkPlausible, checkArena, checkNamesData, checkDepsData, defBlock } from './lib/labdata.mjs';
import { layers as bpLayers, links as bpLinks, blockedBy as bpBlockedBy, shortName as bpShort, STATUS as BP_STATUS } from './lib/blueprint.mjs';
import { tacticIndex, constructIndex, introducedBy, pinnedCheckCards } from './lib/registry.mjs';
import { pinnedTraces, parseTrace, instanceTreeSvg } from './lib/instances.mjs';
import { expandPath, onLens, lensRoute } from './lib/paths.mjs';
import { parseTaxonomy, taxonomyProblems } from './lib/taxonomy.mjs';
import { partsMinutes } from './lib/sets.mjs';

const SITE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(SITE, '..');

/* ------------------------------------------------------------------ */
/* Arguments and configuration                                         */
/* ------------------------------------------------------------------ */

const args = process.argv.slice(2);
// A flag's value is the next word; a missing value or another flag in its place (`--times --out d`
// once wrote a file named "--out") stops the build with a usage line and exit code 2.
const USAGE = 'usage: node site/build.mjs [--root <dir>] [--out <dir>] [--times <file>] [--quiet]';
const arg = (name, dflt) => {
  const k = args.indexOf(`--${name}`);
  if (k < 0) return dflt;
  const v = args[k + 1];
  if (v === undefined || v.startsWith('--')) { console.error(`--${name} needs a value, not ${v === undefined ? 'nothing' : `"${v}"`}\n${USAGE}`); process.exit(2); }
  return v;
};
const ROOT = resolve(arg('root', REPO));
const OUT = resolve(arg('out', join(REPO, 'dist')));
const QUIET = args.includes('--quiet');
// --times <file>: also write every built lesson's generated minutes per lens, for the engine's
// TIMES.md (DECISIONS/open-05-readme-times.md). The build never writes outside <out> unless asked.
const TIMES_OUT = arg('times', null);

const report = new lint.Report();
const rel = (p) => relative(ROOT, p).split('\\').join('/');
const readJson = (p) => JSON.parse(readFileSync(p, 'utf8'));
const siteFile = (name) => (existsSync(join(ROOT, 'site', name)) ? join(ROOT, 'site', name) : join(SITE, name));
const ls = (p) => (existsSync(p) ? readdirSync(p).sort() : []);
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();

const cfg = readJson(siteFile('site.json'));
const BASE = cfg.base;
const ORIGIN = cfg.origin;
const DIST = join(OUT, BASE.replace(/^\/|\/$/g, ''));
const url = (...parts) => BASE + parts.filter(Boolean).join('/') + '/';
const LABS = new Map(cfg.labs.map((l) => [l.id, l]));
const PATHS = existsSync(join(ROOT, 'site', 'paths.json')) ? readJson(join(ROOT, 'site', 'paths.json')) : { essentials_lessons: [] };
const ESSENTIALS = new Set(PATHS.essentials_lessons || []);

const MISCONCEPTIONS = new Map();
for (const f of ls(join(ROOT, 'site', 'misconceptions')).filter((x) => /^M\d+\.json$/.test(x))) {
  try { const m = readJson(join(ROOT, 'site', 'misconceptions', f)); MISCONCEPTIONS.set(m.id, m); } catch { report.error(`site/misconceptions/${f}`, 0, 'not valid JSON'); }
}

/* ------------------------------------------------------------------ */
/* Generated data: facts, outputs, states, versions                    */
/* ------------------------------------------------------------------ */

const FACT_FIELDS = ['verdict', 'first_error_kind', 'first_error_line', 'errors', 'warnings', 'sorries', 'axioms', 'goals_after', 'cases', 'eval', 'version_scoped', 'line'];
const FACTS = {};
const FACT_HEADER = {};
for (const f of ls(join(ROOT, 'generated', 'facts')).filter((x) => x.endsWith('.json'))) {
  const j = readJson(join(ROOT, 'generated', 'facts', f));
  // `./prove dev facts` writes the header fields next to a `facts` table (AUTHORING §9.1).
  const entries = j.facts && typeof j.facts === 'object' && !Array.isArray(j.facts) ? { ...j, ...j.facts } : j;
  delete entries.facts;
  for (const [k, v] of Object.entries(entries)) {
    if (['toolchain', 'mathlib', 'build_date', '_comment', 'v'].includes(k)) { if (!(k in FACT_HEADER) && k !== '_comment') FACT_HEADER[k] = v; continue; }
    if (v && typeof v === 'object') FACTS[k] = v;
  }
}
const nf = new Intl.NumberFormat('en-US');

function factValue(key, field, where, opts = {}) {
  if (field === 'seconds') { report.error(where.file, where.line, 'the seconds fact is advisory and is never quoted (§9.1)'); return null; }
  if (!FACT_FIELDS.includes(field)) { report.error(where.file, where.line, `unknown fact field "${field}" (${FACT_FIELDS.join(', ')})`); return null; }
  const f = FACTS[key];
  if (!f) { report.error(where.file, where.line, `unknown fact key "${key}" (not in generated/facts/)`); return null; }
  const v = f[field];
  if (v === null || v === undefined) { report.error(where.file, where.line, `fact ${key} has no ${field}`); return null; }
  if (Array.isArray(v)) return v.length ? v.join(', ') : 'none';
  if (typeof v === 'object') { report.error(where.file, where.line, `fact ${key} ${field} is a table; show it with :::expected`); return null; }
  return typeof v === 'number' && !opts.raw ? nf.format(v) : String(v);
}

function readOutput(key, where) {
  const p = join(ROOT, 'generated', 'out', `${key}.txt`);
  if (!existsSync(p)) { report.error(where.file, where.line, `unknown output key "${key}" (generated/out/${key}.txt is missing)`); return null; }
  return readFileSync(p, 'utf8').replace(/\s+$/, '');
}

/**
 * The lines of a `./prove` output that are Lean's own: from the first `<file>:<line>:<col>:` message
 * to the last line before the checker's verdict. The checker's header (the key, "elaborated: …")
 * and its verdict lines are not Lean's (DECISIONS/open-04-output-wrapper).
 */
function leanSpan(lines) {
  const first = lines.findIndex((l) => /^\S+\.lean:\d+:\d+: (error|warning|information|info)\b/.test(l));
  if (first < 0) return null;
  let last = lines.length - 1;
  while (last > first && /^(goal met|goal not met|as expected|not as expected|expect|starter state|policy|axioms|raw log|replay|statement|hidden|vacuity|every hypothesis|survives)\b/i.test(lines[last])) last--;
  return [first, last];
}

function outBlock(text, key, label) {
  const lines = text.split('\n');
  const span = leanSpan(lines);
  const split = span && (span[0] > 0 || span[1] < lines.length - 1);
  const emoNote = hasEmoji(text) ? ' <span class="code-note muted small">the copy keeps Lean’s marks, which show here as [ok], [failed] and [error]</span>' : '';
  return `<figure class="out${split ? ' split' : ''}"><figcaption><span class="lbl">${label}</span> <code class="path">${escapeHtml(key)}</code>${emoNote}` +
    `<button type="button" class="copy" hidden>Copy</button></figcaption><pre tabindex="0" data-src="${escapeHtml(text)}"><code>${emojiWords(markOutput(text, span))}</code></pre>` +
    `${split ? '<p class="out-key muted small"><span class="ol-ck-k" aria-hidden="true"></span>The marked lines are Lean’s messages; the others are the course checker’s.</p>' : ''}</figure>`;
}

/** Engine output with message headers marked (word plus glyph, never colour alone). */
function markOutput(text, span = null) {
  return text.split('\n').map((l, k) => {
    const m = /^(.*?:\d+:\d+: )?(error|warning)(:.*)$/.exec(l);
    const html = m ? `<span class="ol ${m[2]}">${escapeHtml(m[1] || '')}<span class="ow">${m[2] === 'error' ? '✗ ' : '! '}${m[2]}</span>${codeGlyphs(m[3])}</span>` : codeGlyphs(l);
    if (!span) return html;
    return `<span class="${k >= span[0] && k <= span[1] ? 'ol-lean' : 'ol-ck'}">${html}</span>`;
  }).join('\n');
}

function renderOutput(key, where, expected, lean = false) {
  const text = readOutput(key, where);
  if (text === null) return '';
  if (!lean) return outBlock(text, key, expected ? 'Expected output' : 'Output');
  const lines = text.split('\n');
  const span = leanSpan(lines);
  if (!span) { report.error(where.file, where.line, `{{output ${key} lean}}: generated/out/${key}.txt has no Lean message`); return ''; }
  return outBlock(lines.slice(span[0], span[1] + 1).join('\n'), key, 'Lean says');
}

/** :::read-the-error <key>: one real generated error, annotated (I30 style). */
function renderReadError(key, bodyHtml, where) {
  const text = readOutput(key, where);
  if (text === null) return '';
  if (!/\berror\b/.test(text)) report.error(where.file, where.line, `generated/out/${key}.txt has no error to read`);
  return `<section class="rte"><p class="callout-h"><span class="g" aria-hidden="true">✗</span>Read the error</p>${outBlock(text, key, 'Lean says')}` +
    `<div class="rte-notes"><p class="lbl">How to read it</p>${bodyHtml}</div></section>`;
}

/** :::built-but [key] prompt="…": an output that feels wrong; predict why before the explanation opens. */
function renderBuiltBut(key, prompt, bodyHtml, where, ctx) {
  const text = key ? readOutput(key, where) : null;
  const n = (ctx.bbCount = (ctx.bbCount || 0) + 1);
  return `<section class="built-but" id="bb-${n}"><p class="kicker"><span>It built, but…</span></p>` +
    `${text !== null && key ? outBlock(text, key, 'The build said') : ''}<p class="prompt">${renderInline(prompt, { file: where.file })}</p>` +
    `<details class="fold bb-why"><summary><span class="fold-k">Predict first, then open</span><span class="fold-q">Why</span></summary><div class="fold-body">${bodyHtml}</div></details></section>`;
}

const STATES = new Map();
function loadStates(key, where) {
  if (STATES.has(key)) return STATES.get(key);
  const p = join(ROOT, 'generated', 'states', `${key}.json`);
  let r = null;
  if (!existsSync(p)) report.error(where.file, where.line, `unknown states key "${key}" (generated/states/${key}.json is missing)`);
  else {
    const parsed = parseStates(readFileSync(p, 'utf8'));
    if (!parsed.ok) report.error(rel(p), 0, `not a proof-state document: ${parsed.errors.join('; ')}`);
    else {
      for (const e of parsed.errors) report.warn(rel(p), 0, e);
      const raw = readJson(p);
      if (raw.v !== 1) report.error(rel(p), 0, 'states documents are version 1 (§9.2)');
      for (const s of parsed.decls.flatMap((d) => d.steps)) for (const g of [...s.before, ...s.after]) if (g.synth) report.error(rel(p), 0, `step ${s.n}: a goal without its "text" field; the Infoview text must come from Lean (§9.2)`);
      r = { ...parsed, raw, path: rel(p) };
    }
  }
  STATES.set(key, r);
  return r;
}
const decl0 = (st) => st.decls[0];
/**
 * `key` or `key#decl`: a states file, and optionally one declaration of it by its name or the last
 * part of it (the examples of a file merge into one declaration otherwise; open-07-site-requests §1).
 */
/**
 * `<!-- lint-allow: long-goal reason=… -->` within the 8 lines above a `:::state` or `:::lab` waives
 * its long-goal warning (§10.4), for a lesson that shows a long goal on purpose (11-06's LongGoal).
 */
function lintAllowed(L, line, kind) {
  if (!line || !L.body) return false;
  const lines = L.body.split('\n');
  const i = line - (L.bodyLine || 1);
  const rx = new RegExp(`<!--\\s*lint-allow:\\s*${kind}\\s+reason=\\S`);
  for (let k = Math.max(0, i - 9); k <= Math.min(lines.length - 1, i); k++) if (rx.test(lines[k])) return true;
  return false;
}
const longGoalAllowed = (L, line) => lintAllowed(L, line, 'long-goal');

function statesDecl(spec, where) {
  const [key, name] = String(spec).split('#');
  const st = loadStates(key, where);
  if (!st) return null;
  if (!name) return { st, decl: decl0(st), key };
  const d = st.decls.find((x) => x.decl === name || x.decl.endsWith(`.${name}`));
  if (!d) { report.error(where.file, where.line, `no declaration ${name} in generated/states/${key}.json (it has ${st.decls.map((x) => x.decl).join(', ')})`); return null; }
  return { st, decl: d, key };
}

function findStep(key, anchor, where) {
  const st = loadStates(key, where);
  if (!st) return null;
  const s = stepAt(st.decls, anchor);
  if (!s) report.error(where.file, where.line, `no step with anchor "${anchor}" in generated/states/${key}.json`);
  return s;
}

/** Lean source of a key: chapters/<key>.lean or math/chapters/<key>.lean. */
function leanSourcePath(key) {
  for (const p of [join('chapters', `${key}.lean`), join('math', 'chapters', `${key}.lean`)]) if (existsSync(join(ROOT, p))) return p.split('\\').join('/');
  return null;
}

function leanVersion() {
  const t = existsSync(join(ROOT, 'lean-toolchain')) ? readFileSync(join(ROOT, 'lean-toolchain'), 'utf8').trim() : '';
  const m = /:v?([\d.]+[\w.-]*)$/.exec(t);
  return m ? m[1] : null;
}
function mathlibVersion() {
  if (FACT_HEADER.mathlib && typeof FACT_HEADER.mathlib === 'string' && /^v\d/.test(FACT_HEADER.mathlib)) return FACT_HEADER.mathlib;
  const p = join(ROOT, 'math', 'lake-manifest.json');
  if (!existsSync(p)) return null;
  const m = (readJson(p).packages || []).find((x) => x.name === 'mathlib');
  return m ? m.inputRev || m.rev : null;
}
const versionOf = (what) => (what === 'lean' ? leanVersion() : what === 'mathlib' ? mathlibVersion() : what === 'date' ? (FACT_HEADER.build_date || null) : null);

/* ------------------------------------------------------------------ */
/* Registries: tactics, constructs, figures                            */
/* ------------------------------------------------------------------ */

// The engine registries (keyed by `id`, constants by `constant`) win; the schedule seeds supply
// display names (`<;>`, `·`) and stand in where no registry has been generated (site/lib/registry.mjs).
const genJson = (f) => { const p = join(ROOT, 'generated', f); return existsSync(p) ? { file: `generated/${f}`, data: readJson(p) } : null; };
const TACTICS = tacticIndex({ regs: ['tactics.core.json', 'tactics.math.json'].map(genJson).filter(Boolean), schedule: genJson('schedule.tactics.json') });
const CONSTRUCTS = constructIndex({ regs: ['constructs.core.json', 'constructs.math.json'].map(genJson).filter(Boolean), schedule: genJson('schedule.constructs.json') });
/**
 * Which `constructs` items count toward the cap of six (§3.7 rule 1): the registry's `counts`
 * field, read from the generated registries and from the registry sources, so a token that is
 * registered but still waiting for its schedule row is counted the same way.
 */
const CONSTRUCT_COUNTS = new Map();
for (const [f, nameKey] of [['generated/constructs.core.json', 'name'], ['generated/constructs.math.json', 'name'], ['tools/registry/constructs.core.json', 'key'], ['tools/registry/constructs.math.json', 'key']]) {
  const p = join(ROOT, f);
  if (!existsSync(p)) continue;
  for (const e of readJson(p).entries || []) {
    const c = e.counts !== false;
    for (const n of [e[nameKey], e.constant].filter(Boolean).map(String)) CONSTRUCT_COUNTS.set(n, (CONSTRUCT_COUNTS.get(n) || false) || c);
  }
}
// `exact?` and `exact` need different anchors: `?` becomes `-q` (open-site-fixer §14).
// `?`, `!` and `'` keep a mark of their own, so `pow_mul` and `pow_mul'`, `Array.set` and `Array.set!` get distinct anchors.
const anchorOf = (prefix, s) => `${prefix}-${String(s).replace(/\?/g, '-q').replace(/!/g, '-bang').replace(/'/g, '-prime').replace(/[^\p{L}\p{N}_.-]+/gu, '-').replace(/-+/g, '-').replace(/^-|-$/g, '')}`;
/** {{tactic …}} and {{name …}}: the link, plus a warning when the lesson comes before every introducing lesson. */
/**
 * The `#check` cards a chapter pins under `#guard_msgs` in its demos and examples:
 * Map(name -> { file, line, info }) (AUTHORING §3.7 rule 6). Cached per chapter folder.
 */
const pinnedChecksCache = new Map();
function pinnedChecks(folder) {
  if (pinnedChecksCache.has(folder)) return pinnedChecksCache.get(folder);
  const out = new Map();
  for (const sub of ['demos', 'examples']) {
    for (const f of ls(join(ROOT, folder, sub)).filter((x) => x.endsWith('.lean'))) {
      const file = `${folder}/${sub}/${f}`;
      for (const [name, pin] of pinnedCheckCards(readRepo(file))) if (!out.has(name)) out.set(name, { file, ...pin });
    }
  }
  pinnedChecksCache.set(folder, out);
  return out;
}

function registryLink(kind, name, where, lessonId) {
  const e = kind === 'tactic' ? TACTICS.resolve(name) : CONSTRUCTS.resolve(name);
  if (!e && kind === 'name' && lessonId) {
    // A Mathlib-branch lesson may cite a constant whose #check card a demo of its chapter pins (§3.7 rule 6;
    // open-30-requests §4, open-31-construct-rows §3): the name links to that pinned card.
    const L0 = lessonById.get(lessonId);
    const pin = L0 && (L0.fm.branch === 'math' || L0.ch.folder.startsWith('math/')) ? pinnedChecks(L0.ch.folder).get(name) : null;
    if (pin) return { href: `${cfg.repo}/blob/main/${pin.file}#L${pin.line}`, title: pin.info || `#check ${name}` };
  }
  if (!e) return null;
  if (lessonId && !introducedBy(e, lessonId)) report.warn(where.file, where.line, `{{${kind} ${name}}} is first introduced in ${e.firsts.map((f) => f.lesson).join(', ')}, after ${lessonId} (§3.7)`);
  return { href: `${url('reference')}#${anchorOf(kind === 'tactic' ? 'tactic' : 'name', kind === 'tactic' ? e.id : name)}`, title: e.meaning || '' };
}

const FIGURES = new Map(); // id -> { row, chapter }
const chapterJsonFiles = [
  ...ls(join(ROOT, 'chapters')).map((d) => join('chapters', d)),
  ...ls(join(ROOT, 'math', 'chapters')).map((d) => join('math', 'chapters', d)),
].filter((d) => existsSync(join(ROOT, d, 'chapter.json')));
// Capstones register their own figures under <capstone folder>/figures/figures.json (open-capstone-stack-vm-requests §5).
const capstoneFolders = Object.values(PATHS.capstones || {}).filter((d) => existsSync(join(ROOT, d)));
for (const d of [...chapterJsonFiles, ...capstoneFolders]) {
  const p = join(ROOT, d, 'figures', 'figures.json');
  if (!existsSync(p)) continue;
  for (const row of readJson(p).figures || []) {
    if (FIGURES.has(row.id)) report.error(`${d.split('\\').join('/')}/figures/figures.json`, 0, `figure ${row.id} is also registered in ${FIGURES.get(row.id).folder}/figures/figures.json`);
    else FIGURES.set(row.id, { row, folder: d.split('\\').join('/') });
  }
}

/* ------------------------------------------------------------------ */
/* Content discovery                                                   */
/* ------------------------------------------------------------------ */

const chapters = [];
const MISC = new Set([...MISCONCEPTIONS.keys(), ...cfg.ai_tags]);
const TAG_HOME = new Map();
for (const d of chapterJsonFiles) {
  const meta = readJson(join(ROOT, d, 'chapter.json'));
  const folder = d.split('\\').join('/');
  for (const t of meta.local_tags || []) {
    const tag = typeof t === 'string' ? t : t.tag;
    // A tag is defined once; a belief two chapters test is a registry misconception (open-site-fixer §14).
    if (TAG_HOME.has(tag)) report.error(`${d.split('\\').join('/')}/chapter.json`, 0, `local tag "${tag}" is also defined in ${TAG_HOME.get(tag)}; make it one misconception in site/misconceptions/ and test it by its M-ID in both`);
    else if (MISCONCEPTIONS.has(tag) || cfg.ai_tags.includes(tag)) report.error(`${d.split('\\').join('/')}/chapter.json`, 0, `local tag "${tag}" repeats a registry or AI-taxonomy tag`);
    TAG_HOME.set(tag, `${d.split('\\').join('/')}/chapter.json`);
    MISC.add(tag);
  }
  const ch = { ...meta, n: meta.chapter, folder, href: url(meta.slug), lessons: [], exercises: [], hints: new Map(), built: false, entries: new Map((meta.lessons || []).map((l) => [l.id, l])) };
  const file = `${folder}/README.md`;
  if (existsSync(join(ROOT, file))) {
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) report.error(file, 1, 'chapter README needs front matter');
    else {
      lint.lintChapterFrontMatter(fm.data, file, meta, report);
      Object.assign(ch, { file, fm: fm.data, body: fm.body, bodyLine: fm.bodyLine, built: true });
    }
  } else if (ls(join(ROOT, folder, 'lessons')).length) report.error(file, 0, 'the chapter has lessons but no README.md');
  chapters.push(ch);
}
chapters.sort((a, b) => a.n.localeCompare(b.n));
/** Spine chapters sit in numbered parts; branch and Mastery chapters have none and group by branch. */
const BRANCH_LABEL = { software: 'Software branch', math: 'Mathematics branch', mastery: 'Mastery', spine: 'The spine' };
const hasPart = (c) => c.part !== null && c.part !== undefined && c.part !== '';
const partKey = (c) => (hasPart(c) ? `part:${c.part}` : `branch:${c.branch || c.block || ''}`);
const groupLabel = (c) => (hasPart(c) ? `Part ${c.part}` : BRANCH_LABEL[c.branch || c.block] || String(c.branch || c.block || 'Other chapters'));
const PARTS = [];
for (const c of chapters) if (!PARTS.some((p) => p.id === partKey(c))) PARTS.push({ id: partKey(c), label: groupLabel(c), title: hasPart(c) ? c.part_title || '' : '' });

const SLUG_STOP = new Set('a an the and or of to in on at by for with from as is are be it its into than then that this what who how why when where about one two three your our'.split(' '));
const lessons = [];
for (const ch of chapters.filter((c) => c.built)) {
  // HINTS.md -> "### <id> hint N" and "### NN-LL check your explanation"
  const hp = join(ROOT, ch.folder, 'HINTS.md');
  if (existsSync(hp)) {
    let cur = null;
    readFileSync(hp, 'utf8').replace(/\r\n?/g, '\n').split('\n').forEach((l, k) => {
      const m = /^###\s+(.+?)\s*$/.exec(l);
      if (m) { cur = { title: m[1], line: k + 2, lines: [] }; ch.hints.set(m[1], cur); return; }
      if (/^#{1,2}\s/.test(l)) { cur = null; return; }
      if (cur) cur.lines.push(l);
    });
  }
  // Experimental lessons live in lessons/experimental/ (§12.10) and are read with the others when
  // their chapter.json entry sets experimental: true (DECISIONS/open-22-05-experimental-lesson §2).
  const lessonFiles = [
    ...ls(join(ROOT, ch.folder, 'lessons')).filter((x) => /^\d\d-[a-z0-9-]+\.md$/.test(x)).map((f) => ({ f, file: `${ch.folder}/lessons/${f}`, exp: false })),
    ...ls(join(ROOT, ch.folder, 'lessons', 'experimental')).filter((x) => /^\d\d-[a-z0-9-]+\.md$/.test(x)).map((f) => ({ f, file: `${ch.folder}/lessons/experimental/${f}`, exp: true })),
  ];
  for (const { f, file, exp } of lessonFiles) {
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'lesson needs front matter'); continue; }
    const id = `${ch.n}-${f.slice(0, 2)}`;
    const entry = ch.entries.get(id) || null;
    if (exp && entry && entry.experimental !== true) { report.error(file, 1, `${id} sits in lessons/experimental/, but its chapter.json entry does not set experimental: true (§12.10)`); continue; }
    if (!exp && entry && entry.experimental === true) report.error(file, 1, `${id} is experimental in chapter.json; move it to lessons/experimental/ (§12.10)`);
    const fast = PATHS.math_fast_lane || {};
    const replaced = (fast.with || []).includes(id) ? (fast.replaces || []).filter((r) => r.slice(0, 2) === id.slice(0, 2)).map((r) => ch.entries.get(r)).filter(Boolean) : [];
    lint.lintLessonFrontMatter(fm.data, file, id, cfg, entry, report, { counts: CONSTRUCT_COUNTS, replaced });
    const slug = f.replace(/\.md$/, '');
    if (entry && entry.slug && slug !== `${f.slice(0, 2)}-${entry.slug}`) report.error(file, 0, `file name should be ${f.slice(0, 2)}-${entry.slug}.md (the slug in chapter.json)`);
    // A permanent URL ends on a whole phrase, never on a function word (open-site-fixer §22). A
    // warning until the renames in DECISIONS/open-site-fixer-requests.md §22 land; then an error.
    if (entry && entry.slug && SLUG_STOP.has(entry.slug.split('-').pop())) report.warn(`${ch.folder}/chapter.json`, 0, `${id}: slug "${entry.slug}" ends in "${entry.slug.split('-').pop()}"; choose a whole-phrase slug before URLs freeze, and keep the old one in site/redirects.old.json`);
    const L = { id, file, ch, slug, entry, fm: fm.data, title: String(fm.data.title || id), body: fm.body, bodyLine: fm.bodyLine, href: url(ch.slug, slug), cards: [] };
    L.split = splitBeats(L.body, L.bodyLine);
    const cardsBeat = L.split.beats.find((b) => b.name === 'CARDS');
    if (cardsBeat) {
      const col = {};
      render(cardsBeat.text, { file, line0: cardsBeat.line + 1, collect: col, error: () => {} });
      L.cards = col.cards || [];
    }
    ch.lessons.push(L);
    lessons.push(L);
  }
  // A core chapter's Mathlib items sit at the same path in the math package (`math/chapters/45-…/
  // exercises/05-ex2m-…`, AUTHORING §16.1); they render on the chapter's lessons like the others, so
  // the short URL ./prove url prints for them lands (Mastery review, 2026-12-09).
  const exDirs = [ch.folder, ...(ch.folder.startsWith('chapters/') && isDir(join(ROOT, 'math', ch.folder, 'exercises')) ? [`math/${ch.folder}`] : [])];
  for (const [base, d] of exDirs.flatMap((b) => ls(join(ROOT, b, 'exercises')).filter((x) => isDir(join(ROOT, b, 'exercises', x))).map((x) => [b, x]))) {
    const m = /^(\d\d)-(ex\d+m?|st)-[a-z0-9-]+$/.exec(d) || /^(mx)-[a-z0-9-]+$/.exec(d);
    const path = `${base}/exercises/${d}`;
    if (!m) { report.error(path, 0, 'exercise folder must be LL-exK-slug, LL-exKm-slug, LL-st-slug or mx-slug (§7.1)'); continue; }
    const id = m[1] === 'mx' ? `${ch.n}-mx` : `${ch.n}-${m[1]}-${m[2]}`;
    const file = `${path}/README.md`;
    if (!existsSync(join(ROOT, file))) { report.error(file, 0, 'exercise README.md is missing'); continue; }
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'exercise README needs front matter'); continue; }
    lint.lintExerciseFrontMatter(fm.data, file, id, report);
    lint.lintExerciseReadmePlain(file, fm.body, fm.bodyLine || 1, report);
    // A math-package item of a core chapter is linted like any other: both content gaps are closed,
    // so the rule is an error again (DECISIONS/open-site-math-half-items.md, resolved in Phase 5).
    const say = report.error.bind(report);
    if (!/(^|\n)Done when: `\.\/prove check [^`]+` prints "[^"]+"\.?\s*$/.test(fm.body.trimEnd())) say(file, 0, 'exercise README must end with: Done when: `./prove check <id>` prints "<goal line>".');
    if (ch.exercises.some((e) => e.id === id)) { report.error(file, 0, `exercise ${id} is also in ${ch.exercises.find((e) => e.id === id).path}`); continue; }
    ch.exercises.push({ id, dir: d, path, file, fm: fm.data, body: fm.body, bodyLine: fm.bodyLine });
  }
}
const lessonById = new Map(lessons.map((l) => [l.id, l]));
const LENSES = ['code', 'math', 'both'];
const LENS_NAME = { code: 'Code', math: 'Math', both: 'Both' };
const PATH_CHAPTERS = chapters.map((c) => ({ n: c.n, lessons: [...c.entries.values()] }));
const ENTRY = new Map(PATH_CHAPTERS.flatMap((c) => c.lessons.map((l) => [l.id, { ...l, ch: c.n }])));
/** Every distinct lens route of every path, for the route-aware back-reference lint (lint.lintRouteRefs). */
const ROUTES = (() => {
  const out = [];
  for (const name of Object.keys(PATHS.paths || {})) {
    // every variant of a path with a `path_choice` is a route a learner takes (mastery-math through
    // math-express, and the fast lane its base path offers). They were `soft` (warnings) until their
    // chapters answered; since Phase 5 every route is hard, so a regression is an error
    // (open-site-variant-routes: closure-lesson prose stands alone, the closure is not widened).
    // The `soft` field stays for a future variant that needs a grace period.
    const top = expandPath(PATHS, PATH_CHAPTERS, name);
    (top.variants || [top]).forEach((ex, vi) => { for (const k of LENSES) {
      const ids = lensRoute(ex, k, ENTRY);
      const key = ids.join(' ');
      const label = `${name}${vi ? ` through ${ex.via}` : ''} (${k} lens${ex.fast && k === 'math' ? ', fast lane' : ''})`;
      const soft = false;
      const same = out.find((r) => r.key === key);
      if (same) { same.names.push(label); same.soft = same.soft && soft; continue; }
      out.push({ key, ids, names: [label], soft });
    } });
  }
  return out.map((r) => ({ name: r.names.join(' = '), ids: r.ids, soft: r.soft }));
})();
const LESSON_CAP = 45; // §3.1: the core of a lesson is at most 45 minutes

const cardById = new Map(lessons.flatMap((l) => l.cards.map((c) => [c.id, { ...c, lesson: l }])));

/* ------------------------------------------------------------------ */
/* Repository helpers                                                  */
/* ------------------------------------------------------------------ */

let leanCache = null;
function leanFiles() {
  if (leanCache) return leanCache;
  leanCache = [];
  const walk = (d) => {
    for (const e of ls(d)) {
      if (d === ROOT && ['node_modules', 'dist', '.git', '.lake', '.prove-out', '.tools', 'tools', 'site'].includes(e)) continue;
      if (e === '.lake' || e === 'test-fixtures') continue;
      const p = join(d, e);
      if (isDir(p)) walk(p); else if (e.endsWith('.lean')) leanCache.push({ path: rel(p), text: readFileSync(p, 'utf8') });
    }
  };
  walk(ROOT);
  return leanCache;
}
const exists = (p) => { const a = resolve(ROOT, p); return a.startsWith(ROOT) && existsSync(a); };
const readRepo = (p) => readFileSync(resolve(ROOT, p), 'utf8');

function resolveLink(href, fromFile, opts = {}) {
  const [path, frag] = href.split('#');
  const base = opts.root ? '' : posix.dirname(fromFile || '');
  const p = posix.normalize(posix.join(base, path)).replace(/\/$/, '');
  if (p.startsWith('..')) return { repo: p, exists: false };
  let m = /^((?:math\/)?chapters\/[^/]+)\/lessons\/(\d\d-[a-z0-9-]+)\.md$/.exec(p);
  if (m) { const l = lessons.find((x) => x.ch.folder === m[1] && x.slug === m[2]); if (l) return { href: l.href + (frag ? '#' + frag : '') }; }
  m = /^((?:math\/)?chapters\/[^/]+)(\/README\.md)?$/.exec(p);
  if (m) { const c = chapters.find((x) => x.folder === m[1] && x.built); if (c) return { href: c.href + (frag ? '#' + frag : '') }; }
  m = /^((?:math\/)?chapters\/[^/]+)\/exercises\/([^/]+)(\/README\.md)?$/.exec(p);
  if (m) {
    const c = chapters.find((x) => x.folder === m[1]);
    const ex = c?.exercises.find((x) => x.dir === m[2]);
    const l = ex && lessonById.get(String(ex.fm.lesson));
    if (l) return { href: `${l.href}#${ex.id}` };
  }
  if (p === 'START.md') return { href: url('start') };
  return { repo: p, exists: exists(p) };
}

/* ------------------------------------------------------------------ */
/* Templates                                                           */
/* ------------------------------------------------------------------ */

const LAYOUT = readFileSync(join(SITE, 'templates', 'layout.html'), 'utf8');
/** Course-level pages (map, paths, start, reference, labs, progress) share one stylesheet; lessons never load it. */
const pageCss = `<link rel="stylesheet" href="${BASE}assets/pages.css">\n`;
const pages = []; // { path, html }

function page({ path, title, description, main, bodyClass = '', strip = '', head = '', noindex = false }) {
  const canonical = ORIGIN + path;
  let html = LAYOUT
    .replace(/\{\{(\w+)\}\}/g, (all, k) => ({
      // <title>, og:title and the description are plain text: a code span loses its backticks (Phase 5: audit-tool).
      title: escapeHtml(titleText(title)),
      description: escapeHtml(titleText(description || cfg.blurb)),
      canonical: escapeHtml(canonical),
      bodyClass: escapeHtml(bodyClass),
      base: BASE,
      strip,
      head,
      main,
      year: String(cfg.year),
      publisher: escapeHtml(cfg.publisher),
      contact: escapeHtml(cfg.contact),
      courseTitle: escapeHtml(cfg.title),
      short: escapeHtml(cfg.short),
      repo: escapeHtml(cfg.repo || ''),
    }[k] ?? all))
    .replace(/(<nav class="nav"[^>]*>)([\s\S]*?)(<\/nav>)/, (all, open, links, close) => open + links.replace(`<a href="${path}">`, `<a href="${path}" aria-current="page">`) + close);
  // A page served for every unknown URL (404) has no canonical address and is not indexed (Phase 5: a soft 404).
  if (noindex) html = html.replace(/<link rel="canonical"[^>]*>\n/, '<meta name="robots" content="noindex">\n').replace(/<meta property="og:url"[^>]*>\n/, '');
  pages.push({ path, html });
}

const fmtMinutes = (m) => {
  if (m < 60) return `${m} min`;
  const h = Math.floor(m / 60), r = m % 60;
  return r ? `${h} h ${r} min` : `${h} h`;
};
const about = (m) => (m < 90 ? fmtMinutes(m) : `about ${Math.round(m / 30) / 2} h`.replace('.5 h', '½ h'));
const labName = (id) => LABS.get(id)?.name || id;

/* ------------------------------------------------------------------ */
/* Labs                                                                */
/* ------------------------------------------------------------------ */

const dataFiles = new Map(); // dist path under assets/ -> JSON string
const LAB_NOTE = 'This is a teaching view. Real checking happens with Lean on your machine.';

function labFrame(id, n, srcPath, cap, capHtml, stat, text, opts = {}) {
  const lab = LABS.get(id);
  const mod = existsSync(join(SITE, 'assets', 'labs', `${id}.js`)) ? ` data-module="${BASE}assets/labs/${id}.js"` : '';
  return `<figure class="lab lab-h-${lab.height}" id="${n}" data-lab="${escapeHtml(id)}" data-tier="${escapeHtml(lab.tier)}" data-src="${escapeHtml(BASE + srcPath)}"${mod} aria-labelledby="${n}-cap">` +
    `<figcaption id="${n}-cap"><span class="lbl">Lab · ${escapeHtml(labName(id))}</span><span class="cap"><strong>What you’re looking at:</strong> ${capHtml}</span></figcaption>` +
    `${opts.intro || ''}<div class="lab-stage"><div class="lab-static" tabindex="0" role="region" aria-label="${escapeHtml(labName(id))}, static view">${stat}</div></div>` +
    `<p class="lab-status" role="status" aria-live="polite"></p>` +
    `<p class="lab-note">${LAB_NOTE}</p>${text}</figure>`;
}

function theaterData(spec, where) {
  // model=<key>#<decl> opens the lab on one declaration of the file (open-22-02-requests §4).
  const sd = statesDecl(spec, where);
  if (!sd) return null;
  const { st, decl: d, key } = sd;
  const srcPath = leanSourcePath(key);
  if (!srcPath) report.error(where.file, where.line, `no Lean source for states key ${key} (chapters/${key}.lean)`);
  const source = srcPath ? readRepo(srcPath).replace(/\r\n?/g, '\n') : '';
  return { st, d, srcPath, source, hide: guardedLines(source), drop: headerLines(source) };
}

/**
 * A step written inside another step on one line (`case mp => exact h`: the `exact` inside the
 * `case`), with no anchor, label, message or failure of its own: the outer step already shows it.
 */
function foldedInner(s, steps) {
  const r = s.range;
  if (!r || s.anchor || s.failed || (Array.isArray(s.messages) ? s.messages.length : s.messages)) return false;
  return steps.some((o) => o !== s && o.range && (o.decl || '') === (s.decl || '') && o.range[0] === r[0] && o.range[2] === r[2] &&
    (o.range[1] < r[1] || (o.range[1] === r[1] && o.range[3] > r[3])) && o.range[3] >= r[3]);
}

/**
 * The file's header lines (SPDX, copyright and `-- @…` course markers) that Proof Theater's source
 * pane leaves out; the module docstring stays (DECISIONS/open-00-requests §21).
 */
function headerLines(src) {
  const drop = new Set();
  const lines = src.split('\n');
  for (let k = 0; k < lines.length; k++) {
    if (/^--\s*(SPDX-License-Identifier:|Copyright\b|@)/.test(lines[k])) drop.add(k + 1);
    else if (!lines[k].trim() && drop.has(k)) drop.add(k + 1);
    else break;
  }
  return drop;
}

/**
 * labs/models/proof-theater/<key>.json: an optional plain-English gloss per anchor, shown under the
 * state after that step (DECISIONS/open-00-requests §1). A gloss is prose: never a hand-typed state.
 */
function theaterGlosses(key, st, where) {
  const p = join(ROOT, 'labs', 'models', 'proof-theater', `${key}.json`);
  if (!existsSync(p)) return {};
  const f = rel(p);
  let j;
  try { j = readJson(p); } catch { report.error(f, 0, 'not valid JSON'); return {}; }
  if (j.v !== 1 || !j.glosses || typeof j.glosses !== 'object' || Array.isArray(j.glosses)) { report.error(f, 0, 'a Proof Theater model is { "v": 1, "glosses": { "<anchor>": "<text>" } }'); return {}; }
  const anchors = new Set(st.decls.flatMap((d) => d.steps.map((s) => s.anchor)).filter(Boolean));
  const out = {};
  for (const [a, t] of Object.entries(j.glosses)) {
    if (!anchors.has(a)) { report.error(f, 0, `gloss for anchor "${a}", which generated/states/${key}.json does not have`); continue; }
    if (typeof t !== 'string' || !t.trim()) { report.error(f, 0, `gloss for "${a}" is not a sentence`); continue; }
    if (/⊢/.test(t)) { report.error(f, 0, `gloss for "${a}" contains ⊢; a gloss is prose, and states come from Lean (§9.7)`); continue; }
    const r = new lint.Report();
    lint.lintProse(f, t, 1, r);
    r.errors.forEach((e) => report.error(f, 0, `gloss for "${a}": ${e.msg}`));
    out[a] = t.trim();
  }
  void where;
  return out;
}

/**
 * Lines of `#guard_msgs` pins (the expected-message doc comment, the `#guard_msgs in` line and the
 * command it guards), which Proof Theater's source pane leaves out: a pinned axiom list or
 * message would answer the prediction the lab asks for (DECISIONS/open-05-lab-source-docstrings).
 */
function guardedLines(src) {
  const lines = src.split('\n');
  const hide = new Set();
  lines.forEach((l, k) => {
    if (!/^\s*#guard_msgs\b/.test(l)) return;
    let a = k;
    // The expected messages sit in the doc comment directly above.
    if (k > 0 && /-\/\s*$/.test(lines[k - 1])) { a = k - 1; while (a > 0 && !/^\s*\/--/.test(lines[a])) a--; }
    let b = k;
    if (/\bin\s*$/.test(l)) { b = k + 1; while (b + 1 < lines.length && lines[b + 1].trim() && /^\s/.test(lines[b + 1])) b++; }
    for (let n = a; n <= b; n++) hide.add(n + 1);
  });
  return hide;
}

/**
 * A generated Goal Tree in both layouts: layered for wide screens, indented for phones (CSS picks
 * one at 760 px). `dead` is "key@anchor[,key@anchor]": wrong choices grafted as dead ends.
 */
function treeFigure(key, deadSpec, where, id) {
  const t0 = statesDecl(key, where);
  if (!t0) return null;
  const dead = [];
  for (const d of String(deadSpec || '').split(/[\s,]+/).filter(Boolean)) {
    const m = /^(.+)@([A-Za-z][\w-]*)$/.exec(d);
    if (!m) { report.error(where.file, where.line, `:::tree dead=${d}: write dead=<key>@<anchor> or <key>#<decl>@<anchor>`); continue; }
    const ds = statesDecl(m[1], where);
    // Without #decl the anchor is looked up in every declaration of the file.
    if (ds) dead.push({ decl: m[1].includes('#') ? ds.decl : (ds.st.decls.find((x) => x.steps.some((s) => s.anchor === m[2])) || ds.decl), anchor: m[2] });
  }
  const wide = goalTreeSvg(t0.decl, { id, dead });
  const narrow = goalTreeSvg(t0.decl, { id: `${id}n`, dead, layout: 'indented' });
  wide.problems.forEach((x) => report.error(where.file, where.line, `:::tree ${key}: ${x}`));
  const hasDelta = /class="fig-delta"/.test(wide.svg);
  return { art: `<div class="fig-art tree-art" tabindex="0" role="group" aria-label="Goal tree; scrolls sideways if it is wider than the screen"><div class="tree-wide">${wide.svg}</div><div class="tree-narrow">${narrow.svg}</div></div>`, text: wide.text, dead: dead.length > 0, hasDelta, model: wide };
}

/** generated/deps/<key>.json, checked (Blueprint Viewer and :::deps). */
function loadDeps(key, where) {
  const p = join(ROOT, 'generated', 'deps', `${key}.json`);
  if (!existsSync(p)) { report.error(where.file, where.line, `no blueprint data generated/deps/${key}.json (./prove dev labs writes it from labs/models/blueprint-viewer/${key}.json)`); return null; }
  let d;
  try { d = readJson(p); } catch { report.error(rel(p), 0, 'not valid JSON'); return null; }
  const probs = checkDepsData(d);
  probs.forEach((x) => report.error(rel(p), 0, x));
  return probs.length ? null : d;
}

/**
 * One stage of a blueprint as layers of node cards, the main theorem on top and the leaves at the
 * bottom: each card has its status as a word and a glyph, what it uses, what a blocked node waits
 * for, and its statement in a fold (the `:::deps` directive and the Blueprint Viewer's static view).
 */
function depsStageHtml(d, k) {
  const st = d.stages[k];
  const { uses } = bpLinks(st);
  const names = (xs) => xs.map((x) => `<code>${escapeHtml(bpShort(x))}</code>`).join(', ');
  const node = (n) => {
    const s = BP_STATUS[n.status];
    const u = [...uses.get(n.name)];
    const waits = n.status === 'blocked' ? bpBlockedBy(st, n.name) : [];
    return `<li class="bp-node st-${n.status}" data-name="${escapeHtml(n.name)}"><p class="bp-n"><span class="bp-st"><span class="g" aria-hidden="true">${s.glyph}</span> ${s.word}</span> <code class="bp-name" title="${escapeHtml(n.name)}">${escapeHtml(bpShort(n.name))}</code></p>` +
      (u.length ? `<p class="bp-uses">uses ${names(u)}</p>` : '') +
      (waits.length ? `<p class="bp-waits">waits for the sorry in ${names(waits)}</p>` : '') +
      `<details class="bp-stmt"><summary>Statement</summary><pre tabindex="0"><code>${codeGlyphs(n.statement)}</code></pre></details></li>`;
  };
  const rows = bpLayers(st).map((row) => `<li class="bp-layer"><ul class="bp-row">${row.map(node).join('')}</ul></li>`).join('');
  return `<div class="bp-stage" data-stage="${k}"><p class="bp-h"><span class="lbl">Stage ${k + 1} of ${d.stages.length}</span> <code class="path">${escapeHtml(st.file)}</code> ` +
    `<span class="badge">${st.sorry} written <code>sorry</code></span> <span class="badge">${st.blocked} blocked</span></p><ol class="bp-layers" aria-label="Declarations, the ones that use others first">${rows}</ol></div>`;
}

/** A Name Forge record as a table row: the name, its kind and its type as Lean prints it. */
function nameRow(r) {
  const dep = r.deprecated ? ` <span class="muted small">deprecated${r.deprecated !== 'yes' ? `; the library points to <code>${escapeHtml(r.deprecated)}</code>` : ''}</span>` : '';
  return `<tr><td><code>${escapeHtml(r.name)}</code>${dep}</td><td>${escapeHtml(r.kind)}</td><td><code class="nf-type">${codeGlyphs(r.type)}</code></td></tr>`;
}
const nameTable = (rs) => `<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Mathlib names"><table class="nf-table"><thead><tr><th scope="col">Name</th><th scope="col">Kind</th><th scope="col">Type</th></tr></thead><tbody>${rs.map(nameRow).join('')}</tbody></table></div>`;

/**
 * The Quantifier Game's ε–N mode (DECISIONS/open-35-engine-and-site §1): each fixture's claim is a
 * theorem of a committed course file, checked here by name and by the sign of the statement (a false
 * claim is a ¬ theorem); the engine elaborates the file. The static view lists the first terms and
 * keeps the verdict behind a fold.
 */
function epsLab(data, p, model, o) {
  const { problems, fixtures } = checkEpsModel(data);
  problems.forEach((x) => report.error(rel(p), 0, x));
  for (const { f } of fixtures) {
    lint.lintProse(rel(p), [f.note, f.feedback].filter(Boolean).join('\n\n'), 1, report);
    const [file, thm] = String(f.proof).split('#');
    if (!exists(file)) { report.error(rel(p), 0, `fixture ${f.id}: proof file ${file} is not in the repository`); continue; }
    const src = readRepo(file);
    const short = thm.split('.').pop();
    const at = new RegExp(`^(?:private\\s+)?theorem\\s+${short.replace(/[.']/g, (c) => `\\${c}`)}\\b([\\s\\S]*?):=`, 'm').exec(src);
    if (!at) { report.error(rel(p), 0, `fixture ${f.id}: ${file} has no theorem ${short}`); continue; }
    const negated = /:\s*¬/.test(at[1]);
    if (negated !== (String(f.claim) === 'false')) report.error(rel(p), 0, `fixture ${f.id}: claim is ${f.claim}, but theorem ${short} ${negated ? 'is a ¬ statement' : 'is not a ¬ statement'}`);
  }
  if (problems.length) return '';
  const target = `assets/data/quantifier-game/${model}.json`;
  dataFiles.set(target, JSON.stringify(data));
  const stat = fixtures.map(({ f, ast }) => `<div class="qg-static"><p class="qg-stmt"><span class="lbl">Claim</span> <code>${codeGlyphs(`a(n) = ${f.seq} tends to ${f.limit}`)}</code></p>` +
    `<p class="muted small">${[0, 1, 2, 3].map((k) => `a(${k}) = ${escapeHtml(showRat(evalSeq(ast, k)))}`).join(', ')}.${f.note ? ` ${renderInline(f.note, { file: rel(p) })}` : ''}</p>` +
    `<details class="lab-text"><summary>Is it true? (open after you predict)</summary><p><span class="lbl">The claim</span> is ${String(f.claim) === 'true' ? 'true: every ε has an N that works' : 'false: some ε defeats every N'}.</p>` +
    `${f.feedback ? `<p class="qg-fb">${renderInline(f.feedback, { file: rel(p) })}</p>` : ''}<p class="muted small">Lean proves it: <code>${escapeHtml(String(f.proof).split('#')[1])}</code> in <code class="path">${escapeHtml(String(f.proof).split('#')[0])}</code>.</p></details></div>`).join('');
  const text = '<p class="muted small lab-nojs">The course names a tolerance ε, you answer with N, and the course looks for an n ≥ N that is ε or more away from the limit. With JavaScript you play the N side against the course.</p>';
  return labFrame(o.id, o.n, target, o.cap, o.capHtml, stat, text, { intro: o.intro });
}

function renderLab(L, id, kv, line, bodyHtml, labN) {
  const where = { file: L.file, line };
  const lab = LABS.get(id);
  if (!lab) { report.error(L.file, line, `unknown lab "${id}"`); return ''; }
  if (lab.phase > 0) { report.error(L.file, line, `lab "${id}" is not built yet (it lands in a later phase, §16.1)`); return ''; }
  const model = kv.model;
  if (!model) { report.error(L.file, line, ':::lab needs model=<key>'); return ''; }
  const cap = kv.caption || '';
  const capHtml = renderInline(cap.replace(/^What you['’]re looking at:\s*/, ''), { file: L.file, error: (m) => report.error(L.file, line, m) }, line);
  const n = labN;
  const intro = bodyHtml ? `<div class="lab-intro">${bodyHtml}</div>` : '';
  if (id === 'proof-theater') {
    const t = theaterData(model, where);
    if (!t) return '';
    const key = model.split('#')[0];
    const glosses = theaterGlosses(key, t.st, where);
    // An inner step on the same line as the step that holds it (`case mp => exact h`) folds into
    // it, so the theater never shows an effect before its cause (open-site-fixer §20).
    const keep = (steps) => steps.filter((s) => !foldedInner(s, steps));
    const data = { v: 1, key, file: t.st.raw.file || key, decl: t.d.decl, toolchain: t.st.raw.toolchain || null, source: stripLabels(t.source).text, steps: keep(t.st.raw.steps), glosses };
    // Long goals (§10.4): with `#<decl>` only the declaration the lab opens on, else every declaration
    // the menu offers; one warning per lab that lists its steps (open-22-time-and-long-goals §3).
    const shownDecls = model.includes('#') ? [t.d] : t.st.decls;
    const longSteps = [...new Set(shownDecls.flatMap((d) => d.steps).filter((s) => [...s.before, ...s.after].some((g) => g.text.split('\n').length > 12)).map((s) => s.n))];
    if (longSteps.length && !longGoalAllowed(L, line)) report.warn(L.file, line, `${longSteps.length === 1 ? 'step' : 'steps'} ${longSteps.join(', ')} of ${model} ${longSteps.length === 1 ? 'shows a goal' : 'show goals'} longer than 12 lines; choose a more readable anchor (§10.4)`);
    const target = `assets/data/proof-theater/${model.replace('#', '.')}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const note = t.hide.size ? '<p class="muted small">Lines that pin Lean’s messages with <code>#guard_msgs</code> are left out here; they are in the file.</p>' : '';
    // Every declaration's steps, each list headed by its name (DECISIONS/open-11-engine-requests §2).
    const many = t.st.decls.length > 1;
    const stat = `<div class="pt-static"><div class="pt-srcwrap"><p class="lbl">Source <code class="path">${escapeHtml(t.srcPath || key)}</code></p>${sourceHtml(t.source, 1, { hide: t.hide, drop: t.drop, hideNote: '-- a #guard_msgs check, left out here' })}${note}</div>` +
      `<div class="pt-decls">${t.st.decls.map((d) => stepsHtml({ ...d, steps: keep(d.steps) }, { glosses, theorem: true, heading: many })).join('')}</div></div>`;
    const text = '<details class="lab-text pt-open"><summary>Open your own proof</summary><p>Run <code>./prove goals &lt;file&gt; --json</code>, then choose <code>.prove-out/proof-states.json</code> here. The file is read in your browser and never uploaded. This needs JavaScript.</p></details>';
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'name-forge') {
    // Tier A: names and types read from the pinned library by `./prove dev names` (tools/ARCHITECTURE.md).
    const p = join(ROOT, 'generated', 'names', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab data generated/names/${model}.json (./prove dev names ${model} writes it from labs/models/name-forge/${model}.json)`); return ''; }
    const data = readJson(p);
    const probs = checkNamesData(data);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    const target = `assets/data/name-forge/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    // One statement per distinct type: two names for one statement (add_sq, add_pow_two) are one puzzle.
    const types = [...new Set(data.names.map((r) => r.type))];
    const stat = `<div class="nf-static"><p class="lbl">Statements to name</p><ol class="nf-targets">${types.map((t) => `<li><pre tabindex="0"><code>${codeGlyphs(t)}</code></pre></li>`).join('')}</ol>` +
      `<details class="lab-text"><summary>Their names in the pinned Mathlib (open after you guess)</summary>${nameTable(data.names)}</details>` +
      data.prefixes.map((f) => `<details class="lab-text"><summary>Every name that starts with <code>${escapeHtml(f.prefix)}</code> (${f.names.length})</summary>${nameTable(f.names)}</details>`).join('') + '</div>';
    const text = `<p class="muted small lab-nojs">Read from Mathlib ${escapeHtml(String(data.mathlib || '').slice(0, 10))} by <code>./prove dev names</code>. In your editor, <code>#check</code> answers for any name.</p>`;
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'blueprint-viewer') {
    // Tier A: each stage's declarations, statuses and uses, from `./prove dev labs` (generated/deps).
    const data = loadDeps(model, where);
    if (!data) return '';
    const target = `assets/data/blueprint-viewer/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = `<div class="bp-static"><p class="bp-title">${glyphs(data.title)}</p>${data.stages.map((_, k) => depsStageHtml(data, k)).join('')}</div>`;
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  if (id === 'tactic-predictor') {
    const p = join(ROOT, 'generated', 'labs', 'tactic-predictor', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab data generated/labs/tactic-predictor/${model}.json`); return ''; }
    const data = readJson(p);
    const probs = checkPredictor(data);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    deadEnds(data, model);
    const target = `assets/data/tactic-predictor/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = data.anchors.map((a) => `<div class="tp-static"><p class="tp-at"><span class="lbl">At ${escapeHtml(a.anchor)}</span> ${a.prompt ? glyphs(a.prompt) : ''}</p>${goalsHtml(a.before, { label: 'Goal' })}` +
      `<details class="lab-text"><summary>Every recorded outcome (open after you predict)</summary><div class="table-wrap" tabindex="0" role="region" aria-label="Table: Every recorded outcome"><table class="tp-table"><thead><tr><th scope="col">Tactic</th><th scope="col">What Lean did</th></tr></thead><tbody>` +
      a.candidates.map((c) => `<tr><td><code>${highlightLean(c.tactic)}</code></td><td>${outcomeHtml(c)}</td></tr>`).join('') + `</tbody></table></div></details></div>`).join('');
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  if (id === 'truth-table') {
    const p = join(ROOT, 'labs', 'models', 'truth-table', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab model labs/models/truth-table/${model}.json`); return ''; }
    const data = readJson(p);
    const { problems, tables } = checkTruthModel(data);
    problems.forEach((x) => report.error(rel(p), 0, x));
    if (problems.length) return '';
    const target = `assets/data/truth-table/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = tables.map(({ f, t, parsed }) => `<div class="tt-static"><p class="tt-f">${f.label ? `<span class="lbl">${glyphs(f.label)}</span> ` : ''}<code>${codeGlyphs(showProp(parsed.ast))}</code></p>` +
      `<details class="lab-text"><summary>The truth table (open after you predict)</summary>${truthTableHtml(t, parsed, data.skin)}<p class="muted small">Lean checks the verdict with <code>${codeGlyphs(toLean(parsed, t.verdict))}</code>.</p></details></div>`).join('');
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  if (id === 'quantifier-game') {
    // Tier B: hand-written statements over Fin k; CI decides each one in Lean (site/tools/quantifier-game-lean.mjs).
    const p = join(ROOT, 'labs', 'models', 'quantifier-game', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab model labs/models/quantifier-game/${model}.json`); return ''; }
    const data = readJson(p);
    if (data.mode === 'eps-n') return epsLab(data, p, model, { id, n, cap, capHtml, intro });
    const { problems, statements } = checkQuantModel(data);
    problems.forEach((x) => report.error(rel(p), 0, x));
    for (const st of data.statements || []) lint.lintProse(rel(p), [st.note, st.feedback].filter(Boolean).join('\n\n'), 1, report);
    if (problems.length) return '';
    const target = `assets/data/quantifier-game/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = statements.map(({ st, ast, truth }) => `<div class="qg-static"><p class="qg-stmt"><span class="lbl">Statement</span> <code>${codeGlyphs(showStatement(st, ast))}</code></p>` +
      `<p class="muted small">${st.quantifiers.map((q) => `${escapeHtml(q.var)} ranges over 0 to ${q.k - 1}`).join('; ')}.${st.note ? ` ${renderInline(st.note, { file: rel(p) })}` : ''}</p>` +
      `<details class="lab-text"><summary>Is it true? (open after you predict)</summary><p><span class="lbl">The statement</span> is ${truth ? 'true: ∃ has an answer to every pick ∀ can make' : 'false: ∀ has a pick that ∃ cannot answer'}.</p>` +
      `${st.feedback ? `<p class="qg-fb">${renderInline(st.feedback, { file: rel(p) })}</p>` : ''}` +
      `<p class="muted small">Lean checks it with <code>${codeGlyphs(quantLean(st, ast).example)}</code>.</p></details></div>`).join('');
    const text = '<p class="muted small lab-nojs">∀ picks, ∃ answers, in the order the statement names them. ∃ wins when the body holds for the values picked. With JavaScript you play one side against the course.</p>';
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'goal-tree') {
    // Tier A: the same generated states as Proof Theater, drawn as a tree that grows step by step.
    const t = treeFigure(model, kv.dead, where, `${n}-t`);
    if (!t) return '';
    const d = statesDecl(model, where).decl;
    const first = (x) => String(x || '').split('\n')[0];
    const data = {
      v: 1, key: model, decl: d.decl, dead: kv.dead || null,
      // predict=on starts the lab in Predict mode, for a lesson that asks for a prediction (08-03).
      ...(kv.predict === 'on' ? { predict: true } : {}),
      // fold: an inner step on the line of the step that holds it (`case leaf => rfl`, the rewrites of
      // one `rw [...]`); the lab steps over it with its outer step, as Proof Theater does (Phase 5).
      steps: d.steps.map((s, k) => ({ n: k + 1, tactic: s.tactic, label: s.label, line: s.range ? s.range[0] : null, on: s.before[0]?.mvar || null, failed: s.failed, messages: s.messages, ...(foldedInner(s, d.steps) ? { fold: true } : {}) })),
      nodes: t.model.nodes.map((x) => ({
        id: x.id, text: x.goal.text, born: x.born, closedAt: x.closedAt, closedBy: x.closedBy ? first(x.closedBy.tactic) : null, failedBy: x.failedBy ? first(x.failedBy) : null,
        sorry: x.sorry, dead: x.dead, failsHere: !!x.failsHere, delta: deltaText(x.delta), via: x.via ? { tactic: first(x.via.tactic), label: x.via.label } : null,
      })),
    };
    if (kv.predict && kv.predict !== 'on') report.error(L.file, line, `:::lab goal-tree takes predict=on or no predict (got "${kv.predict}")`);
    const target = `assets/data/goal-tree/${model.replace('#', '.')}${kv.dead ? `.${kv.dead.replace(/[^\w.-]+/g, '_')}` : ''}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = `<div class="gt-static">${t.art}<details class="lab-text"><summary>Text view of the tree</summary>${t.text}</details></div>`;
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  if (id === 'evaluation-stepper') {
    // Tier B: author-written frames; CI proves each consecutive pair equal by rfl (site/tools/evaluation-stepper-lean.mjs).
    const p = join(ROOT, 'labs', 'models', 'evaluation-stepper', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab model labs/models/evaluation-stepper/${model}.json`); return ''; }
    const data = readJson(p);
    const srcOk = typeof data.source === 'string' && exists(data.source);
    const probs = checkStepperModel(data, srcOk ? { source: readRepo(data.source) } : {});
    if (!srcOk) probs.push(`source ${data.source} is not a file in the repository`);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    const src = stripLabels(readRepo(data.source)).text;
    const defs = data.defs.map((d2) => defBlock(src, d2).replace(/\s+$/, '')).join('\n\n');
    const traces = data.traces.map((t) => {
      const stuck = t.stuck ? { ...t.stuck, text: readOutput(t.stuck.out, where) } : null;
      if (stuck && stuck.text !== null && !/\berror\b/.test(stuck.text)) report.error(rel(p), 0, `trace ${t.id}: generated/out/${t.stuck.out}.txt has no error; a stuck trace shows Lean's real failure`);
      return { ...t, stuck };
    });
    const out = { v: 1, key: model, source: data.source, defs, traces };
    const target = `assets/data/evaluation-stepper/${model}.json`;
    dataFiles.set(target, JSON.stringify(out));
    const defsHtml = `<div class="es-defs"><p class="lbl">The definitions <code class="path">${escapeHtml(data.source)}</code></p><pre tabindex="0"><code>${highlightLabelled(defs).html}</code></pre></div>`;
    const stat = defsHtml + traces.map((t) => `<div class="es-static"><p class="es-title"><span class="lbl">Trace</span> ${glyphs(t.title)}${t.binders ? ` <code>${codeGlyphs(t.binders)}</code>` : ''}</p>` +
      `<ol class="es-frames">${t.frames.map((f, k) => `<li class="es-frame">${k && f.why ? `<p class="es-why"><span class="g" aria-hidden="true">↓</span> ${glyphs(f.why)}</p>` : ''}<code class="es-expr">${highlightLean(f.expr)}</code></li>`).join('')}</ol>` +
      `${t.stuck ? `<div class="es-stuck"><p class="es-why"><span class="g" aria-hidden="true">✗</span> Stuck: ${glyphs(t.stuck.why)}</p>${t.stuck.text !== null ? outBlock(t.stuck.text, t.stuck.out, `Lean on ${t.stuck.claim}`) : ''}</div>` : ''}</div>`).join('');
    const text = '<p class="muted small">Each step is one unfolding or one computation. CI checks every pair of neighbouring frames with <code>rfl</code>, so no frame here is a guess.</p>';
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'mutation-arena') {
    // Tier A: which candidate statements kill which mutants, decided by Lean in `./prove dev labs`.
    const p = join(ROOT, 'generated', 'labs', 'mutation-arena', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab data generated/labs/mutation-arena/${model}.json (run ./prove dev labs)`); return ''; }
    const data = readJson(p);
    const probs = checkArena(data);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    const target = `assets/data/mutation-arena/${model}.json`;
    // Only the changed part of a systematic mutant, with a little context (open-12-requests §11).
    for (const m of data.mutants) if (m.kind !== 'hand') m.change = changedPart(m.before, m.after);
    dataFiles.set(target, JSON.stringify(data));
    const code = (t) => `<pre tabindex="0"><code>${highlightLean(t)}</code></pre>`;
    const stat = `<div class="ma-static"><details class="lab-text ma-impl" open><summary>The implementation <code class="path">${escapeHtml(data.source)}</code></summary>${code(data.implText)}</details>` +
      `<p class="lbl">Candidate statements</p><ol class="ma-stmts">${data.statements.map((st) => `<li><p>${st.label ? `${glyphs(st.label)}: ` : ''}<code>${escapeHtml(st.name)}</code></p>${code(st.text)}</li>`).join('')}</ol>` +
      `<p class="lbl">Wrong versions (mutants)</p><ol class="ma-muts">${data.mutants.map((m) => `<li><span class="lid">${m.id}</span> ${arenaMutantHtml(m)}</li>`).join('')}</ol>` +
      `<details class="lab-text"><summary>Which statement rejects which mutant (open after you predict)</summary>${arenaTableHtml(data)}</details></div>`;
    const text = `<p class="muted small">Lean decided every cell${data.inputs ? ` over <code>${escapeHtml(data.inputs)}</code>` : ''}. A mutant no statement rejects is either a wrong version the statements miss or a change that computes the same function on these inputs.</p>`;
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'plausible-proof') {
    // Tier A: the fixture's lines, the tool verdicts and the tag, written by the engine.
    const p = join(ROOT, 'generated', 'labs', 'plausible-proof', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab data generated/labs/plausible-proof/${model}.json`); return ''; }
    const data = readJson(p);
    const probs = checkPlausible(data, cfg.ai_tags);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    const target = `assets/data/plausible-proof/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const suspect = new Set(data.suspect.flatMap((x) => x.lines));
    const code = data.lines.map((l) => `<span class="ln" data-line="${l.n}">${highlightLean(l.text) || ' '}</span>`).join('\n');
    const stat = `<div class="pp-static"><p class="pp-claim"><span class="lbl">The claim</span> ${renderInline(data.claim, { file: rel(p) })}</p>` +
      `<p class="muted small"><code class="path">${escapeHtml(data.file || '')}</code></p><pre class="pt-src pp-src" tabindex="0"><code>${code}</code></pre>` +
      `<details class="lab-text"><summary>The tool verdicts and the tag (open after you judge)</summary>${verdictsHtml(data, suspect)}</details></div>`;
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  report.error(L.file, line, `lab "${id}" has no renderer yet`);
  return '';
}

/** The part of a one-line change that differs, widened to whole words, with … where text is cut. */
function changedPart(before, after) {
  const b = String(before).trim(), a = String(after).trim();
  let i = 0;
  while (i < b.length && i < a.length && b[i] === a[i]) i++;
  let j = 0;
  while (j < b.length - i && j < a.length - i && b[b.length - 1 - j] === a[a.length - 1 - j]) j++;
  const ctx = 14;
  let from = Math.max(0, i - ctx);
  while (from > 0 && /\S/.test(b[from - 1])) from--;
  const cut = (t, end) => { let e = Math.min(t.length, end + ctx); while (e < t.length && /\S/.test(t[e])) e++; return e; };
  const eb = cut(b, b.length - j), ea = cut(a, a.length - j);
  const wrap = (t, e) => `${from > 0 ? '… ' : ''}${t.slice(from, e).trim()}${e < t.length ? ' …' : ''}`;
  return { before: wrap(b, eb), after: wrap(a, ea) };
}

/** Mutation Arena: one mutant as a one-line change or its WHAT.md line, and the kill table. */
function arenaMutantHtml(m) {
  const c = m.kind === 'hand' ? null : m.change || { before: String(m.before).trim(), after: String(m.after).trim() };
  return m.kind === 'hand' ? `<span class="ma-what">${glyphs(m.what)}</span> <span class="muted small">(hand-written)</span>`
    : `<span class="ma-diff">line ${m.line}: <code class="ma-before">${highlightLean(c.before)}</code> <span aria-hidden="true">→</span><span class="vh"> becomes </span> <code class="ma-after">${highlightLean(c.after)}</code></span>`;
}
function arenaTableHtml(data) {
  const cell = (k) => `<td class="${k ? 'ma-k' : 'ma-s'}"><span class="g" aria-hidden="true">${k ? '✗' : '·'}</span> ${k ? 'rejects' : 'accepts'}</td>`;
  return `<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Mutants and statements"><table class="ma-table"><thead><tr><th scope="col">Mutant</th>${data.statements.map((st) => `<th scope="col"><code>${escapeHtml(st.name)}</code></th>`).join('')}</tr></thead><tbody>` +
    data.mutants.map((m) => `<tr><th scope="row">${m.id}</th>${data.statements.map((st) => cell(m.killedBy.includes(st.name))).join('')}</tr>`).join('') + '</tbody></table></div>';
}

/** Spot the Plausible Proof: what the tools said, the flagged lines and the tag (static view and reveal). */
function verdictsHtml(data, suspect) {
  const v = `<ul class="plain pp-verdicts">${data.verdicts.map((x) => `<li class="${x.flag ? 'flag' : 'clear'}"><p class="lbl"><span class="g" aria-hidden="true">${x.flag ? '✗' : '✓'}</span> ${escapeHtml(x.tool)} <span class="vh">${x.flag ? '(flags a problem)' : '(no problem found)'}</span></p><pre tabindex="0">${codeGlyphs(x.says)}</pre></li>`).join('')}</ul>`;
  const lines = data.suspect.length ? `<p class="lbl">Lines that carry the flaw</p><ul class="plain">${data.suspect.map((x) => `<li><span class="lid">line ${x.lines.join(', ')}</span> ${renderInline(x.why, {})}</li>`).join('')}</ul>` : '<p>No line carries a flaw: the proof is correct as stated.</p>';
  return `${v}${lines}<p class="pp-tag"><span class="lbl">Tag</span> <code>${escapeHtml(data.tag)}</code></p>`;
  void suspect;
}

const RESULT_WORD = { progress: ['→', 'progress'], closed: ['✓', 'closes the goal'], error: ['✗', 'error'], 'no-change': ['=', 'no change'], 'closed-with-sorry': ['!', 'closed with sorry: not a proof'], 'dead-end': ['↛', 'a dead end: Lean accepted it, and the goal is no closer'] };
function outcomeHtml(c) {
  const [g, w] = RESULT_WORD[c.result];
  return `<p class="tp-res r-${c.result}"><span class="g" aria-hidden="true">${g}</span> ${w}</p>${c.why ? `<p class="muted small">${glyphs(c.why)}</p>` : ''}${c.result === 'error' ? '' : goalsHtml(c.after, { label: 'Goals after' })}${messagesHtml(c.messages || [])}`;
}
/**
 * A dead end (DECISIONS/open-40-site-requests §1): Lean accepted the move and left goals, but none
 * is closer to being closed. That is the course's judgment, not Lean's, so it lives in the model
 * (`labs/models/tactic-predictor/<key>.json`, per anchor `dead_ends: { "<tactic>": "why" }`) and is
 * laid over the generated outcome here; the candidate must be one Lean recorded as progress.
 */
function deadEnds(data, model) {
  const mp = join(ROOT, 'labs', 'models', 'tactic-predictor', `${model}.json`);
  if (!existsSync(mp)) return;
  const m = readJson(mp);
  for (const ma of m.anchors || []) {
    const de = ma.dead_ends;
    if (de === undefined) continue;
    const a = data.anchors.find((x) => x.anchor === ma.anchor);
    if (!a || !de || typeof de !== 'object' || Array.isArray(de)) { report.error(rel(mp), 0, `anchor ${ma.anchor}: dead_ends is { "<candidate>": "why it is a dead end" }`); continue; }
    for (const [t, why] of Object.entries(de)) {
      const c = a.candidates.find((x) => x.tactic === t);
      if (!c) { report.error(rel(mp), 0, `anchor ${ma.anchor}: dead_ends names "${t}", which is not a candidate`); continue; }
      if (c.result !== 'progress') { report.error(rel(mp), 0, `anchor ${ma.anchor}: "${t}" is a dead end only if Lean accepted it and left goals; Lean recorded ${c.result}`); continue; }
      if (typeof why !== 'string' || !why.trim()) { report.error(rel(mp), 0, `anchor ${ma.anchor}: dead_ends "${t}" needs a sentence that says why`); continue; }
      lint.lintProse(rel(mp), why, 1, report);
      Object.assign(c, { result: 'dead-end', why });
    }
  }
}

function truthTableHtml(t, parsed, skin) {
  const head = (a) => (skin === 'sets' ? `x ∈ ${a}` : a);
  const cell = (v) => `<td class="tv-${v ? 't' : 'f'}"><span aria-hidden="true">${v ? 'T' : 'F'}</span><span class="vh">${v ? 'true' : 'false'}</span></td>`;
  return `<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Truth table"><table class="tt-table"><thead><tr>${t.atoms.map((a) => `<th scope="col">${escapeHtml(head(a))}</th>`).join('')}<th scope="col">${glyphs(showProp(parsed.ast))}</th></tr></thead><tbody>` +
    t.rows.map((r) => `<tr>${t.atoms.map((a) => cell(r.env[a])).join('')}${cell(r.value)}</tr>`).join('') + `</tbody></table></div>` +
    `<p class="tt-verdict"><span class="lbl">Verdict</span> ${t.verdict === 'tautology' ? 'true in every row' : t.verdict === 'contradiction' ? 'false in every row' : 'true in some rows, false in others'}</p>`;
}

/* ------------------------------------------------------------------ */
/* Lesson pages                                                        */
/* ------------------------------------------------------------------ */

/* Figures the build generates from the course data (§3.6 rule 5: never drawn by hand). */
const coreLessons = (ns) => ns.flatMap((n) => [...(chapters.find((c) => c.n === n)?.entries.values() || [])]).filter((l) => (!l.lane || l.lane === 'none') && l.experimental !== true);
const stepChapters = (path, k) => (PATHS.paths?.[path]?.steps || []).filter((x) => x.chapters)[k]?.chapters || [];
const capstonesOf = (path) => (PATHS.paths?.[path]?.steps || []).flatMap((x) => x.capstone ? [x.capstone] : x.capstone_choice || []);
function courseMapModel() {
  const groups = [];
  for (const c of chapters) {
    const label = hasPart(c) ? `Part ${c.part} · ${c.part_title || ''}` : groupLabel(c);
    let g = groups.find((x) => x.label === label);
    if (!g) groups.push((g = { label, chapters: [] }));
    // Experimental lessons are off every path and off the map's dot rows (§12.10, open-22-05 §2).
    g.chapters.push({ n: c.n, title: titleText(c.title), built: c.built, lessons: [...c.entries.values()].filter((l) => l.experimental !== true).map((l) => ({ id: l.id, title: titleText(l.title), essentials: ESSENTIALS.has(l.id), paths: pathsOf(l.id), written: lessonById.has(l.id) })) });
  }
  return { groups, paths: pathData().map((p) => p.name) };
}
/** Every chapter of a path's chapter steps from step k on (a branch is split by its checkpoint: 20-23, CP3-S, 24-26). */
const chaptersFrom = (path, k) => [...new Set((PATHS.paths?.[path]?.steps || []).filter((x) => x.chapters).slice(k).flatMap((x) => x.chapters))].sort();
function spineModel() {
  const range = (ns) => ({ first: ns[0], last: ns[ns.length - 1], chapters: ns.length, lessons: coreLessons(ns).length });
  const spine = stepChapters('software', 0);
  // Mastery: the union of both Mastery paths' chapter steps (40-45 and 40-46).
  const mastery = [...new Set([...chaptersFrom('mastery-software', 0), ...chaptersFrom('mastery-math', 0)])].sort();
  return {
    spine: range(spine),
    essentials: { lessons: ESSENTIALS.size, capstone: capstonesOf('essentials')[0] || 'Essentials' },
    // A branch is every chapter step after the spine, not only the one before its checkpoint (Phase 5: I39 said 20 to 23).
    branches: ['software', 'math'].map((p) => ({ title: String(PATHS.paths?.[p]?.title || p).replace(/^Core:\s*/, ''), ...range(chaptersFrom(p, 1)), capstones: capstonesOf(p) })),
    mastery: { ...range(mastery), capstones: [...new Set([...capstonesOf('mastery-software'), ...capstonesOf('mastery-math')])] },
  };
}
const GENERATED_FIGURES = {
  I38: (id, o = {}) => courseMapSvg(courseMapModel(), { id, links: !!o.home }).svg,
  I39: (id) => spineSvg(spineModel(), { id }).svg,
};

function renderFigure(L, fid, kv, where, figUses) {
  const reg = FIGURES.get(fid);
  if (!reg) { report.error(where.file, where.line, `figure ${fid} is not in any figures/figures.json register (§4.10)`); return ''; }
  const dir = join(ROOT, reg.folder, 'figures');
  const files = ls(dir).filter((f) => f.startsWith(`${fid}-`) && f.endsWith('.svg'));
  const gen = GENERATED_FIGURES[fid];
  if (gen && files.length) report.error(where.file, where.line, `figure ${fid} is generated by the build; remove the hand-drawn ${files[0]} (§3.6)`);
  if (gen) {
    figUses.count++;
    const svg = gen(`${fid.toLowerCase()}-${figUses.count}`, { home: !L });
    validateFigure(svg).forEach((x) => report.error(where.file, where.line, `generated figure ${fid}: ${x}`));
    figureWarnings(svg).forEach((x) => report.warn(where.file, where.line, `generated figure ${fid}: ${x}`));
    return figureShell(fid, svg, kv, reg, where, L ? { file: L.file } : { file: where.file }, ` fig-gen fig-${fid.toLowerCase()}`);
  }
  if (!files.length) { report.error(where.file, where.line, `figure ${fid} has no file ${reg.folder}/figures/${fid}-<slug>.svg`); return ''; }
  const frames = [];
  for (const f of files) {
    const svg = readFileSync(join(dir, f), 'utf8');
    const probs = validateFigure(svg);
    probs.forEach((x) => report.error(`${reg.folder}/figures/${f}`, 0, x));
    figureWarnings(svg).forEach((x) => report.warn(`${reg.folder}/figures/${f}`, 0, x));
    if (probs.length) return '';
    figUses.count++;
    frames.push(inlineFigure(svg, `${fid}-${figUses.count}`).svg);
  }
  const body = frames.length > 1
    ? `<ol class="fig-frames" data-frames="${frames.length}">${frames.map((s, k) => `<li class="fig-frame"><p class="lbl">Frame ${k + 1} of ${frames.length}</p>${s}</li>`).join('')}</ol>`
    : frames[0];
  return figureShell(fid, body, kv, reg, where, { file: L ? L.file : where.file }, tallClass(frames[0]));
}

function figureShell(fid, body, kv, reg, where, ctx, cls = '') {
  const cap = (kv.caption || '').replace(/^What you['’]re looking at:\s*/, '');
  const fctx = { file: ctx.file, error: (m) => report.error(ctx.file, where.line, m) };
  // The course map can show one path at a time (course.js adds the control).
  const filter = fid === 'I38' ? ` data-paths-list="${escapeHtml(JSON.stringify(pathData().map((p) => [p.name, p.title])))}"` : '';
  return `<figure class="figure${cls}" id="fig-${fid.toLowerCase()}"${filter}><div class="fig-art">${body}</div>` +
    `<figcaption><span class="lbl">Figure ${escapeHtml(fid)}</span> <strong>What you’re looking at:</strong> ${renderInline(cap, fctx, where.line)}` +
    `<span class="misread"><span class="lbl">Do not read this as</span> ${renderInline(kv.misread || reg.row.misread || '', fctx, where.line)}</span></figcaption></figure>`;
}

/** Lines a to b of a committed file, for a ```lean src=… lines=a-b``` excerpt (open-30-requests §16.2). */
function excerptLines(src, a, b, where) {
  if (!exists(src)) { report.error(where.file, where.line, `lean fence src= file not found: ${src}`); return null; }
  const lines = readRepo(src).replace(/\r\n?/g, '\n').split('\n');
  if (b > lines.length) { report.error(where.file, where.line, `lines=${a}-${b}: ${src} has ${lines.length} lines`); return null; }
  return lines.slice(a - 1, b).join('\n');
}

function renderDoc(md, file, line0, opts = {}) {
  let src = md.replace(/\r\n?/g, '\n');
  if (opts.dropTitle !== false) src = src.replace(/^((?:\s*<!--[\s\S]*?-->)*)\s*#\s+.*\n/, '$1\n');
  src = src.replace(/^#\s+/gm, '## ').replace(/!\[([^\]]*)\]\(([^)]*)\)/g, '$1');
  return render(src, {
    file, line0, link: resolveLink, highlight: highlightLean, base: BASE,
    excerpt: (src, a, b, line) => excerptLines(src, a, b, { file, line }),
    // A capstone document may show its own registered figures (open-capstone-stack-vm-requests §5).
    figure: opts.figures ? (fid, kv, o) => renderFigure(null, fid, kv, { file, line: o?.line }, opts.figures) : undefined,
    error: (m, l) => report.warn(file, l, m), warn: (m, l) => report.warn(file, l, m),
    lesson: (id) => (opts.lessonRef || lessonRef)(id),
    tactic: (name, o) => registryLink('tactic', name, { file, line: o?.line }, opts.lessonId),
    name: (c, o) => registryLink('name', c, { file, line: o?.line }, opts.lessonId),
    time: (n, lens, o) => (lens ? chapterTime(n, lens, { file, line: o?.line }) : checkpointTime(n, { file, line: o?.line })),
    fact: (k, f, o) => factValue(k, f, { file, line: o?.line }, o),
    output: (k, o) => renderOutput(k, { file, line: o?.line }, o?.expected, o?.lean),
    live: (k, decl, o) => liveHtml(k, decl, o, file),
    version: (w) => versionOf(w),
    idPrefix: opts.idPrefix || '',
    doc: !!opts.doc,
  });
}

/** {{lesson NN-LL}}: a built lesson links; a planned one (in a chapter.json, not built yet) is a plain span. */
function lessonRef(id) {
  const x = lessonById.get(id);
  if (x) return { href: x.href, title: x.title };
  const e = ENTRY.get(id);
  return e ? { href: null, title: String(e.title || id), planned: true } : null;
}

/** {{live key[#decl]}}: a link that opens the file (or one declaration) in the Lean playground (§10.6). */
function liveHtml(key, decl, o, file) {
  const p = leanSourcePath(key);
  if (!p) { report.error(file, o.line, `{{live ${key}}}: no file chapters/${key}.lean`); return ''; }
  const src = liveSource(stripLabels(readRepo(p)).text, decl);
  if (src === null) { report.error(file, o.line, `{{live ${key}#${decl}}}: no declaration ${decl} in ${p}`); return ''; }
  if (src.length > MAX_CODE) { report.error(file, o.line, `{{live ${key}}}: the source is over ${MAX_CODE} characters; link the raw file with #url= instead (§10.6)`); return ''; }
  if (decodeLiveLink(liveLink(src)).source !== src) report.error(file, o.line, `{{live ${key}}}: the link does not decode to its source (§10.6)`);
  const a = `<a class="ext live-a" href="${escapeHtml(liveLink(src))}" rel="noopener noreferrer">Open <code>${escapeHtml(decl || p.split('/').pop())}</code> in the Lean playground</a> <span class="live-cap muted">${escapeHtml(CAVEAT)}</span>`;
  return o.block ? `<p class="live">${a}</p>` : `<span class="live">${a}</span>`;
}

/**
 * The reference page's "how to ask for help" card (§10.1, DECISIONS/0006 #13): chapter 11's
 * minimal-working-example recipe, read from its CONCEPTS.md section so there is one source.
 */
function helpCard() {
  const c = chapters.find((x) => x.n === '11');
  const p = c && join(ROOT, c.folder, 'CONCEPTS.md');
  if (!p || !existsSync(p)) return '<p class="muted">Chapter 11 writes this card; it is not written yet.</p>';
  const text = readFileSync(p, 'utf8').replace(/\r\n?/g, '\n');
  const m = /^(#{2,3})\s+[^\n]*asking for help[^\n]*\n([\s\S]*?)(?=^#{2,3}\s|(?![\s\S]))/im.exec(text);
  if (!m) { report.warn(`${c.folder}/CONCEPTS.md`, 0, 'no section titled "… asking for help …" for the reference page\'s help card (§10.1)'); return '<p class="muted">Chapter 11 writes this card; it is not written yet.</p>'; }
  const line0 = text.slice(0, m.index).split('\n').length + 1;
  const links = ['11-03', '11-06'].filter((id) => lessonById.has(id)).map((id) => `<a href="${lessonById.get(id).href}"><span class="lid">${id}</span>${titleHtml(lessonById.get(id).title)}</a>`);
  return `<div class="help-card">${renderDoc(m[2], `${c.folder}/CONCEPTS.md`, line0, { dropTitle: false })}</div>` +
    `<p class="muted small">From chapter 11${links.length ? `: ${links.join(' and ')}` : ''}.</p>`;
}

/** The editor workbench card (00-05 and the reference page), from one source (DECISIONS/open-00-requests §4). */
function workbenchCard(lessonId) {
  const p = join(SITE, 'pages', 'workbench.md');
  const html = renderDoc(readFileSync(p, 'utf8'), 'site/pages/workbench.md', 1, { lessonId, lessonRef: (id) => lessonRef(id) || { href: null, title: '' } });
  return `<section class="workbench" aria-label="The editor workbench card"><p class="lbl">The editor workbench card</p>${html}</section>`;
}

function hintBody(ch, title) {
  const h = ch.hints.get(title);
  if (!h) return null;
  return renderDoc(h.lines.join('\n'), `${ch.folder}/HINTS.md`, h.line, { dropTitle: false });
}

/** A hint ladder under its label, or nothing when the ladder is empty (DECISIONS/open-00-requests §20). */
const hintsBlock = (ladderHtml) => (ladderHtml.trim() ? `<div class="hints"><p class="lbl">Hints</p>${ladderHtml}</div>` : '');

function hintLadder(ch, id, gate = false) {
  return [1, 2, 3, 4].map((k) => {
    const hb = hintBody(ch, `${id} hint ${k}`);
    if (!hb) { report.error(`${ch.folder}/HINTS.md`, 0, `missing "### ${id} hint ${k}" (four levels, §5.7)`); return ''; }
    const help = k >= 3 ? ` <span class="muted">(${k === 3 ? 'the first line or the key lemma' : 'where the full solution is'}; opening it marks a pass "passed with help")</span>` : '';
    return `<details class="hint" data-ex="${id}" data-level="${k}"><summary>Hint ${k}${help}</summary><div class="hint-body">${hb}</div></details>`;
  }).join('') + (gate ? '' : '');
}

const TIER_NAME = { 'warm-up': 'Warm-up', core: 'Core', stretch: 'Stretch', review: 'Review', mixed: 'Mixed', 'read-state': 'Read the proof state', gate: 'Gate', twin: 'Twin', ai: 'AI item', statement: 'Statement' };
const OFF_CLOCK = ['stretch', 'review', 'mixed', 'ai', 'read-state'];

function renderExercises(L, line) {
  const exs = L.ch.exercises.filter((e) => String(e.fm.lesson) === L.id);
  if (!exs.length) { report.warn(L.file, line, ':::exercises found no exercise READMEs for this lesson'); return ''; }
  const order = lint.TIERS;
  const card = (e) => {
    const body = e.body.replace(/\r\n?/g, '\n');
    const t = /^\s*#{1,4}\s+(.+)$/m.exec(body);
    const title = t ? t[1].trim() : e.id;
    const rest = t ? body.replace(t[0], '') : body;
    const html = renderDoc(rest.replace(/^#{1,3}\s/gm, '#### '), e.file, e.bodyLine, { dropTitle: false, idPrefix: `${e.id}-` });
    const lens = /m$/.test(e.id) ? 'math' : /-ex\d+$/.test(e.id) && exs.some((x) => x.id === `${e.id}m`) ? 'code' : '';
    return `<article class="ex" id="${e.id}" data-ex="${e.id}"${lens ? ` data-lens="${lens}"` : ''}>` +
      `<p class="ex-k"><span class="lid">${e.id}</span><span class="tier t-${escapeHtml(e.fm.tier)}">${escapeHtml(TIER_NAME[e.fm.tier] || e.fm.tier)}</span>${lens ? `<span class="tier">${lens === 'math' ? 'Math variant' : 'Code variant'}</span>` : ''}<span>${e.fm.minutes} min${OFF_CLOCK.includes(e.fm.tier) ? ' · mastery path' : ''}</span></p>` +
      `<h3 class="ex-h">${renderInline(title, { file: e.file })}</h3><div class="ex-body">${html}</div>` +
      `<p class="ex-run"><code>./prove check ${e.id}</code><button type="button" class="copy" data-copy="./prove check ${e.id}" hidden>Copy</button></p>` + browserVersion(L, e) +
      `<p class="ex-path"><span class="lbl">Repo</span> ${cfg.repo ? `<a href="${escapeHtml(`${cfg.repo}/tree/main/${e.path}`)}">` : ''}<code class="path">${escapeHtml(e.path)}/</code>${cfg.repo ? '</a>' : ''}</p>` +
      hintsBlock(hintLadder(L.ch, e.id)) +
      `<p class="ex-status" data-status-for="${e.id}"></p></article>`;
  };
  const sorted = exs.sort((a, b) => order.indexOf(a.fm.tier) - order.indexOf(b.fm.tier) || a.id.localeCompare(b.id));
  // Lens variants (NN-LL-exK and NN-LL-exKm) sit side by side as one pair; the lens switch orders them (§2.7).
  const out = [];
  for (const e of sorted) {
    if (/m$/.test(e.id) && sorted.some((x) => `${x.id}m` === e.id)) continue;
    const twin = sorted.find((x) => x.id === `${e.id}m`);
    out.push(twin ? `<div class="lens-pair">${card(e)}${card(twin)}</div>` : card(e));
  }
  // Every command here is written ./prove; cmd.exe and PowerShell need .\prove.cmd (Phase 5). The
  // Settings choice "Windows" rewrites the commands and their Copy text (course.js applyOs).
  return `<p class="win-note muted small"><span class="lbl">Windows</span> On a local install, type <code>.\\prove.cmd</code> wherever this course writes <code>./prove</code>, or choose Windows under Settings.</p><div class="exercises">${out.join('')}</div>`;
}

/** Lesson id → the gate that follows it on some path's pager sequence, or as the chapter's last lesson in course order. */
let gateAfterCache = null;
function gateAfter(L) {
  if (!gateAfterCache) {
    gateAfterCache = new Map();
    for (const { steps } of Object.values(pathSequences(true))) steps.forEach((s, i) => { if (s.kind === 'gate' && steps[i - 1]?.kind === 'lesson') gateAfterCache.set(steps[i - 1].id, s.id); });
  }
  const k = lessons.indexOf(L);
  const last = !isExperimental(L) && (k + 1 >= lessons.length || lessons[k + 1].ch !== L.ch);
  const n = gateAfterCache.get(L.id) || (last ? L.ch.n : null);
  return n ? gateOf(n) : null;
}
/** The PRACTICE card that names the chapter's gate on the lessons it follows (Phase 5). */
function gateCard(g) {
  const c = chapters.find((x) => x.n === g.n);
  const m = c ? gateMinutes(c) : null;
  return `<aside class="ex gate-next" aria-labelledby="gate-next-h"><p class="ex-k"><span class="lid">${g.n}-gate</span><span class="tier t-gate">Gate</span>${m ? `<span>${m} min</span>` : ''}</p>` +
    `<h3 class="ex-h" id="gate-next-h">${escapeHtml(g.label)}</h3>` +
    `<p>Chapter ${g.n} ends with its gate: one graded task that uses the whole chapter. Take it after the chapter’s last lesson on your path, before you move on${g.twin ? '; its twin asks the same in another domain' : ''}.</p>` +
    `<p class="ex-run"><code>./prove check ${g.n}-gate</code><button type="button" class="copy" data-copy="./prove check ${g.n}-gate" hidden>Copy</button></p>` +
    `<p><a href="${g.href}">Gate ${g.n} on the chapter page, with its hints</a></p></aside>`;
}

/**
 * §10.6: every Essentials Warm-up and Core item (both lens variants) gets a live link to an
 * ungraded browser version of its starter, so Essentials can be worked in the browser. The
 * starter is the item's .lean file as shipped (course labels removed); a long one is fetched by URL.
 */
function browserVersion(L, e) {
  if (!ESSENTIALS.has(L.id) || !['warm-up', 'core'].includes(e.fm.tier)) return '';
  const files = ls(join(ROOT, e.path)).filter((f) => f.endsWith('.lean'));
  if (!files.length) {
    // An audit item (its solution mirror holds a VERDICTS.toml and no .lean) is worked with ./prove
    // commands on fixture files, which the playground cannot run: no browser version (open-12-06-requests §3).
    const mirror = join(ROOT, 'solutions', e.path);
    const audit = existsSync(join(mirror, 'VERDICTS.toml')) && !ls(mirror).some((f) => f.endsWith('.lean'));
    if (!audit) report.warn(e.file, 0, `${e.id} is an Essentials ${e.fm.tier} item but has no .lean starter for its browser version (§10.6)`);
    return audit ? '<p class="ex-live muted small">This item is an audit worked with <code>./prove</code> on its fixture files, so it has no browser version.</p>' : '';
  }
  const links = files.map((f) => {
    const src = stripLabels(readRepo(`${e.path}/${f}`)).text;
    const href = src.length <= MAX_CODE ? liveLink(src) : cfg.repo_raw ? liveUrlLink(`${cfg.repo_raw}${e.path}/${f}`) : null;
    if (!href) { report.error(e.file, 0, `${f} is over ${MAX_CODE} characters and site.json has no repo_raw for a #url= link (§10.6)`); return ''; }
    if (src.length <= MAX_CODE && decodeLiveLink(href).source !== src) report.error(e.file, 0, `the live link for ${f} does not decode to its source (§10.6)`);
    return `<a class="ext live-a" href="${escapeHtml(href)}" rel="noopener noreferrer">Try ${files.length > 1 ? `<code>${escapeHtml(f)}</code>` : 'it'} in your browser</a>`;
  }).join(' ');
  return `<div class="ex-live"><p>${links} <span class="live-cap muted">${escapeHtml(PRACTICE_CAVEAT)}</span></p>` +
    `<p class="ex-browser" data-browser-for="${e.id}" hidden></p></div>`;
}

/** {{output <key> lean}} inside a card: Lean's first message from generated/out, quoted inline. */
function outputInline(key, where) {
  const text = readOutput(key, where);
  if (text === null) return '';
  const lines = text.split('\n');
  const span = leanSpan(lines);
  if (!span) { report.error(where.file, where.line, `{{output ${key} lean}}: generated/out/${key}.txt has no Lean message`); return ''; }
  const body = lines.slice(span[0], span[1] + 1);
  const next = body.findIndex((l, k) => k > 0 && /^\S+\.lean:\d+:\d+: /.test(l));
  const msg = (next > 0 ? body.slice(0, next) : body).join('\n').replace(/^\S+\.lean:\d+:\d+: /, '');
  return `<code class="msg-inline">${codeGlyphs(msg)}</code>`;
}

function renderCard(c, cls = '') {
  const ctx = { file: c.lesson.file, link: resolveLink, error: (m) => report.error(c.lesson.file, c.line, m), outputInline: (k, o) => outputInline(k, { file: c.lesson.file, line: o?.line ?? c.line }) };
  return `<article class="card ${cls}" data-card="${escapeHtml(c.id)}"><p class="card-k"><span class="lid">${escapeHtml(c.id)}</span> from <a href="${c.lesson.href}">${titleHtml(c.lesson.title)}</a></p>` +
    `<p class="card-q">${renderInline(c.q || '', ctx)}</p>` +
    `<details class="card-a"><summary>Show answer</summary><p>${renderInline(c.a || '', ctx)}</p></details></article>`;
}

function summaryLine(keys) {
  for (const k of keys) {
    const p = join(ROOT, 'generated', 'out', `${k}.txt`);
    if (!existsSync(p)) continue;
    // a starter's verdict line counts too ("starter state: …"; open-41-05-requests §3)
    const line = readFileSync(p, 'utf8').split('\n').find((x) => /^(goal met|goal not met|expect|starter state)/.test(x.trim()));
    if (line) return line.trim();
  }
  return null;
}

const BEAT_TITLE = { RECALL: 'Recall', COMMIT: 'Commit', LAB: 'Lab', REASON: 'Reason', 'IN YOUR EDITOR': 'In your editor', PRACTICE: 'Practice', 'EXPLAIN IT': 'Explain it', 'YOUR THEOREM': 'Your theorem' };
const BEAT_ID = (n) => n.toLowerCase().replace(/\s+/g, '-');
const EXPLAIN_PROMPTS = {
  proof: ['What I proved, and why the statement says what I meant.', 'Which hypothesis or definition, if changed, breaks it.', 'What this proof does not establish.'],
  program: ['What this code computes, in my own words.', 'On which inputs it might surprise me.', 'What a test of it can and cannot tell me.'],
};
const READ_WPM = 140;

/** Tactics introduced on the way to a lesson, in course order (the strip's "Tactics so far" card). */
function tacticsSoFar(L) {
  const out = [];
  for (const c of chapters) {
    for (const e of c.entries.values()) {
      if (e.id > L.id) return out;
      for (const t of e.introduces || []) if (!out.includes(t)) out.push(t);
    }
  }
  return out;
}

/** Per path: the tactics introduced on that path up to this lesson (only for paths that include it). */
function tacticsByPath(L) {
  const out = {};
  for (const [name, def] of Object.entries(PATHS.paths || {})) {
    const ex = expandPath(PATHS, PATH_CHAPTERS, name);
    const route = ex.lessons.includes(L.id) ? ex.lessons : ex.fast && ex.fast.includes(L.id) ? ex.fast : null;
    if (!route) continue;
    const tactics = [];
    for (const id of route.slice(0, route.indexOf(L.id) + 1)) for (const t of ENTRY.get(id)?.introduces || []) if (!tactics.includes(t)) tactics.push(t);
    out[name] = { title: def.title || name, tactics };
  }
  return out;
}

/**
 * The spoken-reading card in each lesson's strip, from 00-03 on (§2.8; DECISIONS/open-00-requests §2):
 * the glyphs the course has shown so far, in course order, each with its spoken reading, and the
 * editor input from chapter 01 on. Generated from UNICODE.
 */
const GLYPHS_SO_FAR = new Map();
{
  // A glyph read only by context (|x|, f '' s) counts when some code of the lesson reads it; a table's
  // bars and a name like h'' do not.
  const CONTEXT = new Set(['|', "''"]);
  const codeOf = (body) => [...body.matchAll(/^```lean[^\n]*\n([\s\S]*?)^```/gm), ...body.matchAll(/`([^`\n]+)`/g)].map((m) => m[1]);
  const readIn = (g, texts) => texts.some((t) => { for (let i = t.indexOf(g); i >= 0; i = t.indexOf(g, i + 1)) if (readingAt(t, i, true) !== null) return true; return false; });
  const seen = new Set();
  for (const L of lessons) {
    const code = codeOf(L.body);
    for (const [g] of UNICODE) if (CONTEXT.has(g) ? readIn(g, code) : L.body.includes(g)) seen.add(g);
    GLYPHS_SO_FAR.set(L.id, new Set(seen));
  }
}
function readingCard(L) {
  if (L.id < '00-03') return '';
  const have = GLYPHS_SO_FAR.get(L.id) || new Set();
  const rows = UNICODE.filter(([g]) => have.has(g));
  if (!rows.length) return '';
  const input = L.id >= '01';
  return `<p class="lbl">Glyphs so far</p><ul class="rc">${rows.map(([g, ab, say]) =>
    `<li><span class="rc-g" aria-hidden="true">${escapeHtml(g)}</span> <span class="rc-s">${escapeHtml(say)}</span>${input ? ` <code class="rc-i">${escapeHtml(ab)}</code>` : ''}</li>`).join('')}</ul>` +
    `<p class="muted small">${input ? 'Read aloud as shown; type the code after it in the editor. ' : 'Read aloud as shown. '}<a href="${url('reference')}#unicode">Every glyph</a>.</p>`;
}

/**
 * Previous and Next along each path (open-site-fixer §1). Per path and lens: the lens route with
 * the path's checkpoints, capstones and drills in place, each step as [href, id, title, kind]. An
 * unwritten lesson links to its chapter on the course map. The page carries, per "path lens" key,
 * either the page's neighbours on that route or, for a page off the route, which course-order
 * neighbours are on it; course.js swaps the links when the reader has a path. `both` is always
 * present; a lens key only when it differs. A path with variants (mastery-math) adds a key per
 * variant, `<path>~<via> <lens>`, only where it differs from the path's own (course.js pathKey).
 */
const setTitle = (folder) => { const p = join(ROOT, folder, 'README.md'); return existsSync(p) ? ((/^#\s+(.+?)\s*$/m.exec(readFileSync(p, 'utf8')) || [])[1] || null) : null; };
/** Whether the drills page will be built (buildDrills runs after the lessons, which need the pager). */
const drillsOnDisk = () => ['drills/reps', 'drills/mastery', 'math/drills/reps', 'math/drills/mastery'].some((d) => ls(join(ROOT, d)).some((e) => isDir(join(ROOT, d, e))));
function stepItem(s) {
  if (s.kind === 'lesson') {
    const l = lessonById.get(s.id);
    if (l) return [l.href, l.id, titleText(l.title), 'lesson'];
    const e = ENTRY.get(s.id);
    return e ? [`${BASE}#ch-${e.ch}`, s.id, `${titleText(String(e.title || s.id))} (in preparation)`, 'lesson'] : null;
  }
  if (s.kind === 'checkpoint') {
    const def = PATHS.checkpoints?.[s.id];
    const t = def?.folder && setTitle(def.folder);
    return t ? [url('checkpoints', s.id), s.id, /^checkpoint\b/i.test(titleText(t)) ? titleText(t) : `Checkpoint: ${titleText(t)}`, 'checkpoint'] : [url('checkpoints'), s.id, `Checkpoint ${s.id} (in preparation)`, 'checkpoint'];
  }
  if (s.kind === 'capstone') {
    if (s.choice) return [url('capstones'), 'Capstone', `Capstone: ${s.choice.join(' or ')}`, 'capstone'];
    const folder = PATHS.capstones?.[s.id];
    const t = folder && setTitle(folder);
    return t ? [url('capstones', s.id), 'Capstone', titleText(t), 'capstone'] : [url('capstones'), 'Capstone', `Capstone ${s.id} (in preparation)`, 'capstone'];
  }
  if (s.kind === 'drills') return drillsOnDisk() ? [url('drills'), 'Drills', 'The drills: reps and mastery drills D1 and D2', 'drills'] : null;
  if (s.kind === 'gate') { const g = gateOf(s.id); return g ? [g.href, `${s.id}-gate`, g.label, 'gate'] : null; }
  return null;
}
/**
 * A chapter's gate, for the pagers and the PRACTICE card (Phase 5: a reader following Next never met
 * Gates 07 to 11): its anchor on the chapter page and "Gate NN: <requirement>" from its README title.
 */
const gateCache = new Map();
function gateOf(n) {
  if (gateCache.has(n)) return gateCache.get(n);
  const c = chapters.find((x) => x.n === n);
  const p = c && join(ROOT, c.folder, 'gate', 'README.md');
  let g = null;
  if (c && c.built && existsSync(p)) {
    const h1 = (/^#\s+(.+?)\s*$/m.exec(readFileSync(p, 'utf8')) || [])[1] || '';
    const what = titleText(h1.replace(/^Gate\s+\d\d\s*:\s*/i, ''));
    g = { n, href: `${c.href}#${n}-gate`, label: `Gate ${n}${what ? `: ${what}` : ''}`, what, twin: isDir(join(ROOT, c.folder, 'gate', 'twin')) };
  }
  gateCache.set(n, g);
  return g;
}
/** The key of a step in course.json's step lists: a lesson id, a checkpoint id, `capstone-<a>|<b>`, or `drills`. */
const stepKey = (s) => (s.kind === 'lesson' || s.kind === 'checkpoint' ? s.id : s.kind === 'capstone' ? `capstone-${(s.choice || [s.id]).join('|')}` : s.kind);
/**
 * One lens route with the variant's sets in place: the steps, and their pager items. With `gates`
 * (the pagers' sequences), each chapter's gate follows the route's last lesson of that chapter,
 * before any checkpoint that follows the same lesson.
 */
function sequenceOf(ex, route, gates = false) {
  const on = new Set(route);
  const seq = route.flatMap((id, k) => {
    const n = id.slice(0, 2);
    const last = route[k + 1]?.slice(0, 2) !== n;
    return gates && last && gateOf(n) ? [{ kind: 'lesson', id }, { kind: 'gate', id: n }] : [{ kind: 'lesson', id }];
  });
  let lastLesson = null;
  for (const s of ex.steps) {
    if (s.kind === 'lesson') { if (on.has(s.id)) lastLesson = s.id; continue; }
    const at = lastLesson ? seq.findIndex((x) => x.kind === 'lesson' && x.id === lastLesson) : -1;
    // After the last route lesson before it; later sets that follow the same lesson keep their order.
    let k = at + 1;
    while (k < seq.length && seq[k].kind !== 'lesson') k++;
    seq.splice(k, 0, s);
  }
  const kept = seq.map((x) => [x, stepItem(x)]).filter(([, it]) => it);
  return { route: on, steps: kept.map(([x]) => x), seq: kept.map(([, it]) => it) };
}
const pathSeqCache = {};
/**
 * Every "path lens" key (and "path~via lens" for a variant) with its sequence. `gates`: the pagers'
 * sequences, with each chapter's gate in place; course.json's step lists (resume, progress) leave
 * gates out, since a gate is completed by an imported ./prove progress line, not by a visit.
 */
function pathSequences(gates = false) {
  const g = gates ? 'nav' : 'steps';
  if (pathSeqCache[g]) return pathSeqCache[g];
  const out = (pathSeqCache[g] = {});
  for (const p of pathData()) {
    for (const lens of LENSES) out[`${p.name} ${lens}`] = sequenceOf(p.ex, p.lens[lens].route, gates);
    for (const v of p.variants.slice(1)) for (const lens of LENSES) out[`${p.name}~${v.via} ${lens}`] = sequenceOf(v.ex, v.lens[lens].route, gates);
  }
  return out;
}
/** The variants of each path that has them, for a pager's `data-vias` (course.js pickVia). */
const viasAttr = () => { const m = Object.fromEntries(pathData().filter((p) => p.variants.length).map((p) => [p.name, p.variants.map((v) => v.via)])); return Object.keys(m).length ? ` data-vias="${escapeHtml(JSON.stringify(m))}"` : ''; };
/** The keys of one path: its own (its first variant's), then each further variant's, `<path>~<via>`. */
const pathKeys = (p) => [p.name, ...p.variants.slice(1).map((v) => `${p.name}~${v.via}`)];
/**
 * Previous and Next per "path lens". `staticNext` is the page's own Next item when no lesson follows
 * in course order ([href, id, title, kind]: a checkpoint or capstone); off the route it is on the path
 * only when the path's sequence has it. A lesson that another lens of the same path takes lists
 * those lenses (`lenses`), so the pager says the reader's lens skips it, not that it is off the path.
 */
function pathNav(L, prev, next, staticNext = null) {
  return navMap((key) => {
    const { route, seq } = pathSequences(true)[key];
    const k = seq.findIndex((x) => x[3] === 'lesson' && x[1] === L.id);
    const nextOn = next ? route.has(next.id) : staticNext ? (staticNext[3] === 'lesson' ? route.has(staticNext[1]) : seq.some((x) => x[0] === staticNext[0])) : false;
    if (k >= 0) return { p: seq[k - 1] || null, n: seq[k + 1] || null };
    const v = { off: [prev ? route.has(prev.id) : true, nextOn] };
    const [pk, lens] = key.split(' ');
    const takes = LENSES.filter((l2) => l2 !== lens && pathSequences(true)[`${pk} ${l2}`].route.has(L.id));
    if (takes.length) v.lenses = takes;
    return v;
  });
}
/**
 * The per-key map a pager carries: for each path (and further variant, pathKeys) and lens,
 * `at(key)`; `both` always, another lens only where it differs from that key's `both`. course.js
 * reads `<path>~<via>` when the page has that variant's `both`, else the path's own keys.
 */
function navMap(at) {
  const out = {};
  for (const p of pathData()) {
    for (const pk of pathKeys(p)) {
      let both = null;
      for (const lens of ['both', 'code', 'math']) {
        const j = JSON.stringify(at(`${pk} ${lens}`));
        if (lens === 'both') both = j;
        else if (j === both) continue;
        out[`${pk} ${lens}`] = JSON.parse(j);
      }
    }
  }
  return out;
}

/**
 * Previous and Next on a checkpoint, capstone or drills page (Mastery review: CP4 was a dead end in
 * the middle of the path): the set's neighbours on each route that takes it; off a route, the
 * static links say whether they are on it. Without a saved path the page shows the neighbours on
 * the first path that takes it, and when the paths disagree about what comes next, lists each.
 */
function setPager(kind, id, label = 'On your path') {
  const is = (s) => s.kind === kind && (kind === 'drills' || s.id === id || (s.choice || []).includes(id));
  const at = (key) => {
    const { steps, seq } = pathSequences(true)[key];
    const k = steps.findIndex(is);
    return k >= 0 ? { k, seq } : null;
  };
  const firsts = pathData().map((p) => ({ p, hit: at(`${p.name} both`) })).filter((x) => x.hit);
  if (!firsts.length) return '';
  const { k, seq } = firsts[0].hit;
  const prev = seq[k - 1] || null, next = seq[k + 1] || null;
  const map = navMap((key) => {
    const hit = at(key);
    if (hit) return { p: hit.seq[hit.k - 1] || null, n: hit.seq[hit.k + 1] || null };
    const { seq: s2 } = pathSequences(true)[key];
    return { off: [prev ? s2.some((x) => x[0] === prev[0]) : true, next ? s2.some((x) => x[0] === next[0]) : true] };
  });
  const link = (cls, word, it) => `<a class="${cls}" href="${it[0]}"><span class="lbl">${word}</span>${it[3] === 'lesson' ? `<span class="lid">${it[1]}</span> ` : ''}${escapeHtml(it[2])}</a>`;
  const nexts = [...new Map(firsts.map(({ p, hit }) => { const n = hit.seq[hit.k + 1] || null; return [n ? n[0] : '', { n, paths: [] }]; })).values()];
  for (const x of nexts) x.paths = firsts.filter(({ hit }) => (hit.seq[hit.k + 1]?.[0] || '') === (x.n ? x.n[0] : '')).map(({ p }) => p.title);
  const more = nexts.length > 1 ? `<ul class="plain pn-more">${nexts.map((x) => `<li><span class="muted small">${escapeHtml(x.paths.join(', '))}:</span> ${x.n ? `<a href="${x.n[0]}">${escapeHtml(x.n[2])}</a>` : `the end of the path; <a href="${BASE}">back to the course map</a>`}</li>`).join('')}</ul>` : '';
  return `<section class="sec end" aria-label="Next steps"><p class="label">${escapeHtml(label)}</p><div class="body">` +
    `<nav class="pn" aria-label="Previous and next" data-what="${kind}"${viasAttr()} data-pn="${escapeHtml(JSON.stringify(map))}">` +
    `${prev ? link('prev', 'Previous', prev) : '<span></span>'}${next ? link('next', 'Next', next) : `<a class="next" href="${BASE}"><span class="lbl">Next</span>Back to the course map</a>`}</nav>${more}</div></section>`;
}

/** Per "path lens": the cards of the lessons 1, 3 and 7 back along that route (built lessons only). */
function recallFallback(L) {
  const out = {};
  for (const p of pathData()) {
    for (const lens of LENSES) {
      const route = p.lens[lens].route;
      const at = route.indexOf(L.id);
      if (at <= 0) continue;
      const ids = [1, 3, 7].map((d) => route[at - d]).filter((id) => id && lessonById.has(id)).flatMap((id) => lessonById.get(id).cards.slice(0, 1).map((c) => c.id));
      if (ids.length) out[`${p.name} ${lens}`] = ids;
    }
  }
  return Object.keys(out).length ? out : null;
}

function buildLesson(L, k) {
  const perBeat = {};
  const used = new Set();
  const figUses = { count: 0 };
  // Pre-scan the labs so :::steps can link to a Proof Theater on the same page, whatever the order.
  const labScan = [...L.body.matchAll(/^:::lab\s+(\S+)(.*)$/gm)].map((m, i) => ({ id: m[1], model: (/model=(\S+)/.exec(m[2]) || [])[1], n: `lab-${i + 1}` }));
  let labIdx = 0;
  const theaterFor = (key) => labScan.find((x) => x.id === 'proof-theater' && String(x.model).split('#')[0] === key.split('#')[0]);
  const where = (o) => ({ file: L.file, line: o?.line });
  let treeN = 0;
  const ctxBase = {
    file: L.file, lessonId: L.id, link: resolveLink, highlight: highlightLean, base: BASE,
    excerpt: (src, a, b, line) => excerptLines(src, a, b, { file: L.file, line }),
    error: (m, l) => report.error(L.file, l, m), warn: (m, l) => report.warn(L.file, l, m),
    fact: (key, field, o) => { used.add(key.split('#')[0]); return factValue(key, field, where(o), o); },
    output: (key, o) => { used.add(key); return renderOutput(key, where(o), o?.expected, o?.lean); },
    readError: (key, body, o) => { used.add(key); return renderReadError(key, body, where(o)); },
    builtBut: function (key, prompt, body, o) { if (key) used.add(key); return renderBuiltBut(key, prompt, body, where(o), this); },
    state: (key, anchor, which, o) => {
      const s = findStep(key, anchor, where(o));
      if (!s) return '';
      if ([...s.before, ...s.after].some((g) => g.text.split('\n').length > 12) && !longGoalAllowed(L, o.line)) report.warn(L.file, o.line, `the state at ${key}@${anchor} is longer than 12 lines; choose a more readable anchor, or mark a deliberate one with lint-allow: long-goal (§10.4)`);
      let labels = null;
      const used = new Set();
      if (o.labels !== undefined) {
        const pl = parseLabels(o.labels);
        pl.problems.forEach((x) => report.error(L.file, o.line, `:::state labels: ${x}`));
        labels = pl.map;
      }
      const html = stateHtml(s, { key, which, anchor, labels, used });
      for (const k of labels ? labels.keys() : []) if (!used.has(k)) report.error(L.file, o.line, `:::state labels: no line of ${key}@${anchor} matches "${k}" (a hypothesis name, case or goal)`);
      return html;
    },
    steps: (key, o) => {
      const st = loadStates(key, where(o));
      if (!st) return '';
      const t = theaterFor(key);
      // `<!-- lint-allow: steps-no-theater reason=… -->` above the directive marks a deliberate one (05-01's ArrowIsNotHence).
      if (!t && !lintAllowed(L, o.line, 'steps-no-theater')) report.warn(L.file, o.line, `:::steps ${key} has no Proof Theater lab with the same model on this page to link to; mark a deliberate one with lint-allow: steps-no-theater`);
      return stepsHtml(decl0(st), { theaterHref: t ? `#${t.n}` : null });
    },
    // :::deps <key> stage=N: one stage of a blueprint, generated (open-36-requests §12.2).
    deps: (key, o) => {
      const d = loadDeps(key, where(o));
      if (!d) return '';
      const k = Number(o?.kv?.stage ?? d.stages.length);
      if (!Number.isInteger(k) || k < 1 || k > d.stages.length) { report.error(L.file, o.line, `:::deps ${key} stage=${o?.kv?.stage}: the blueprint has stages 1 to ${d.stages.length}`); return ''; }
      return `<figure class="figure deps">${depsStageHtml(d, k - 1)}<figcaption><span class="lbl">Blueprint</span> ${glyphs(d.title)}: the declarations of <code class="path">${escapeHtml(d.stages[k - 1].file)}</code>, generated by <code>./prove deps</code>. A card is proved, sorry, or blocked by a sorry it uses.</figcaption></figure>`;
    },
    tree: (key, o) => {
      const t = treeFigure(key, o?.kv?.dead, where(o), `tree-${++treeN}`);
      return t ? `<figure class="figure tree">${t.art}<figcaption><span class="lbl">Goal tree</span> <code class="path">${escapeHtml(key)}</code>, generated from Lean’s proof states.${t.dead ? ' The dashed branch is a wrong choice from another run of the same proof, drawn from its own generated states.' : ''}${t.hasDelta ? ' The small line on a card lists the hypotheses the step added (+) or removed (−).' : ''}</figcaption>` +
        `<details class="lab-text"><summary>Text view of the tree</summary>${t.text}</details></figure>` : '';
    },
    goals: (key, anchor, o) => { const s = findStep(key, anchor, where(o)); return s ? inlineGoalsHtml(s) : ''; },
    figure: (fid, kv, o) => renderFigure(L, fid, kv, where(o), figUses),
    misconception: (id) => {
      // A placement may carry its own plain truth for this lesson (DECISIONS/open-00-requests §10).
      const m = MISCONCEPTIONS.get(id);
      if (!m) return null;
      const pl = (m.placements || []).find((x) => x && x.lesson === L.id && typeof x.truth === 'string' && x.truth.trim());
      return pl ? { ...m, truth: pl.truth } : m;
    },
    tactic: (name, o) => registryLink('tactic', name, where(o), L.id),
    name: (c, o) => registryLink('name', c, where(o), L.id),
    live: (key, decl, o) => liveHtml(key, decl, o, L.file),
    version: (w) => versionOf(w),
    lesson: (id) => lessonRef(id),
    lab: (id, kv, line, body) => { const n = labScan[labIdx++]?.n || `lab-x${labIdx}`; return renderLab(L, id, kv, line, body, n); },
    exercises: (line) => renderExercises(L, line),
    workbench: () => workbenchCard(L.id),
    instances: (spec, kv, o) => {
      const [key, nth] = String(spec).split('#');
      const p = leanSourcePath(key);
      if (!p) { report.error(L.file, o.line, `:::instances ${spec}: no file chapters/${key}.lean`); return ''; }
      const traces = pinnedTraces(readRepo(p));
      const n = nth ? Number(nth) : 1;
      const t = traces[n - 1];
      if (!t) { report.error(L.file, o.line, `:::instances ${spec}: ${p} has ${traces.length} #guard_msgs-pinned synthInstance trace${traces.length === 1 ? '' : 's'}`); return ''; }
      const tree = parseTrace(t.trace);
      tree.problems.forEach((x) => report.error(L.file, o.line, `:::instances ${spec}: ${x}`));
      if (!tree.root) return '';
      const fig = instanceTreeSvg(tree, { id: `inst-${o.line}` });
      const cap = (kv.caption || '').replace(/^What you['’]re looking at:\s*/, '');
      const fctx = { file: L.file, error: (m) => report.error(L.file, o.line, m) };
      return `<figure class="figure tree inst"><div class="fig-art">${fig.svg}</div><figcaption><span class="lbl">Instance search</span> <code class="path">${escapeHtml(p)}</code>, line ${t.line}, generated from Lean’s pinned trace. <strong>What you’re looking at:</strong> ${renderInline(cap, fctx, o.line)}` +
        `${kv.misread ? `<span class="misread"><span class="lbl">Do not read this as</span> ${renderInline(kv.misread, fctx, o.line)}</span>` : ''}</figcaption>` +
        `<details class="lab-text"><summary>Text view of the search</summary>${fig.text}</details></figure>`;
    },
  };
  const sections = [];
  for (const b of L.split.beats) {
    if (!BEATS.includes(b.name)) continue;
    const col = {};
    perBeat[b.name] = col;
    const html = render(b.text, { ...ctxBase, line0: b.line + 1, collect: col });
    if (b.name === 'CARDS') continue;
    let body = html;
    if (b.name === 'RECALL') {
      // An item may name a per-lane substitute, `02-01-a|02-00-b`: the page shows the card of the
      // reader's lane; without JavaScript, the first (DECISIONS/open-02-requests §11).
      const items = (Array.isArray(L.fm.recall) ? L.fm.recall : []).map((x) => String(x).split('|'));
      for (const id of items.flat()) if (!cardById.has(id)) report.warn(L.file, b.line, `recall card ${id} is not in any built lesson yet`);
      // Every recall item is on each route through this lesson: one of its cards comes from a lesson
      // that route takes before this one (open-02-requests §11, open-site-fixer §3). Every variant of
      // a path counts (ROUTES: mastery-math through math-express too, closure included); a route that
      // is `soft` there warns, as the back-reference lint does (open-site-variant-routes).
      for (const r of ROUTES) {
        const at = r.ids.indexOf(L.id);
        if (at < 0) continue;
        const before = new Set(r.ids.slice(0, at));
        const say = r.soft ? report.warn.bind(report) : report.error.bind(report);
        for (const alts of items) if (!alts.some((id) => before.has(id.slice(0, 5)))) say(L.file, b.line, `recall ${alts.join('|')}: the route ${r.name} does not take ${[...new Set(alts.map((id) => id.slice(0, 5)))].join(' or ')} before ${L.id}; add a per-lane substitute (${alts[0]}|<card on that route>) or a card from a lesson every route takes`);
      }
      const html = items.map((alts) => {
        const cs = alts.map((id) => cardById.get(id)).filter(Boolean);
        if (cs.length < 2) return cs.map((c) => renderCard(c)).join('');
        // Per "path lens" whose route skips the first card's lesson: the card that route did take.
        const pick = {};
        for (const p of pathData()) for (const lens of LENSES) {
          const route = p.lens[lens].route;
          const at = route.indexOf(L.id);
          if (at < 0) continue;
          const before = new Set(route.slice(0, at));
          const c = cs.find((x) => before.has(x.id.slice(0, 5)));
          if (c && c !== cs[0]) pick[`${p.name} ${lens}`] = c.id;
        }
        return `<div class="recall-alt" data-alts="${escapeHtml(cs.map((c) => c.id).join(' '))}"${Object.keys(pick).length ? ` data-pick="${escapeHtml(JSON.stringify(pick))}"` : ''}>${cs.map((c, k) => renderCard(c, k ? 'alt' : '').replace(k ? '<article ' : '', k ? '<article hidden ' : '')).join('')}</div>`;
      }).join('');
      // With no front-matter cards, a fallback counts back 1, 3 and 7 lessons along each route that
      // holds this lesson, never through lessons of another lane or branch (open-01-site-recall).
      const fallback = items.length ? null : recallFallback(L);
      body += `<div class="recall" data-recall="${escapeHtml(items.map((a) => a.join('|')).join(' '))}"${fallback ? ` data-fallback="${escapeHtml(JSON.stringify(fallback))}"` : ''}>${html}` +
        `${html ? '' : '<p class="muted">No earlier cards yet.</p>'}</div><p class="skip-recall"><a href="#commit">Skip recall</a> <span class="muted">Recall is never required.</span></p>`;
    }
    // the reps that drill this lesson's skill, from their READMEs' `lesson:` (open-drills-integrator-requests §1)
    if (b.name === 'PRACTICE') {
      const reps = repsByLesson().get(L.id) || [];
      const g = gateAfter(L);
      if (g) body += gateCard(g);
      if (reps.length) body += `<p class="drill-this"><span class="lbl">Drill this later</span> ${reps.map((r) => `<a href="${url('drills')}#${escapeHtml(r.id)}"><code>./prove check ${escapeHtml(r.id)}</code></a>${Number.isInteger(r.minutes) ? ` <span class="muted small">(${r.minutes} min)</span>` : ''}`).join(', ')}: a rep on the same skill, for when it feels rusty.</p>`;
    }
    if (b.name === 'EXPLAIN IT') {
      const prompts = EXPLAIN_PROMPTS[L.fm.explain] || EXPLAIN_PROMPTS.proof;
      body = `<ol class="explain">${prompts.map((p) => `<li>${escapeHtml(p)}</li>`).join('')}<li class="muted">Optional: where in my work or coursework the same shape appears.</li></ol>` +
        `<p class="muted small">Write your answers in <code class="path">${escapeHtml(L.ch.folder)}/NOTES.md</code> (<code>./prove notes ${L.ch.n}</code> creates it).</p>${body}`;
      const chk = hintBody(L.ch, `${L.id} check your explanation`);
      if (chk) body += `<details class="fold check"><summary><span class="fold-k">After you write</span><span class="fold-q">Check your explanation</span></summary><div class="fold-body">${chk}</div></details>`;
      else report.warn(`${L.ch.folder}/HINTS.md`, 0, `missing "### ${L.id} check your explanation"`);
    }
    const n = String(BEATS.indexOf(b.name)).padStart(2, '0');
    const id = BEAT_ID(b.name);
    sections.push({ id, name: b.name, html: `<section class="sec beat" id="${id}" aria-labelledby="h-${id}"><h2 class="label" id="h-${id}"><span class="n">${n}</span>${BEAT_TITLE[b.name]}</h2><div class="body">${body}</div></section>` });
  }
  const directives = Object.values(perBeat).flatMap((c) => c.directives || []);
  // Each misconception callout names the commits that test it; the page shows it once one of them
  // is answered, as it shows that commit's reveal (DECISIONS/open-00-requests §10, open-04-site-requests §4).
  const allCommits = Object.values(perBeat).flatMap((c) => c.commits || []);
  for (const sct of sections) {
    sct.html = sct.html.replace(/<aside class="callout misc" id="misc-([^"]+)" data-misc="([^"]+)"/g, (all, lid, mid) => {
      const testers = allCommits.filter((c) => c.choices.some((x) => x.misc === mid) || Object.values(c.bands).some((b) => b.misc === mid) || (c.values || []).some((b) => b.misc === mid)).map((c) => c.id).filter(Boolean);
      return testers.length ? `${all} data-after="${escapeHtml(testers.join(' '))}"` : all;
    });
  }
  lint.lintLesson({ file: L.file, id: L.id, fm: L.fm, cfg, pre: L.split.pre, beats: L.split.beats, perBeat, misc: MISC, miscData: MISCONCEPTIONS, leanFiles, exists, readRepo, exercises: L.ch.exercises.filter((e) => String(e.fm.lesson) === L.id).map((e) => ({ id: e.id, tier: e.fm.tier, minutes: e.fm.minutes })) }, report);
  const allows = Object.values(perBeat).flatMap((c) => c.allows || []);
  lint.lintProse(L.file, L.body.replace(/^```card[\s\S]*?^```/gm, ''), L.bodyLine, report, allows);
  lint.lintHandTyped(L.file, L.body, L.bodyLine, report, allows);
  lint.lintRouteRefs(L.file, L.body, L.bodyLine, L.id, ROUTES, report);
  lint.lintPlainLessonRefs(L.file, L.body, L.bodyLine, report, allows);
  L.directives = directives;
  L.commits = allCommits;

  // Per-lens time (§2.7): minutes minus the reading time of passages marked familiar for that lens.
  const famWords = (lens) => directives.filter((d) => d.name === 'familiar' && d.args.pos[0] === lens).reduce((s, d) => s + lint.wordCount(d.body), 0);
  const lensMin = (lens) => Math.max(1, Math.round(L.fm.minutes - famWords(lens) / READ_WPM));
  L.lensMinutes = { code: lensMin('code'), math: lensMin('math'), both: L.fm.minutes };

  // Sticky repo strip: path, command, expected summary, Proof Theater, Tactics so far.
  // never a demo's verdict: keys used only by `:::built-but` and `:::read-the-error` are left out, so
  // the lesson's check command is not paired with, say, a file that proves `1 = 2` (open-41-05-requests §3)
  const expKeys = directives.filter((d) => d.name === 'expected').map((d) => d.args.pos[0]);
  const demoOnly = new Set(directives.filter((d) => ['built-but', 'read-the-error'].includes(d.name)).map((d) => d.args.pos[0]).filter((k) => !expKeys.includes(k)));
  const keys = [...new Set([...expKeys, ...[...used].filter((k) => !demoOnly.has(k))].filter(Boolean))];
  const sum = summaryLine(keys);
  const cmd = `./prove check ${L.id}`;
  const pt = labScan.find((x) => x.id === 'proof-theater');
  const sofar = tacticsSoFar(L);
  // One row with fixed slots: the path (truncated), the command, the expected line, the lab link and
  // one "So far" menu that holds the tactics and the glyphs met so far (open-site-fixer §18).
  const glyphCard = readingCard(L);
  const tacticsCard = sofar.length ? `<p class="lbl">Tactics so far</p><p class="sf-tac">${sofar.map((t) => `<code>${codeGlyphs(t)}</code>`).join(' ')}</p><p class="muted small sf-note">In course order; choose a path and this list follows it.</p>` : '';
  const strip = `<aside class="strip" aria-label="Repository"><div class="strip-in"><div class="strip-row">` +
    `<span class="lbl">Repo</span><code class="path" title="${escapeHtml(L.ch.folder)}/">${escapeHtml(L.ch.folder)}/</code>` +
    `<span class="cmd"><code>${cmd}</code><button type="button" class="copy" data-copy="${cmd}" hidden>Copy</button></span>` +
    `${sum ? `<span class="exp"><span class="lbl">Expect</span><code title="${escapeHtml(sum)}">${escapeHtml(sum)}</code></span>` : ''}` +
    `${pt ? `<a class="strip-pt" href="#${pt.n}">Jump to the lab</a>` : ''}` +
    `${glyphCard || tacticsCard ? `<details class="sofar"${sofar.length ? ` data-by-path="${escapeHtml(JSON.stringify(tacticsByPath(L)))}"` : ''}><summary>So far</summary><div class="sofar-pop">${tacticsCard}${glyphCard}</div></details>` : ''}` +
    `</div><button type="button" class="strip-toggle" aria-expanded="true" hidden>Hide</button></div></aside>`;

  const prev = lessons[k - 1];
  // The chapter's gate sits between its last lesson and the next chapter (Phase 5): in course order
  // the last lesson's Next is the gate; on a path, the pager's own sequence places it.
  const gate = (k + 1 >= lessons.length || lessons[k + 1].ch !== L.ch) && !isExperimental(L) ? gateOf(L.ch.n) : null;
  const gateItem = gate ? [gate.href, `${gate.n}-gate`, gate.label, 'gate'] : null;
  const next = gateItem ? null : lessons[k + 1];
  const ess = ESSENTIALS.has(L.id);
  const toc = sections.map((s) => `<a href="#${s.id}">${BEAT_TITLE[s.name]}</a>`).join('');
  const head = `<header class="sec hero-l"><p class="label"><span class="lid">${L.id}</span></p><div>` +
    `<p class="kicker"><a href="${L.ch.href}">Chapter ${L.ch.n} · ${titleHtml(L.ch.title)}</a></p>` +
    `<h1>${titleHtml(L.title)}</h1><ul class="meta"><li>${L.fm.minutes} min core</li>` +
    `<li class="lens-time" data-code="${L.lensMinutes.code}" data-math="${L.lensMinutes.math}" data-both="${L.lensMinutes.both}">Code lens ${L.lensMinutes.code} min · Math lens ${L.lensMinutes.math} min</li>` +
    `<li>${ess ? '<span class="trk"><span aria-hidden="true">◆</span> Essentials</span>' : isExperimental(L) ? EXPERIMENTAL_LABEL : L.fm.track === 'mastery' ? 'Mastery' : 'Core'}</li>` +
    `${L.fm.lab && L.fm.lab !== 'none' ? `<li>Lab: ${escapeHtml(labName(L.fm.lab))}</li>` : ''}` +
    `${Number(L.fm.milestone) > 0 ? `<li>Milestone ${L.fm.milestone}</li>` : ''}` +
    `<li>Skills: ${(L.fm.skills || []).map(escapeHtml).join(', ')}</li></ul>` +
    `<nav class="toc" aria-label="Lesson beats">${toc}</nav></div></header>` + experimentalBanner(L);
  // Without a saved path the links follow course order; the last written lesson lists each path's next step.
  const lastSteps = next || gateItem ? [] : [...new Map(pathData().map((p) => { const nv = pathNav(L, prev, next)[`${p.name} both`]; return nv && nv.n ? [nv.n[0], { item: nv.n, paths: [] }] : null; }).filter(Boolean)).values()];
  for (const x of lastSteps) x.paths = pathData().filter((p) => pathNav(L, prev, next)[`${p.name} both`]?.n?.[0] === x.item[0]).map((p) => p.title);
  const firstStep = gateItem ? { item: gateItem } : lastSteps.find((x) => x.item[3] !== 'lesson') || lastSteps[0];
  const end = `<section class="sec end" aria-label="Next steps"><p class="label">Done?</p><div class="body">` +
    `<p class="done-row"><button type="button" class="btn primary mark-done" data-lesson="${L.id}" hidden>Mark lesson done</button><span class="done-state muted" aria-live="polite"></span></p>` +
    `<nav class="pn" aria-label="Previous and next"${viasAttr()} data-pn="${escapeHtml(JSON.stringify(pathNav(L, prev, next, next ? null : firstStep?.item || null)))}">` +
    `${prev ? `<a class="prev" href="${prev.href}"><span class="lbl">Previous</span><span class="lid">${prev.id}</span> ${titleHtml(prev.title)}</a>` : '<span></span>'}` +
    `${next ? `<a class="next" href="${next.href}"><span class="lbl">Next</span><span class="lid">${next.id}</span> ${titleHtml(next.title)}</a>`
      : firstStep ? `<a class="next" href="${firstStep.item[0]}"><span class="lbl">Next</span>${escapeHtml(firstStep.item[2])}</a>` : `<a class="next" href="${BASE}"><span class="lbl">Next</span>Back to the course map</a>`}` +
    `</nav>${lastSteps.length > 1 ? `<ul class="plain pn-more">${lastSteps.map((x) => `<li><span class="muted small">${escapeHtml(x.paths.join(', '))}:</span> <a href="${x.item[0]}">${escapeHtml(x.item[2])}</a></li>`).join('')}</ul>` : ''}</div></section>`;
  const needs = (n) => directives.some((d) => n.includes(d.name));
  page({
    path: L.href,
    title: `${titleText(L.title)} · ${L.id} · ${cfg.short}`,
    description: `Lesson ${L.id} of ${cfg.title}: ${titleText(L.title)}. Chapter ${L.ch.n}, ${titleText(L.ch.title)}.`,
    bodyClass: 'is-lesson',
    strip,
    // figures.css carries the Lean visual grammar (states, steps, messages), so every lesson loads it.
    head: `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` + (needs(['lab']) ? `<link rel="stylesheet" href="${BASE}assets/labs/labs.css">\n` : ''),
    main: `<article class="lesson" data-lesson="${L.id}">${head}${sections.map((s) => s.html).join('')}${end}</article>`,
  });
}

/* ------------------------------------------------------------------ */
/* Course-level pages                                                  */
/* ------------------------------------------------------------------ */

const minutesOf = (ls2) => ls2.filter((l) => !isExperimental(l)).reduce((n, l) => n + (Number.isInteger(l.fm.minutes) ? l.fm.minutes : 0), 0);
const lensOf = (l) => ({ lane: l.fm.lane, branch: l.fm.branch });
/** Generated minutes of some built lessons for one lens (§2.7: minutes minus familiar passages). */
// Core times leave out experimental lessons: they are on no path (§12.10).
const lensMinutesOf = (ls2, lens) => ls2.filter((l) => onLens(lensOf(l), lens) && !isExperimental(l)).reduce((n, l) => n + (l.lensMinutes ? l.lensMinutes[lens] : Number(l.fm.minutes) || 0), 0);
/** {{time NN lens}} in a chapter README, exercise README or HINTS (DECISIONS/open-05-readme-times). */
function chapterTime(n, lens, where) {
  const c = chapters.find((x) => x.n === n);
  if (!c || !c.built || !c.lessons.length) { report.warn(where.file, where.line, `{{time ${n} ${lens}}}: chapter ${n} has no built lessons`); return null; }
  return fmtMinutes(lensMinutesOf(c.lessons, lens));
}
/** {{time CPn}} in any document: a checkpoint's generated time, the sum of its parts' own estimates (open-CP3M-requests §9). */
function checkpointTime(id, where) {
  const def = PATHS.checkpoints?.[id];
  if (!def || !def.folder || !existsSync(join(ROOT, def.folder, 'README.md'))) { report.error(where.file, where.line, `{{time ${id}}}: no written checkpoint ${id} in site/paths.json`); return null; }
  const { minutes, untimed } = partsMinutes(setParts(def.folder));
  if (untimed.length) report.error(where.file, where.line, `{{time ${id}}}: ${untimed.map((d) => d.file).join(', ')} has no minutes in its front matter`);
  return fmtMinutes(minutes);
}
/** "Time: 3 h on every lens", or the three lens times when they differ (DECISIONS/open-00-requests §20). */
function lensTimeLine(ls2) {
  const t = Object.fromEntries(LENSES.map((k) => [k, lensMinutesOf(ls2, k)]));
  if (t.code === t.math && t.math === t.both) return `Time: ${fmtMinutes(t.both)} of core lessons on every lens`;
  return `Time: ${LENSES.map((k) => `${LENS_NAME[k]} lens ${fmtMinutes(t[k])}`).join(' · ')}`;
}
const sec = (label, html, id) => `<section class="sec"${id ? ` id="${id}"` : ''}><h2 class="label">${escapeHtml(label)}</h2><div class="body">${html}</div></section>`;

/** An experimental lesson (§12.10): off every path, never a prerequisite. */
const isExperimental = (l) => String(l.fm?.experimental ?? l.experimental) === 'true';
const EXPERIMENTAL_LABEL = 'Experimental, off every path';

/** The banner on every experimental lesson, from facts, so the wording is the same on each (open-22-05 §3). */
function experimentalBanner(L) {
  if (!isExperimental(L)) return '';
  const v = versionOf('lean');
  const d = versionOf('date');
  return `<aside class="callout exp-banner" aria-label="Experimental lesson"><p class="callout-h"><span class="g" aria-hidden="true">!</span>${EXPERIMENTAL_LABEL}</p>` +
    `<p>Everything in this lesson is experimental in Lean ${escapeHtml(v || 'the pinned version')}, the version this course pins${d ? `, as of ${escapeHtml(d)}` : ''}. No path includes the lesson, and no gate, required lesson, checkpoint or capstone depends on it. ` +
    'The tools it shows may change their names, their output and the goals they print in a later release, so read it as a report on this pin, not as a reference.</p></aside>';
}

/**
 * A lesson row of a lesson list. On the course map (`withPaths`) each row carries the paths that
 * take it, so "Show one path" hides lessons as well as chapters (Mastery review: 40-00 showed on
 * Mastery (software)); a bridge lesson says which path it is for.
 */
function lessonRow(l, withPaths = false) {
  const ess = ESSENTIALS.has(l.id);
  return `<li data-lesson="${l.id}"${withPaths ? ` data-paths="${pathsOf(l.id).join(' ')}"` : ''}${ess ? ' data-essentials=""' : ''}><a href="${l.href}"><span class="lid">${l.id}</span><span class="lt">${titleHtml(l.title)}</span>` +
    `<span class="lm">${ess ? '<span class="trk" title="Essentials"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span> ' : ''}${isExperimental(l) ? `<span class="prep">${EXPERIMENTAL_LABEL}</span> ` : ''}${bridgeLabel(l.id)}${l.fm.minutes} min</span>` +
    `<span class="ld" data-done-for="${l.id}"></span></a></li>`;
}
/** "Bridge, Mastery (mathematics) only": a bridge lesson (§4.1) is on the paths that list it, and no other. */
function bridgeLabel(id) {
  const e = ENTRY.get(id);
  if (!e || e.lane !== 'bridge') return '';
  const ts = pathData().filter((p) => p.all.has(id)).map((p) => p.title);
  return `<span class="prep">Bridge${ts.length ? `, ${escapeHtml(ts.join(' and '))} only` : ''}</span> `;
}

let outTexts = null;
function generatedOutputs() {
  if (outTexts) return outTexts;
  const walk = (d) => ls(d).flatMap((e) => (isDir(join(d, e)) ? walk(join(d, e)) : e.endsWith('.txt') ? [join(d, e)] : []));
  outTexts = walk(join(ROOT, 'generated', 'out')).map((f) => lint.normOutput(readFileSync(f, 'utf8')));
  return outTexts;
}

/**
 * A chapter README's lesson table marks Essentials lessons with "[E]" after the ID, as CURRICULUM
 * does, and agrees with site/paths.json; its time line is the generated {{time NN lens}} sentence
 * (open-site-fixer §8).
 */
function lintReadmeTable(c) {
  const sec = /^##\s+Lessons?\b[^\n]*\n([\s\S]*?)(?=^##\s|(?![\s\S]))/m.exec(c.body);
  if (!sec) return;
  const line0 = c.bodyLine + c.body.slice(0, sec.index).split('\n').length;
  sec[1].split('\n').forEach((l, k) => {
    const m = /^\|\s*(\d\d-\d\d)(\s+\[E\])?\s*\|/.exec(l);
    if (!m) return;
    const ess = ESSENTIALS.has(m[1]);
    if (ess && !m[2]) report.error(c.file, line0 + k, `${m[1]} is an Essentials lesson (site/paths.json): write "${m[1]} [E]" in the lesson table`);
    if (!ess && m[2]) report.error(c.file, line0 + k, `${m[1]} is marked [E] but is not in site/paths.json essentials_lessons`);
  });
  if (/^\|[^\n]*\|\s*(Track|Essentials)\s*\|/m.test(sec[1])) report.error(c.file, line0, 'mark Essentials with "[E]" after the ID, not with a Track or Essentials column');
  if (!new RegExp(`^\\*\\*Time:\\*\\* about \\{\\{time ${c.n} code\\}\\} on the Code lens, \\{\\{time ${c.n} math\\}\\} on the Math lens and \\{\\{time ${c.n} both\\}\\} on Both`, 'm').test(c.body)) report.error(c.file, 0, `the time line is "**Time:** about {{time ${c.n} code}} on the Code lens, {{time ${c.n} math}} on the Math lens and {{time ${c.n} both}} on Both, …"`);
}

function buildChapter(c) {
  for (const f of ['CONCEPTS.md', 'HINTS.md']) {
    const p = join(ROOT, c.folder, f);
    if (existsSync(p)) lint.lintCopiedOutput(`${c.folder}/${f}`, readFileSync(p, 'utf8'), generatedOutputs(), report);
  }
  const lessonsHtml = `<ol class="lessons big">${c.lessons.map((l) => lessonRow(l)).join('')}</ol>`;
  lintReadmeTable(c);
  const body = c.body.replace(/^##\s+Lessons?\b[\s\S]*?(?=^##\s|(?![\s\S]))/im, '');
  const readme = renderDoc(body, c.file, c.bodyLine);
  lint.lintProse(c.file, c.body, c.bodyLine, report);
  const extra = [];
  // Reviews and AI items get the same four-level ladder as gates when HINTS.md has one (§5.7).
  const ladder = (id) => (c.hints.has(`${id} hint 1`) ? hintsBlock(hintLadder(c, id)) : '');
  if (isDir(join(ROOT, c.folder, 'review'))) {
    // The review's own title, from the first heading of REVIEW.md (DECISIONS/open-02-review-label).
    const rp = join(ROOT, c.folder, 'review', 'REVIEW.md');
    const head = existsSync(rp) ? (/^#\s+(.+?)\s*$/m.exec(readFileSync(rp, 'utf8')) || [])[1] : null;
    const what = head ? head.replace(/^Review\s+\d\d\s*:\s*/i, '') : '';
    extra.push(`<li id="${c.n}-review"><span class="lid">${c.n}-review</span> Review a teammate’s change${what ? `: ${titleHtml(what)}` : ''} · <code class="path">${c.folder}/review/</code> · <code>./prove check ${c.n}-review</code>${ladder(`${c.n}-review`)}</li>`);
  }
  for (const d of ls(join(ROOT, c.folder, 'ai')).filter((x) => isDir(join(ROOT, c.folder, 'ai', x)))) {
    const k = d.split('-')[0];
    extra.push(`<li id="${c.n}-ai${k}"><span class="lid">${c.n}-ai${k}</span> AI item · <code class="path">${c.folder}/ai/${d}/</code> · <code>./prove check ${c.n}-ai${k}</code>${ladder(`${c.n}-ai${k}`)}</li>`);
  }
  if (isDir(join(ROOT, c.folder, 'gate'))) extra.push(`<li id="${c.n}-gate"><span class="lid">${c.n}-gate</span> Gate · <code>./prove check ${c.n}-gate</code>${hintsBlock(hintLadder(c, `${c.n}-gate`))}</li>`);
  if (isDir(join(ROOT, c.folder, 'gate', 'twin'))) extra.push(`<li id="${c.n}-gate-twin"><span class="lid">${c.n}-gate-twin</span> Gate twin, another domain · <code>./prove check ${c.n}-gate-twin</code>${hintsBlock(hintLadder(c, `${c.n}-gate-twin`))}</li>`);
  lint.lintChapterLessons(c, c.lessons.map((l) => l.directives || []), report);
  lint.lintAnswerPositions(`${c.folder}/README.md`, c.lessons.flatMap((l) => l.commits || []), report);
  const main = `<header class="sec hero-c"><p class="label">Chapter</p><div><p class="bignum">${c.n}</p><h1>${titleHtml(c.title)}</h1>` +
    `<p class="kicker">${escapeHtml(groupLabel(c))}${hasPart(c) && c.part_title ? ` · ${escapeHtml(c.part_title)}` : ''}</p><ul class="meta"><li>${c.lessons.length} lesson${c.lessons.length === 1 ? '' : 's'}</li><li>${lensTimeLine(c.lessons)}</li>` +
    `<li>Skills: ${(c.fm.skills || []).map(escapeHtml).join(', ')}</li></ul></div></header>` +
    sec('Lessons', lessonsHtml) + sec('About', readme) + (extra.length ? sec('Beyond the lessons', `<ul class="plain">${extra.join('')}</ul>`) : '') +
    (gateOf(c.n) ? setPager('gate', c.n, 'After the gate') : '');
  page({ path: c.href, title: `${c.n} · ${titleText(c.title)} · ${cfg.short}`, description: `Chapter ${c.n} of ${cfg.title}: ${titleText(c.title)}.`, bodyClass: 'is-chapter', main, head: `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` });
}

function simplePage(path, label, title, bodyHtml, opts = {}) {
  const main = `<header class="sec hero-c"><p class="label">${escapeHtml(label)}</p><div><h1>${titleHtml(title)}</h1>${opts.lede ? `<p class="lede">${opts.lede}</p>` : ''}</div></header>${bodyHtml}`;
  page({ path, title: `${title} · ${cfg.short}`, description: opts.description, bodyClass: opts.bodyClass || 'is-page', main, head: pageCss + (opts.head || ''), noindex: !!opts.noindex });
}

/* ------------------------------------------------------------------ */
/* Paths, lenses and generated hours (§3.4, §4.2, §10.3)               */
/* ------------------------------------------------------------------ */


let pathCache = null;
/** Per lens: the route, its written lessons and their generated minutes (read when used). */
function lensInfo(ex) {
  return Object.fromEntries(LENSES.map((k) => {
    const route = lensRoute(ex, k, ENTRY);
    const built = route.filter((id) => lessonById.has(id));
    // Read when used: pathData() may first run while lessons are still being built, before
    // every lesson's per-lens minutes exist (§2.7).
    return [k, { route, built, get minutes() { return built.reduce((n, id) => n + (lessonById.get(id).lensMinutes?.[k] ?? lessonById.get(id).fm.minutes), 0); } }];
  }));
}
/**
 * The gated chapters of a route (§5.3 item 1): a chapter with a gate and a lesson on the route. A
 * lesson the Mastery closure supplies (a prerequisite of one Mastery lesson) does not bring its
 * chapter's gate: through Mathematics express, 09-06 is on the route but gate 09 is not.
 */
function gateChapters(ex) {
  const ids = ex.steps.filter((s) => s.kind === 'lesson' && !s.closure).map((s) => s.id);
  return chapters.filter((c) => c.gate && ids.some((id) => id.startsWith(`${c.n}-`)));
}
/**
 * Every path in site/paths.json, expanded as the engine expands it, with per-lens counts and
 * generated minutes. A path with a `path_choice` (mastery-math) also lists its variants, one per
 * base path, each with its own lens routes and gates; the path's own fields are its first variant's.
 */
function pathData() {
  if (pathCache) return pathCache;
  pathCache = Object.entries(PATHS.paths || {}).map(([name, def]) => {
    const ex = expandPath(PATHS, PATH_CHAPTERS, name);
    const variants = (ex.variants || []).map((v) => ({ via: v.via, title: PATHS.paths?.[v.via]?.title || v.via, ex: v, lens: lensInfo(v), gates: gateChapters(v) }));
    const all = new Set((ex.variants || [ex]).flatMap((v) => [...v.lessons, ...(v.fast || [])]));
    return { name, title: def.title || name, info: cfg.paths_info?.[name] || {}, ex, lens: lensInfo(ex), all, gates: gateChapters(ex), variants, href: url('paths', name) };
  });
  return pathCache;
}
const pathsOf = (id) => pathData().filter((p) => p.all.has(id)).map((p) => p.name);

/** Three small figures: the generated minutes of the written lessons, per lens. */
function lensTimes(p) {
  const done = pathDone(p);
  return `<table class="lt3"><caption class="vh">${done ? `Lessons on ${escapeHtml(p.title)}` : `Lessons written so far on ${escapeHtml(p.title)}`}, and their generated core time, per lens</caption><thead class="vh"><tr><th scope="col">Lens</th><th scope="col">${done ? 'Core time' : 'Core time written'}</th><th scope="col">${done ? 'Lessons' : 'Lessons written'}</th></tr></thead><tbody>` +
    LENSES.map((k) => `<tr class="l-${k}"><th scope="row">${LENS_NAME[k]} lens</th><td class="lt-t">${p.lens[k].built.length ? fmtMinutes(p.lens[k].minutes) : '—'}</td><td class="lt-n">${done ? `${p.lens[k].route.length} lessons` : `${p.lens[k].built.length} of ${p.lens[k].route.length}`}</td></tr>`).join('') + '</tbody></table>';
}

function pathCard(p) {
  const n = p.lens.both.route.length;
  const caps = p.ex.steps.filter((s) => s.kind === 'capstone').map((s) => (s.choice || [s.id]).map((c) => `<code>${escapeHtml(c)}</code>`).join(' or ')).join(', then ');
  const cps = p.ex.steps.filter((s) => s.kind === 'checkpoint').map((s) => s.id).join(', ');
  return `<li class="path-card" id="path-${escapeHtml(p.name)}" data-path="${escapeHtml(p.name)}"><h3><a href="${p.href}">${escapeHtml(p.title)}</a></h3>` +
    `<p>${escapeHtml(p.info.line || '')}</p>${p.info.for ? `<p class="muted small">${escapeHtml(p.info.for)}</p>` : ''}` +
    `<ul class="facts"><li>${p.variants.length ? p.variants.map((v) => `${v.lens.both.route.length} lessons through ${escapeHtml(v.title)}`).join(', or ') : `${n} lessons`}</li>${cps ? `<li>checkpoints ${escapeHtml(cps)}</li>` : ''}${caps ? `<li>capstone ${caps}</li>` : ''}` +
    `${p.ex.steps.some((s) => s.kind === 'drills') ? `<li>drills ${masteryDrillIds().join(', ')}</li>` : ''}</ul>` +
    `<p class="lbl">${pathDone(p) ? 'Core time per lens' : 'Written so far'}</p>${lensTimes(p)}<p class="path-go"><a href="${p.href}">See the whole path</a></p></li>`;
}

/**
 * The whole time budget of a path, per lens (open-site-fixer §2): the lessons' generated minutes,
 * plus the gates of the chapters the lens route visits (a twin is an alternative), the checkpoints
 * and the capstone (the longest option of a choice), each from its own front matter. Only what is
 * written counts; the table says how much of each is still unwritten.
 */
function gateMinutes(c) {
  const p = join(ROOT, c.folder, 'gate', 'README.md');
  if (!existsSync(p)) return null;
  const fm = parseFrontMatter(readFileSync(p, 'utf8')).data || {};
  return Number.isInteger(fm.minutes) ? fm.minutes : 0;
}
function timeBudget(p) {
  const rows = LENSES.map((k) => {
    const route = p.lens[k].route;
    const chs = chapters.filter((c) => route.some((id) => id.startsWith(`${c.n}-`)));
    const gated = chs.filter((c) => isDir(join(ROOT, c.folder, 'gate')));
    const gates = gated.reduce((n, c) => n + (gateMinutes(c) || 0), 0);
    let sets = 0, setsWritten = 0, setsAll = 0;
    for (const s of p.ex.steps.filter((x) => x.kind === 'checkpoint' || x.kind === 'capstone')) {
      setsAll++;
      const xs = (s.choice || [s.id]).map((c) => (s.kind === 'checkpoint' ? SETS.checkpoints.find((x) => x.id === c) : SETS.capstones.find((x) => x.name === c))).filter((x) => x && x.built);
      if (xs.length) { setsWritten++; sets += Math.max(...xs.map((x) => x.minutes)); }
    }
    // The drills (a Mastery path's last step) count once, reps and mastery drills together.
    if (p.ex.steps.some((x) => x.kind === 'drills')) { setsAll++; if (SETS.drills.built) { setsWritten++; sets += SETS.drills.minutes; } }
    const lessonsMin = p.lens[k].minutes;
    return { k, lessonsMin, gates, gatesN: gated.length, gatesAll: chs.filter((c) => c.gate || isDir(join(ROOT, c.folder, 'gate'))).length, sets, setsWritten, setsAll, total: lessonsMin + gates + sets };
  });
  const cell = (m) => (m ? fmtMinutes(m) : '—');
  // Once the path and its sets are all written, the table drops "written" (Phase 5).
  const done = pathDone(p) && rows.every((r) => r.setsWritten === r.setsAll);
  const setsHead = p.ex.steps.some((x) => x.kind === 'drills') ? 'Checkpoints, capstone and drills' : 'Checkpoints and capstone';
  return `<p class="lbl">Time budget, per lens</p><div class="table-wrap" tabindex="0" role="region" aria-label="Table: Time budget, per lens"><table class="budget"><caption class="vh">Generated time of everything ${pathDone(p) ? '' : 'written '}on ${escapeHtml(p.title)}: lessons, chapter gates, checkpoints and capstone, per lens</caption>` +
    `<thead><tr><th scope="col">Lens</th><th scope="col">Lessons</th><th scope="col">Gates</th><th scope="col">${setsHead}</th><th scope="col">${done ? 'Total' : 'Total written'}</th></tr></thead><tbody>` +
    rows.map((r) => `<tr class="l-${r.k}"><th scope="row">${LENS_NAME[r.k]}</th><td>${cell(r.lessonsMin)}</td><td>${cell(r.gates)} <span class="muted small">(${r.gatesN})</span></td><td>${cell(r.sets)} <span class="muted small">(${done ? r.setsAll : `${r.setsWritten} of ${r.setsAll} written`})</span></td><td><strong>${cell(r.total)}</strong></td></tr>`).join('') +
    `</tbody></table></div><p class="muted small">Every figure is a sum of the ${done ? '' : 'written '}parts’ own estimates; a gate counts once per chapter on the route, and its twin is an alternative. Pilots replace the estimates with measured times.</p>`;
}

/** "Start in your browser": chapter 00 when it is written, else the first written lesson. */
function browserStart() {
  const first = lessonById.get('00-01');
  if (first) return { href: first.href, label: 'Start in your browser', note: `Chapter 00 runs in your browser, with nothing to install.` };
  const l = lessons[0];
  if (!l) return null;
  return { href: l.href, label: 'Start in your browser', note: `Chapter 00, which needs no install, is being written. Lesson ${l.id} is ready: its labs run in this browser, and each practice item opens in the Lean playground.` };
}

function wayIn() {
  const q = (name, legend, opts) => `<fieldset class="wq" data-q="${name}"><legend>${legend}</legend>${opts.map(([v, t]) => `<label class="opt"><input type="radio" name="wq-${name}" value="${v}"> ${t}</label>`).join('')}</fieldset>`;
  const form = `<form class="way-in" hidden novalidate>` +
    q('code', 'How much do you program?', [['none', 'Rarely or never'], ['some', 'Now and then'], ['daily', 'Most days']]) +
    q('proof', 'How much do you write proofs?', [['none', 'Rarely or never'], ['some', 'I have taken a proofs course'], ['lots', 'It is my work or my study']]) +
    q('goal', 'What do you want most?', [['code', 'To verify code'], ['math', 'To formalize mathematics'], ['fuss', 'To understand what the fuss is about'], ['master', 'To master Lean itself']]) +
    q('hours', 'How many hours a week can you give it?', [['2', 'About 2'], ['4', 'About 4'], ['8', '8 or more']]) +
    `<p class="form-msg" role="status" aria-live="polite"></p></form><div class="way-out" aria-live="polite" hidden></div>`;
  const rows = [
    ['You program and want to verify code', 'software', 'Code'],
    ['You write proofs and want Mathlib soon', 'math-express', 'Math, with the fast lane'],
    ['You want to formalize mathematics from the ground up', 'math', 'Math or Both'],
    ['You want the idea, or you are new to both', 'essentials', 'Both'],
    ['You want to master Lean itself', 'mastery-software', 'your core path first'],
  ];
  const table = `<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Which way in"><table class="way-table"><thead><tr><th scope="col">If</th><th scope="col">Take</th><th scope="col">Lens</th></tr></thead><tbody>` +
    rows.map(([a, p, l]) => { const d = pathData().find((x) => x.name === p); return `<tr><td>${escapeHtml(a)}</td><td>${d ? `<a href="${d.href}">${escapeHtml(d.title)}</a>` : escapeHtml(p)}</td><td>${escapeHtml(l)}</td></tr>`; }).join('') + '</tbody></table></div>';
  return `<p>Answer four questions and the page suggests a path and a lens. Nothing you answer leaves this page; only a path and lens you choose to keep are saved, in this browser. The switch at the top of every page changes the lens at any time.</p>${form}` +
    `<details class="fold way-short"><summary><span class="fold-q">The short version, as a table</span></summary><div class="fold-body">${table}</div></details>` +
    `<p class="muted small">The lens changes which side notes open first and the order of the code and math examples. It never hides anything. Math lens times assume the fast lane where a path offers it.</p>`;
}

function personas() {
  return `<ul class="persona-grid">${(cfg.personas || []).map((x) => {
    const p = pathData().find((y) => y.name === x.path);
    return `<li class="persona" id="for-${escapeHtml(x.id)}"><h3>${escapeHtml(x.title)}</h3><p>${escapeHtml(x.line)}</p>` +
      (p ? `<p class="persona-go"><span class="lbl">Suggested</span> <a href="${p.href}">${escapeHtml(p.title)}</a>, ${LENS_NAME[x.lens]} lens <span class="muted small">· ${p.lens[x.lens].route.length} lessons</span></p>` : '') + '</li>';
  }).join('')}</ul>`;
}

function loopHtml() {
  const beats = [
    ['Predict', 'Commit to an answer and say how sure you are. A wrong guess is the point: the lesson starts from it.'],
    ['See', 'A lab or a real Lean run settles the question, with Lean’s own goals and messages.'],
    ['Reason', 'Why it happened, with one code example and one math example of the same idea.'],
    ['Prove', 'Exercises in the repository, checked by ./prove: Warm-up, Core, and more if you want it.'],
    ['Explain', 'Three short questions in your own words, including what your proof does not show.'],
  ];
  return `<ol class="loop">${beats.map(([a, b], k) => `<li><span class="loop-n" aria-hidden="true">${k + 1}</span><h3>${a}</h3><p>${escapeHtml(b)}</p></li>`).join('')}</ol>`;
}

function mapParts(opts = {}) {
  const shown = [];
  const coming = [];
  for (const p of PARTS) {
    const chs = chapters.filter((c) => partKey(c) === p.id && (!opts.only || [...c.entries.keys()].some((id) => opts.only.has(id))));
    if (!chs.length) continue;
    const rows = chs.map((c) => {
      const ids = [...c.entries.keys()].filter((id) => !opts.only || opts.only.has(id));
      const title = c.built ? `<a href="${c.href}">${titleHtml(c.title)}</a>` : `${titleHtml(c.title)} <span class="prep">in preparation</span>`;
      const built = c.built ? c.lessons.filter((l) => ids.includes(l.id)) : [];
      const planned = ids.filter((id) => !lessonById.has(id)).map((id) => ENTRY.get(id));
      const chPaths = [...new Set(ids.flatMap(pathsOf))];
      const plannedHtml = planned.length ? `<details class="planned"><summary>${built.length ? 'Lessons still planned' : 'The planned lessons'}</summary><ol class="lessons">${planned.map((l) =>
        `<li data-lesson="${l.id}" data-paths="${pathsOf(l.id).join(' ')}"${ESSENTIALS.has(l.id) ? ' data-essentials=""' : ''}><span class="row"><span class="lid">${l.id}</span><span class="lt">${titleHtml(l.title)}</span><span class="lm">${ESSENTIALS.has(l.id) ? '<span class="trk" title="Essentials"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span>' : ''}${l.lane === 'bridge' ? ` ${bridgeLabel(l.id)}` : l.lane && l.lane !== 'none' ? ` ${escapeHtml(l.lane)}` : ''}</span></span></li>`).join('')}</ol></details>` : '';
      return `<li class="ch${c.built ? '' : ' unbuilt'}" id="ch-${c.n}" data-paths="${chPaths.join(' ')}" data-lessons="${built.map((l) => l.id).join(' ')}"><div class="ch-row"><span class="num">${c.n}</span><div class="main">` +
        `<h3>${title}</h3>${built.length ? `<ol class="lessons">${built.map((l) => lessonRow(l, true)).join('')}</ol>` : ''}${plannedHtml}</div>` +
        `<ul class="facts"><li>${built.length ? `${built.length} of ${ids.length} written` : `${ids.length} planned`}</li>${built.length ? `<li>${fmtMinutes(minutesOf(built))} core</li>` : ''}<li>${escapeHtml(c.block || c.branch || '')}</li><li class="prog" data-prog></li></ul></div></li>`;
    }).join('');
    const head = `${escapeHtml(p.label)}${p.title ? `<span class="sub">${escapeHtml(p.title)}</span>` : ''}`;
    // A group with no written chapter goes into one "Coming next" block, closed by default (open-site-fixer §23).
    if (chs.some((c) => c.built)) shown.push(`<section class="sec part"><h2 class="label">${head}</h2><div class="body"><ol class="chapters">${rows}</ol></div></section>`);
    else {
      const planned = chs.reduce((n, c) => n + [...c.entries.keys()].filter((id) => !opts.only || opts.only.has(id)).length, 0);
      coming.push(`<details class="coming-g part"><summary><span class="coming-h">${escapeHtml(p.label)}</span> <span class="muted small">chapters ${chs[0].n}–${chs[chs.length - 1].n} · ${planned} lessons planned</span></summary><ol class="chapters">${rows}</ol></details>`);
    }
  }
  const next = coming.length ? `<section class="sec part coming" id="coming-next"><h2 class="label">Coming next<span class="sub">In preparation</span></h2><div class="body"><p>These chapters are being written. Each lists its planned lessons; their times appear once they are written.</p>${coming.join('')}</div></section>` : '';
  return shown.join('') + next;
}

/**
 * The home page's picture of the course: one real proof and the goals Lean shows after one of its
 * steps, both from generated data (site.json hero_example: { key, decl, anchor, lesson }).
 */
function heroExample() {
  const h = cfg.hero_example;
  if (!h) return '';
  const where = { file: 'site/site.json', line: 0 };
  const srcPath = leanSourcePath(h.key);
  const st = srcPath && existsSync(join(ROOT, 'generated', 'states', `${h.key}.json`)) ? loadStates(h.key, where) : null;
  const step = st ? stepAt(st.decls, h.anchor) : null;
  if (!step) return '';
  const lines = readRepo(srcPath).replace(/\r\n?/g, '\n').split('\n');
  const at = lines.findIndex((l) => new RegExp(`^theorem\\s+${h.decl}\\b`).test(l));
  if (at < 0) { report.error(where.file, 0, `hero_example: no theorem ${h.decl} in ${srcPath}`); return ''; }
  let end = at + 1;
  while (end < lines.length && lines[end].trim()) end++;
  const hl = highlightLabelled(lines.slice(at, end).join('\n'));
  const k = hl.labels.findIndex((x) => x && x.anchor === h.anchor);
  const code = splitHtmlLines(hl.html).map((l, i) => (i === k ? `<mark class="hx-cur">${l}</mark>` : l)).join('\n');
  const l = lessonById.get(h.lesson);
  return `<figure class="hero-x" aria-labelledby="hero-x-cap"><div class="code" data-lang="lean"><div class="codebar"><span class="code-lang">Lean</span><span class="code-src">${escapeHtml(srcPath)}</span></div><pre tabindex="0"><code>${code}</code></pre></div>` +
    `${goalsHtml(step.after, { label: `After ${step.tactic.split('\n')[0]}` })}` +
    `<figcaption id="hero-x-cap" class="muted small">A proof from ${l ? `<a href="${l.href}">lesson ${l.id}</a>` : 'the course'} and the goals Lean shows after the marked line, generated from Lean’s own output. Every proof state on this site is made that way.</figcaption></figure>`;
}

/** A generated course figure placed on a course page (the register's "page: home" placements). */
const homeFigure = (fid, caption) => (FIGURES.has(fid) ? renderFigure(null, fid, { caption }, { file: 'site/build.mjs', line: 0 }, { count: 0 }) : '');

/**
 * The lessons on the paths, planned and written. Experimental lessons are on no path (§12.10), so
 * they are counted apart: the stats, the course map (I38) and the path cards then agree (Phase 5:
 * the stats said 183 of 183 while the map said 182).
 */
function lessonCounts() {
  const onPaths = [...ENTRY.values()].filter((l) => l.experimental !== true);
  const written = onPaths.filter((l) => lessonById.has(l.id)).length;
  const experimental = ENTRY.size - onPaths.length;
  return { planned: onPaths.length, written, experimental, done: written === onPaths.length };
}
/** True when every lesson of every lens route of the path is written: its pages drop "written so far". */
const pathDone = (p) => LENSES.every((k) => p.lens[k].built.length === p.lens[k].route.length) && (p.variants || []).every((v) => LENSES.every((k) => v.lens[k].built.length === v.lens[k].route.length));

// Every generated time assumes the §3.2 reading speed; the home page and each path page say so
// (Phase 5: four walkers ran well over the stated times and judged themselves slow).
const TIME_NOTE = 'Times assume a reading speed of 200 words a minute. If this is your first programming or proof course, allow up to half as long again.';

function buildIndex() {
  const lc = lessonCounts();
  const written = lessons.length;
  const labsBuilt = cfg.labs.filter((l) => l.phase === 0).length;
  const expNote = lc.experimental ? `<span class="of"> + ${lc.experimental} experimental</span>` : '';
  const stats = `<dl class="stats"><div><dt>Chapters</dt><dd>${chapters.length}</dd></div>` +
    (lc.done ? `<div><dt>Lessons</dt><dd>${lc.planned}${expNote}</dd></div>` : `<div><dt>Lessons written</dt><dd>${lc.written}<span class="of"> of ${lc.planned}</span></dd></div>`) +
    `<div><dt>${lc.done ? 'Core time' : 'Core time written'}</dt><dd>${written ? about(minutesOf(lessons)) : '—'}</dd></div><div><dt>Labs in your browser</dt><dd>${labsBuilt}</dd></div></dl>`;
  const start = browserStart();
  const first = lessons[0];
  const resume = `<div class="resume" data-resume><p class="lbl">Where you are</p><p class="resume-line">${first ? `Start with <a href="${first.href}"><span class="lid">${first.id}</span> ${titleHtml(first.title)}</a>.` : 'The first lessons are being written.'}</p>` +
    `<p class="muted small">Progress stays in this browser. Nothing is sent anywhere. <a href="${url('progress')}">Your progress</a>.</p></div>`;
  const cta = `<p class="cta">${start ? `<a class="btn primary big" href="${start.href}">${start.label}</a>` : ''}<a class="btn big" href="#way-in">Choose your way in</a><a class="btn big" href="${url('start')}">Set up Lean</a></p>` +
    `<p class="cta-note muted small">${start ? `${escapeHtml(start.note)} ` : ''}Free, with no account. Lean runs on your machine or in Codespaces from chapter 01 on.${cfg.repo ? ` The exercises, the grader and every proof are in the <a href="${escapeHtml(cfg.repo)}">course repository on GitHub</a>.` : ''}</p>`;
  const opts = `<option value="">Every lesson</option>${pathData().map((p) => `<option value="${escapeHtml(p.name)}">${escapeHtml(p.title)}</option>`).join('')}`;
  const mapFig = homeFigure('I38', 'What you’re looking at: every lesson of the course, one dot each, grouped by part and branch, with the Essentials lessons filled in; the control below it shows one path at a time.');
  const mapIntro = `<p>Every chapter is listed${lc.done ? ', with its lessons' : '. Chapters still being written say so and list their planned lessons'}. <span class="trk"><span aria-hidden="true">◆</span> Essentials</span> marks the lessons of the shortest path. Every time shown is a sum of the ${lc.done ? '' : 'written '}lessons’ own estimates; no lesson’s core is planned for more than ${LESSON_CAP} minutes.</p>${stats}` +
    `${mapFig}<p class="map-filter" hidden><label class="mf-l" for="map-path">Show one path</label> <select id="map-path" class="btn tt-sel" data-filter="path">${opts}</select></p>`;
  const main = `<section class="hero"><div class="hero-t"><p class="kicker">A free course by ${escapeHtml(cfg.publisher)}</p><h1>Prove <em>It</em></h1><p class="subtitle">Hands-On Mastery of Theorem Proving in Lean 4</p>` +
    `<p class="tagline">${escapeHtml(cfg.tagline)}</p><p class="lede">${escapeHtml(cfg.sentence)}</p>${cta}${resume}</div>${heroExample()}</section>` +
    sec('How a lesson works', `<p>Every lesson follows the same loop, and none asks for more than ${LESSON_CAP} minutes of core work.</p>${loopHtml()}`, 'how') +
    sec('Who it is for', `<p>You need some programming in any language, or some proof-based mathematics. Not both: everything else is taught from zero, and every lesson explains its ideas for both backgrounds.</p>` +
      `<p>New to both? Take Essentials on the Both lens: chapters 01 and 02 teach programming from zero. If files, folders and the terminal are new to you too, read <a href="${url('computer')}">Your computer</a> first, with pictures for Windows and macOS.</p>${personas()}`, 'who') +
    sec('Choose your way in', wayIn(), 'way-in') +
    sec('Paths', `<p>Every learner takes the spine, chapters 00 to 12. Then one branch, then Mastery if you want it. Lesson counts are generated from the course data, and no lesson’s core is planned for more than ${LESSON_CAP} minutes${lc.done ? '' : '; times count only the lessons written so far'}.</p><p class="time-note muted small">${TIME_NOTE}</p>${homeFigure('I39', 'What you’re looking at: the spine every learner takes, the two branches after it, each ending in its capstone, and Mastery after a branch.')}<ol class="path-grid">${pathData().map(pathCard).join('')}</ol>`, 'paths') +
    sec('Course map', mapIntro, 'map') + mapParts();
  page({ path: BASE, title: cfg.title, description: cfg.blurb, bodyClass: 'is-index', main, head: pageCss + `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` });
}

/** /paths/ and /paths/<name>/: one path, its lessons in order, other branches hidden (§10.1). */
/** The drills row of a Mastery path: the drills page with its time once it is built; until then "in preparation", never a bare label. */
function drillsLink() {
  return SETS.drills.built ? `<a href="${SETS.drills.href}">The drills</a> <span class="muted small">· about ${fmtMinutes(SETS.drills.minutes)}</span>` : '<span class="prep">in preparation</span>';
}

/** A choice the reader can make (st.via), shown where a path has variants; course.js wires it. */
function viaPick(p) {
  return `<fieldset class="via-pick" data-via-for="${escapeHtml(p.name)}" hidden><legend>You come to this path through</legend>` +
    p.variants.map((v) => `<label class="opt"><input type="radio" name="via-${escapeHtml(p.name)}" value="${escapeHtml(v.via)}"> ${escapeHtml(v.title)}</label>`).join('') + '</fieldset>';
}
/**
 * A path with a `path_choice` (mastery-math): one route per base path, as the engine's variants.
 * The note gives each route's lessons, what the closure adds (the lessons a Mastery lesson
 * `requires` that the base path skipped) and the gates and checkpoints one route has and another
 * lacks; the switch records which one the reader takes (Mastery review, 2026-12-09).
 */
function variantsHtml(p) {
  const needs = (id) => [...ENTRY.values()].filter((e) => (e.requires || []).includes(id)).map((e) => e.id);
  const rows = p.variants.map((v, i) => {
    const closure = v.ex.steps.filter((s) => s.closure);
    const gatesOff = p.variants[0].gates.filter((c) => !v.gates.includes(c)).map((c) => c.n);
    const cps = (ex) => ex.steps.filter((s) => s.kind === 'checkpoint').map((s) => s.id);
    const cpOff = cps(p.variants[0].ex).filter((id) => !cps(v.ex).includes(id));
    return `<li><a href="${url('paths', v.via)}">${escapeHtml(v.title)}</a>: ${v.lens.both.route.length} lessons on the Both lens` +
      (closure.length ? `, of which ${closure.length} ${closure.length === 1 ? 'is' : 'are'} added by the closure before chapter 40, because a Mastery lesson builds on ${closure.length === 1 ? 'it' : 'them'}: ${closure.map((s) => `<span class="lid">${s.id}</span> (for ${needs(s.id).map((id) => `<span class="lid">${id}</span>`).join(', ')})`).join(', ')}` : '') +
      // the first route's times are the table under the box
      (gatesOff.length || cpOff.length ? `. Not on this route: ${[...gatesOff.map((n) => `gate ${n}`), ...cpOff].join(', ')}` : '') + `.${i ? lensTimes({ ...v, title: `${p.title}, through ${v.title}` }) : ''}</li>`;
  }).join('');
  const ways = ['', 'one', 'two', 'three', 'four'][p.variants.length] || String(p.variants.length);
  return `<aside class="callout"><p class="callout-h"><span class="g" aria-hidden="true">»</span>${ways[0].toUpperCase()}${ways.slice(1)} ways in</p><p>This path follows one of ${ways} core paths, then adds Mastery. ` +
    `A lesson the closure adds is a prerequisite of one Mastery lesson, not the whole of its chapter, so its chapter's gate is not part of the route. The counts and times below the box are for ${escapeHtml(p.variants[0].title)}; ` +
    `the course map at the bottom lists the lessons of every route.</p><ul class="plain">${rows}</ul>${viaPick(p)}</aside>`;
}

/** Lesson IDs as short runs: 09-01, 09-02, 09-03 becomes "09-01 to 09-03" (one chapter per run). */
function idRuns(ids) {
  const out = [];
  for (const id of ids) {
    const last = out[out.length - 1];
    const [c, n] = id.split('-');
    if (last && last.c === c && Number(n) === last.n + 1) { last.to = id; last.n++; } else out.push({ c, n: Number(n), from: id, to: id });
  }
  const lid = (id) => `<span class="lid">${id}</span>`;
  return out.map((r) => (r.from === r.to ? lid(r.from) : r.n - Number(r.from.split('-')[1]) === 1 ? `${lid(r.from)}, ${lid(r.to)}` : `${lid(r.from)} to ${lid(r.to)}`));
}
/**
 * What a path leaves out of the spine (chapters 00 to 12), for a path whose site.json entry sets
 * `list_skipped` (Phase 5: Mathematics express said "two fast-lane lessons in place of the
 * programming chapters" and did not say it also skips chapter 09, parts of 10 to 12 and CP2, to
 * which gates 10 and 11 point). Every list is computed from paths.json and the chapters.
 */
function spineSkipped(p) {
  if (!p.info.list_skipped) return '';
  const spine = chapters.filter((c) => Number(c.n) <= 12);
  const planned = spine.flatMap((c) => [...c.entries.values()]).filter((l) => l.experimental !== true && (l.lane || 'none') === 'none').map((l) => l.id);
  const off = planned.filter((id) => !p.all.has(id));
  const fastOn = (PATHS.math_fast_lane?.with || []).some((id) => p.all.has(id));
  const replaced = fastOn ? off.filter((id) => PATHS.math_fast_lane.replaces.includes(id)) : [];
  const skipped = off.filter((id) => !replaced.includes(id));
  const cps = Object.entries(PATHS.checkpoints || {}).filter(([, c]) => Number(c.after) <= 12).map(([id]) => id);
  const cpOff = cps.filter((id) => !p.ex.steps.some((s) => s.kind === 'checkpoint' && s.id === id));
  const gateOff = spine.filter((c) => c.gate && !p.gates.some((g) => g.n === c.n)).map((c) => c.n);
  if (!skipped.length && !replaced.length && !cpOff.length && !gateOff.length) return '';
  const items = [];
  if (replaced.length) items.push(`<li>Replaced by the fast lane (${PATHS.math_fast_lane.with.map((id) => `<span class="lid">${id}</span>`).join(', ')}): ${idRuns(replaced).join(', ')}.</li>`);
  if (skipped.length) items.push(`<li>Lessons not on this path: ${idRuns(skipped).join(', ')}.</li>`);
  if (gateOff.length || cpOff.length) items.push(`<li>Not on this path: ${[...gateOff.map((n) => `gate ${n}`), ...cpOff].join(', ')}. A gate's README that points to one of these is pointing past your path.</li>`);
  return `<p class="lbl">What this path leaves out of the spine</p><ul class="plain skipped">${items.join('')}</ul>`;
}

function buildPaths() {
  for (const p of pathData()) {
    const only = new Set(p.all);
    // Checkpoints and capstones link to their pages, with their generated time and whether their
    // grader has shipped (DECISIONS/open-capstone-essentials-integrator §3).
    const setLink = (kind, id) => {
      const x = kind === 'checkpoint' ? SETS.checkpoints.find((c) => c.id === id) : SETS.capstones.find((c) => c.name === id);
      const gid = kind === 'checkpoint' ? id : `capstone-${id}`;
      const pending = (cfg.graders_pending || []).includes(gid) ? ' <span class="prep">grader not available yet</span>' : '';
      return x && x.built ? `<a href="${x.href}">${escapeHtml(id)}</a> <span class="muted small">· about ${fmtMinutes(x.minutes)}</span>${pending}` : `${escapeHtml(id)} <span class="prep">in preparation</span>`;
    };
    // A checkpoint a path offers but does not require (paths_info.<name>.optional_checkpoints: CP1 on
    // Essentials, as chapter 07's README says), listed before the path's own steps (Phase 5).
    const optional = (p.info.optional_checkpoints || []).filter((id) => !p.ex.steps.some((s) => s.kind === 'checkpoint' && s.id === id)).map((id) => {
      // a course without that checkpoint (the test fixture) leaves the row out
      if (!PATHS.checkpoints?.[id]) { report.warn('site/site.json', 0, `paths_info.${p.name}.optional_checkpoints names ${id}, which site/paths.json does not define`); return ''; }
      return `<li><span class="lbl">Checkpoint, optional</span> ${setLink('checkpoint', id)}${PATHS.checkpoints?.[id]?.after ? ` <span class="muted">after chapter ${escapeHtml(PATHS.checkpoints[id].after)}; not required on this path</span>` : ''}</li>`;
    }).join('');
    const steps = optional + p.ex.steps.filter((s) => s.kind !== 'lesson').map((s) => `<li><span class="lbl">${s.kind === 'checkpoint' ? 'Checkpoint' : s.kind === 'capstone' ? (s.choice ? 'Capstone, one of' : 'Capstone') : 'Drills'}</span> ${s.kind === 'drills' ? drillsLink() : (s.choice || [s.id]).map((c) => setLink(s.kind, c)).join(' or ')}${s.kind === 'checkpoint' && PATHS.checkpoints?.[s.id]?.after ? ` <span class="muted">after chapter ${escapeHtml(PATHS.checkpoints[s.id].after)}</span>` : ''}</li>`).join('');
    const setMinutes = p.ex.steps.filter((s) => s.kind === 'checkpoint' || s.kind === 'capstone').reduce((n, s) => {
      const xs = (s.choice || [s.id]).map((c) => (s.kind === 'checkpoint' ? SETS.checkpoints.find((x) => x.id === c) : SETS.capstones.find((x) => x.name === c))).filter((x) => x && x.built);
      return n + (xs.length ? Math.max(...xs.map((x) => x.minutes)) : 0);
    }, 0) + (SETS.drills.built && p.ex.steps.some((x) => x.kind === 'drills') ? SETS.drills.minutes : 0);
    const setNote = setMinutes ? `<p class="muted small">The checkpoints and capstone${p.ex.steps.some((x) => x.kind === 'drills') ? ' and the drills' : ''}${pathDone(p) ? '' : ' written so far'} add about ${fmtMinutes(setMinutes)} to the lessons, the capstone’s documents included.</p>` : '';
    const budget = timeBudget(p);
    const fast = p.ex.fast ? `<aside class="callout"><p class="callout-h"><span class="g" aria-hidden="true">»</span>Math fast lane</p><p>On the Math lens, lessons ${PATHS.math_fast_lane.with.map((id) => `<span class="lid">${id}</span>`).join(' and ')} replace ${PATHS.math_fast_lane.replaces.map((id) => `<span class="lid">${id}</span>`).join(', ')}. Their predictions double as a placement check.</p></aside>` : '';
    const variantNote = p.variants.length ? variantsHtml(p) : '';
    const lensOnly = [...p.all].filter((id) => !LENSES.every((k) => p.lens[k].route.includes(id)));
    const lensNote = lensOnly.length ? `<p class="muted small">Not on every lens: ${lensOnly.map((id) => `<span class="lid">${id}</span> (${LENSES.filter((k) => p.lens[k].route.includes(id)).map((k) => LENS_NAME[k]).join(', ')})`).join('; ')}.</p>` : '';
    // paths_info.<name>.scope: what the path does not cover (mathematician review: the Mathematics
    // branch stops at sequence limits; linear algebra and calculus are elsewhere)
    const head = `<p class="lede">${escapeHtml(p.info.line || '')}</p>${p.info.for ? `<p>${escapeHtml(p.info.for)}</p>` : ''}${p.info.scope ? `<p class="scope"><strong>Scope.</strong> ${renderInline(p.info.scope, {})}</p>` : ''}` +
      `<p class="cta"><button type="button" class="btn primary" data-use-path="${escapeHtml(p.name)}" hidden>Make this my path</button> <span class="use-state muted" aria-live="polite"></span></p>`;
    // What each spine chapter buys on this path (site.json paths_info.<name>.payoffs: [chapter, line]);
    // lesson 00-05's :::from-code table carries the same lines (AUDIT-LOG/00.md).
    const payoffs = (p.info.payoffs || []).map(([n, line]) => {
      const c = chapters.find((x) => x.n === n);
      const name = c ? `${c.built ? `<a href="${c.href}">` : ''}<span class="lid">${escapeHtml(n)}</span> ${titleHtml(c.title)}${c.built ? '</a>' : ''}` : `<span class="lid">${escapeHtml(n)}</span>`;
      return `<tr><th scope="row">${name}</th><td>${renderInline(line, {})}</td></tr>`;
    }).join('');
    // The lesson that repeats the table must carry every row verbatim, so the two never drift.
    const echo = p.info.payoffs_lesson && lessonById.get(p.info.payoffs_lesson);
    if (p.info.payoffs_lesson && !echo) report.error('site/site.json', 0, `paths_info.${p.name}.payoffs_lesson names a missing lesson ${p.info.payoffs_lesson}`);
    if (echo) for (const [n, line] of p.info.payoffs || []) if (!echo.body.includes(`| ${n} | ${line} |`)) report.error(echo.file, 0, `the payoff row for chapter ${n} differs from site/site.json paths_info.${p.name}.payoffs; keep the two the same`);
    const payoffSec = payoffs ? sec('What each chapter buys you', `${p.info.payoffs_note ? `<p>${renderInline(p.info.payoffs_note, {})}</p>` : ''}<div class="table-wrap" tabindex="0" role="region" aria-label="Table: What each chapter buys you"><table><thead><tr><th scope="col">Chapter</th><th scope="col">What you can do after it</th></tr></thead><tbody>${payoffs}</tbody></table></div>`, 'payoffs') : '';
    const body = sec('This path', `${head}${variantNote}<p class="lbl">Lessons on the path, ${pathDone(p) ? '' : 'written so far, '}per lens${p.variants.length ? `, through ${escapeHtml(p.variants[0].title)}` : ''}</p>${lensTimes(p)}<p class="time-note muted small">${TIME_NOTE}</p>${lensNote}${fast}${spineSkipped(p)}${budget}` +
      (steps ? `<p class="lbl">Beyond the lessons</p><ul class="plain">${steps}</ul>${setNote}` : '') +
      // the reps whose lesson this path takes, optional practice (open-drills-integrator-requests §1)
      (() => {
        const reps = [...repsByLesson()].filter(([l]) => only.has(l)).flatMap(([l, rs]) => rs.map((r) => ({ ...r, l }))).sort((a, b) => a.id.localeCompare(b.id));
        return reps.length ? `<p class="lbl">Reps for the skills of this path</p><p class="muted small">Optional, about ten minutes each: ${reps.map((r) => `<a href="${url('drills')}#${escapeHtml(r.id)}">${escapeHtml(r.id)}</a> <span class="lid">${escapeHtml(r.l)}</span>`).join(', ')}.</p>` : '';
      })() +
      (/^mastery/.test(p.name) ? `<p><a href="${url('mastery')}#${escapeHtml(p.name)}">What Mastery asks for on this path</a>, item by item.</p>` : ''), 'about') + payoffSec + mapParts({ only });
    page({ path: p.href, title: `${p.title} · Paths · ${cfg.short}`, description: `${p.title}: ${p.info.line || ''}`, bodyClass: 'is-page is-path', head: pageCss,
      main: `<header class="sec hero-c"><p class="label">Path</p><div><p class="kicker"><a href="${url('paths')}">All paths</a></p><h1>${escapeHtml(p.title)}</h1></div></header>${body}` });
  }
  simplePage(url('paths'), 'Paths', 'Paths', sec('Choose', `<p>Every path starts with the spine. The ones below differ in where they go after it. Counts and times are generated from the course data.</p><ol class="path-grid">${pathData().map(pathCard).join('')}</ol>`) +
    sec('Not sure?', `<p>The <a href="${BASE}#way-in">four questions on the home page</a> suggest a path and a lens.</p>`), { description: 'The paths through the course, with generated lesson counts and times per lens.' });
}

function buildStart() {
  const p = join(ROOT, 'START.md');
  const src = existsSync(p) ? readFileSync(p, 'utf8') : readFileSync(join(SITE, 'pages', 'start.md'), 'utf8');
  const fm = parseFrontMatter(src);
  // GitHub renders README.md and START.md raw: once released, neither may say the course is being built.
  for (const doc of ['README.md', 'START.md']) if (existsSync(join(ROOT, doc))) lint.lintReleasedDoc(doc, readFileSync(join(ROOT, doc), 'utf8'), cfg.release_state, report);
  // Passages between <!-- build-phase --> markers describe the branch while it is built; the site
  // shows them only while site.json says release_state "build" (open-site-fixer §13).
  const phase = cfg.release_state === 'build';
  const body = fm.body.replace(/^<!--\s*build-phase\s*-->\s*\n([\s\S]*?)^<!--\s*\/build-phase\s*-->\s*$/gm, (all, inner) => (phase ? inner : '')).replace(/^<!--.*-->\s*$/gm, '');
  const html = renderDoc(body, existsSync(p) ? 'START.md' : 'site/pages/start.md', fm.bodyLine);
  // The three ways in, read off START.md's own "## Option N: …" sections, so the cards never drift from the guide.
  const options = [...body.matchAll(/^##\s+(Option\s+\d+:\s*(.+?))\s*\n+([^\n#][^\n]*)/gm)].map((m) => ({ id: slugify(stripInline(m[1])), title: m[2].charAt(0).toUpperCase() + m[2].slice(1), first: m[3] }));
  // The cards are a summary that links to the guide's own sections; the steps are told once, below.
  const cards = options.length ? `<ol class="path-grid ways">${options.map((o, k) => `<li class="path-card"><p class="lbl">Way ${k + 1}</p><h3><a href="#${escapeHtml(o.id)}">${renderInline(o.title, {})}</a></h3></li>`).join('')}</ol>` : '';
  const start = browserStart();
  const before = `<p>${start ? `${escapeHtml(start.note)} <a href="${start.href}">Open it</a>.` : ''} Every Essentials practice item also has an ungraded browser version in the Lean playground, so you can install Lean only when a gate asks for <code>./prove</code>.</p>` +
    `<p>From chapter 01 on, pick one way in. Each ends with <code>./prove doctor</code> (on Windows, <code>.\\prove.cmd doctor</code>) printing “Ready.”</p>${cards}` +
    `<p class="muted small">New to files, folders and the terminal? <a href="${url('computer')}">Your computer</a> explains them first, for Windows and macOS.</p>`;
  simplePage(url('start'), 'Start', 'Set up Lean', sec('Before you install', before, 'before') + sec('The guide', html, 'guide'),
    { description: 'Codespaces, the dev container, or a local install, then ./prove doctor.', lede: 'Chapter 00 needs nothing installed. From chapter 01 on, Lean runs on your machine or in Codespaces, pinned to one exact version.' });
}

/** "first in 05-04" with links to built lessons and the path that introduces it, if only one does. */
function firstsHtml(firsts) {
  if (!firsts.length) return '<span class="muted">not scheduled yet</span>';
  return 'first in ' + firsts.map((f) => {
    const l = lessonById.get(f.lesson);
    const id = l ? `<a href="${l.href}">${f.lesson}</a>` : `<span class="lid">${f.lesson}</span>`;
    return f.paths.length ? `${id} <span class="muted">(${f.paths.map(escapeHtml).join(', ')})</span>` : id;
  }).join(', ');
}

/** Registry entries grouped under the chapter of their earliest introducing lesson. */
function byChapter(entries, row) {
  const groups = new Map();
  for (const e of entries) {
    const n = e.firsts[0]?.lesson.slice(0, 2) || '—';
    if (!groups.has(n)) groups.set(n, []);
    groups.get(n).push(e);
  }
  return [...groups].sort((a, b) => a[0].localeCompare(b[0])).map(([n, es]) => {
    const c = chapters.find((x) => x.n === n);
    const h = c ? `${c.built ? `<a href="${c.href}">` : ''}Chapter ${n} · ${titleHtml(c.title)}${c.built ? '</a>' : ''}` : 'Not scheduled yet';
    return `<h3 class="reg-ch">${h}</h3><ul class="plain reg">${es.map(row).join('')}</ul>`;
  }).join('');
}

/** Registry text is prose a learner reads on the reference page: the prose lint reads it too (warnings). */
function lintRegistryProse() {
  const seen = new Set();
  for (const e of [...TACTICS.entries.values(), ...CONSTRUCTS.notation, ...CONSTRUCTS.constants.values()]) {
    const r = new lint.Report();
    lint.lintProse(e.source, ['meaning', 'territory', 'fails', 'reading'].map((k) => e[k] || '').filter(Boolean).join('\n\n'), 1, r);
    for (const x of r.errors) { const msg = `entry ${e.id}: ${x.msg}`; if (!seen.has(msg)) { seen.add(msg); report.warn(e.source, 0, msg); } }
  }
}

/**
 * The glossary (open-site-fixer §24): every term a lesson defines in bold, with the sentence that
 * defines it, from the first lesson in course order. A sentence defines a bold term when the term
 * is followed by "is", "are", "means", a colon or a comma, or when the sentence ends "is … **term**".
 */
function glossaryEntries() {
  const out = new Map();
  for (const L of lessons) {
    const prose = L.body.replace(/^```[\s\S]*?^```/gm, '').replace(/^---[\s\S]*?^---/m, '');
    for (const para of prose.split(/\n\s*\n/)) {
      const p = para.trim();
      if (!p || /^(:::|\||#|<!--|>)/.test(p)) continue;
      const text = p.replace(/\s*\n\s*/g, ' ');
      for (const se of text.split(/(?<=[.!?])\s+(?=[A-Z*`])/)) {
        if (/\?$/.test(se) || /\{\{(?!lesson\s)/.test(se)) continue;
        for (const m of se.matchAll(/\*\*([^*]{2,40})\*\*/g)) {
          const raw = m[1];
          // A term is a word or a short phrase, not a bold question or label.
          if (!/^[\p{L}\p{N} `'_.-]+$/u.test(raw) || raw.trim().split(/\s+/).length > 4) continue;
          const after = se.slice(m.index + m[0].length);
          const before = se.slice(0, m.index);
          const defines = /^\s+(is|are|means)\b/.test(after) || /^\s*[:,]\s+\S/.test(after) || (/\bis\s+(called\s+)?(Lean's\s+|a\s+|an\s+|the\s+)?$/.test(before) && /^\s*[.:]?\s*$/.test(after));
          if (!defines) continue;
          const key = raw.replace(/`/g, '').toLowerCase().trim();
          if (out.has(key)) continue;
          out.set(key, { term: raw.replace(/`/g, ''), code: /`/.test(raw), text: se.replace(/\{\{lesson\s+(\d\d-\d\d)\}\}/g, 'lesson $1'), lesson: L });
        }
      }
    }
  }
  // A plural whose singular is defined is the same entry.
  for (const k of [...out.keys()]) if (/s$/.test(k) && [k.slice(0, -1), k.replace(/es$/, ''), k.replace(/ses$/, 'sis')].some((x) => x !== k && out.has(x))) out.delete(k);
  return [...out.values()].sort((a, b) => a.term.toLowerCase().localeCompare(b.term.toLowerCase()));
}
function glossaryHtml() {
  const es = glossaryEntries();
  if (!es.length) return '<p class="muted">No lesson defines a term in bold yet.</p>';
  return `<p class="muted small">Every term a lesson defines in bold, with the sentence that defines it and the lesson it comes from. Generated from the lessons.</p><dl class="glossary">${es.map((e) => {
    const id = `g-${e.term.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '-').replace(/^-|-$/g, '')}`;
    return `<div id="${escapeHtml(id)}"><dt>${e.code ? `<code>${escapeHtml(e.term)}</code>` : escapeHtml(e.term)}</dt><dd>${renderInline(e.text, { file: e.lesson.file, link: resolveLink })} <span class="taught">from <a href="${e.lesson.href}">${e.lesson.id}</a></span></dd></div>`;
  }).join('')}</dl>`;
}

function buildReference() {
  lintRegistryProse();
  const uni = `<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Glyphs and their input"><table class="ops"><caption>Glyph, what to type in the editor, and how to read it aloud</caption><thead><tr><th scope="col">Glyph</th><th scope="col">Type</th><th scope="col">Read aloud as</th></tr></thead><tbody>` +
    UNICODE.map(([g, ab, say, note]) => `<tr><td class="glyph" aria-hidden="true">${escapeHtml(g)}</td><td><code>${escapeHtml(ab)}</code></td><td>${escapeHtml(say)}${note ? `<span class="taught">${escapeHtml(note)}</span>` : ''}</td></tr>`).join('') + '</tbody></table></div>';
  const tacs = [...TACTICS.entries.values()];
  const sources = (xs) => [...new Set(xs.map((e) => e.source))].map((f) => `<code class="path">${escapeHtml(f)}</code>`).join(' and ');
  const tacHtml = tacs.length ? `<p class="muted small">Generated from ${sources(tacs)} and the schedule. Each entry says what the tactic does, where it works, the lesson that introduces it on each path, and how it usually fails. A tactic may be used from its first lesson on (§3.7).</p>` +
    byChapter(tacs, (e) => `<li class="reg-e" id="${anchorOf('tactic', e.id)}"><p class="reg-h"><code>${codeGlyphs(e.display)}</code>${e.forms.length ? ` <span class="muted small">forms: ${e.forms.map((f) => `<code>${codeGlyphs(f)}</code>`).join(', ')}</span>` : ''} <span class="taught">${firstsHtml(e.firsts)}</span></p>` +
      `${e.meaning ? `<p class="reg-m">${glyphs(e.meaning)}</p>` : ''}${e.territory || e.fails ? `<p class="reg-x">${e.territory ? `<span class="lbl">Works on</span> ${glyphs(e.territory)}` : ''}${e.territory && e.fails ? '<br>' : ''}${e.fails ? `<span class="lbl">Fails with</span> ${glyphs(e.fails)}` : ''}</p>` : ''}</li>`)
    : '<p class="muted">The tactic registry has not been generated yet.</p>';
  const conRow = (anchor, e) => `<li class="reg-e" id="${anchor}"><p class="reg-h"><code>${codeGlyphs(e.display)}</code>${e.reading ? ` <span class="reg-r">read “${glyphs(e.reading)}”</span>` : ''} <span class="taught">${firstsHtml(e.firsts)}</span></p>` +
    `${e.meaning ? `<p class="reg-m">${glyphs(e.meaning)}</p>` : ''}${e.type ? `<p class="reg-x"><code>${codeGlyphs(e.type)}</code></p>` : ''}</li>`;
  const notation = CONSTRUCTS.notation;
  const consts = [...CONSTRUCTS.constants.entries()];
  const conHtml = notation.length + consts.length
    ? `<p class="muted small">Generated from ${sources([...notation, ...consts.map(([, e]) => e)])} and the schedule.</p>` +
      `<h3 id="notation">Notation, binders and commands</h3>${byChapter(notation, (e) => conRow(anchorOf('construct', e.id), e))}` +
      `<h3 id="library-names">Library names</h3><p class="muted small">Each name is checked against the pinned Lean when its registry entry is generated. The <code>#check</code> card that shows its type is in the lesson that introduces it.</p>` +
      byChapter(consts.map(([name, e]) => ({ ...e, display: name })), (e) => conRow(anchorOf('name', e.display), e))
    : '<p class="muted">The construct registry has not been generated yet.</p>';
  const lessonLinks = (ids) => ids.map((id) => lessonById.get(id) ? `<a href="${lessonById.get(id).href}">${id}</a>` : `<span class="lid">${id}</span>`).join(', ');
  // A placement is a lesson, or a checkpoint part ("CP1 (paper item)"); a note says revisit or preview.
  const placementLinks = (pls) => pls.filter(Boolean).map((p) => {
    const note = p.note ? ` <span class="muted">(${escapeHtml(p.note)})</span>` : '';
    if (p.lesson) return lessonLinks([String(p.lesson)]) + note;
    if (p.checkpoint) { const c = SETS.checkpoints.find((x) => x.id === p.checkpoint && x.built); return `${c ? `<a href="${c.href}">${escapeHtml(p.checkpoint)}</a>` : `<span class="lid">${escapeHtml(p.checkpoint)}</span>`}${note}`; }
    if (p.capstone) { const c = SETS.capstones.find((x) => x.name === p.capstone && x.built); return `${c ? `<a href="${c.href}">${escapeHtml(p.capstone)} capstone</a>` : escapeHtml(p.capstone)}${note}`; }
    return '';
  }).filter(Boolean).join(', ');
  const mis = `<ol class="mis">${[...MISCONCEPTIONS.values()].sort((a, b) => Number(a.id.slice(1)) - Number(b.id.slice(1))).map((m) =>
    `<li id="${m.id.toLowerCase()}"><span class="lid">${m.id}</span> ${glyphs(m.belief)} <span class="taught">${glyphs(m.truth)} · ${placementLinks(m.placements || [])}</span></li>`).join('')}</ol>`;
  // Chapter-local tags (chapter.json local_tags: { tag, lesson, belief, truth }).
  const local = chapters.flatMap((c) => (c.local_tags || []).filter((t) => t && typeof t === 'object').map((t) => ({ ...t, ch: c })));
  const localHtml = local.length ? `<h3 id="local-tags">Chapter tags</h3><p class="muted small">Narrower beliefs a single chapter tests in its predictions.</p><ul class="plain">${local.map((t) =>
    `<li id="tag-${escapeHtml(t.tag)}"><code>${escapeHtml(t.tag)}</code> ${renderInline(t.belief || '', { file: `${t.ch.folder}/chapter.json` })} <span class="taught">${renderInline(t.truth || '', { file: `${t.ch.folder}/chapter.json` })}${t.lesson ? ` · ${lessonLinks([String(t.lesson)])}` : ''}</span></li>`).join('')}</ul>` : '';
  // ai/TAXONOMY.md is the one source of the tags' meanings (AUTHORING §4.11); site.json lists the same tags
  const taxSrc = existsSync(join(ROOT, 'ai', 'TAXONOMY.md')) ? parseTaxonomy(readFileSync(join(ROOT, 'ai', 'TAXONOMY.md'), 'utf8')) : [];
  for (const pr of taxSrc.length ? taxonomyProblems(taxSrc, cfg.ai_tags) : []) report.error('ai/TAXONOMY.md', 0, pr);
  const taxBy = new Map(taxSrc.map((e) => [e.tag, e]));
  const tax = taxSrc.length
    ? `<p>Each tag names what is wrong with an assistant's output, or that nothing is. The source is <code class="path">ai/TAXONOMY.md</code>.</p><dl class="tags">${cfg.ai_tags.map((t) => { const e = taxBy.get(t); return `<dt id="tag-${t}"><code>${t}</code> <span class="muted small">${escapeHtml(e?.group || '')}</span></dt><dd>${renderInline(e?.meaning || '', {})}${e?.example ? `<br><span class="muted small">${renderInline(e.example, {})}</span>` : ''}</dd>`; }).join('')}</dl>`
    : `<ul class="tags">${cfg.ai_tags.map((t) => `<li><code>${t}</code></li>`).join('')}</ul>`;
  const toc = `<nav class="toc" aria-label="On this page"><a href="#glossary">Glossary</a><a href="#unicode">Unicode</a><a href="#workbench">Workbench</a><a href="#ask-for-help">Asking for help</a><a href="#tactics">Tactics</a><a href="#constructs">Constructs</a><a href="#misconceptions">Misconceptions</a><a href="#taxonomy">AI taxonomy</a></nav><p class="muted small">What the course does not cover, and where to go for it: <a href="${url('coverage')}">Coverage and where next</a>.</p>`;
  simplePage(url('reference'), 'Reference', 'Reference', sec('Contents', toc) + sec('Glossary', glossaryHtml(), 'glossary') + sec('Unicode', uni, 'unicode') + sec('Workbench', workbenchCard(null), 'workbench') + sec('Asking for help', helpCard(), 'ask-for-help') + sec('Tactics', tacHtml, 'tactics') + sec('Constructs', conHtml, 'constructs') +
    sec('Misconceptions', mis + localHtml, 'misconceptions') + sec('AI taxonomy', tax, 'taxonomy'),
  { description: 'Glossary, Unicode input and readings, tactics, constructs, misconceptions and the AI taxonomy.', lede: escapeHtml(cfg.sentence) });
}

/**
 * A lab no built lesson uses yet: name the lessons that will (site.json `planned`, lesson IDs), else
 * the chapters whose chapter.json lists it, instead of a bare "not used" (open-engine-branches §4).
 */
function plannedHtml(l) {
  const lessonsFor = (l.planned || []).map((id) => {
    const w = lessons.find((x) => x.id === id);
    const e = ENTRY.get(id);
    if (w) return `<a href="${w.href}"><span class="lid">${w.id}</span> ${titleHtml(w.title)}</a>`;
    return e ? `<span class="lid">${id}</span> ${titleHtml(e.title)} <span class="muted">(in preparation)</span>` : null;
  }).filter(Boolean);
  if (lessonsFor.length) return `<p class="muted">Not in a built lesson yet. It is planned for ${lessonsFor.join(', ')}.</p>`;
  const chs = chapters.filter((c) => (c.labs || []).includes(l.name));
  if (chs.length) return `<p class="muted">Not in a built lesson yet. ${chs.map((c) => `<a href="${c.href}">Chapter ${c.n}</a>`).join(', ')} plan${chs.length === 1 ? 's' : ''} it.</p>`;
  return '<p class="muted">Not used by a built lesson yet.</p>';
}

function buildLabsPage() {
  // One card per lab: what it does, a preview (the "What you're looking at" line of its first use,
  // Essentials first), three featured lessons, and every lesson behind a disclosure (open-site-fixer §23).
  const rows = cfg.labs.map((l) => {
    const used = lessons.filter((x) => x.fm.lab === l.id || (x.directives || []).some((d) => d.name === 'lab' && d.args.pos[0] === l.id));
    const parts = String(l.tier).split('+').map((t) => t.trim());
    const said = [parts.includes('A') && 'shows data Lean produced at build time', parts.includes('B') && 'computes in your browser, and every shipped example is checked by Lean in CI', parts.includes('local file') && 'reads a proof-state file you choose, in your browser'].filter(Boolean);
    const featured = [...used.filter((x) => ESSENTIALS.has(x.id)), ...used.filter((x) => !ESSENTIALS.has(x.id))].slice(0, 3);
    const firstUse = featured[0] && (featured[0].directives || []).find((d) => d.name === 'lab' && d.args.pos[0] === l.id);
    const preview = firstUse && firstUse.args.kv.caption ? `<p class="lab-preview"><span class="lbl">In <a href="${featured[0].href}#lab-1">${featured[0].id}</a></span> ${renderInline(String(firstUse.args.kv.caption).replace(/^What you['’]re looking at:\s*/, ''), { file: featured[0].file })}</p>` : '';
    const link = (x) => `<li><a href="${x.href}"><span class="lid">${x.id}</span> ${titleHtml(x.title)}</a></li>`;
    return `<li class="lab-card" id="${l.id}"><h3>${escapeHtml(l.name)}</h3>${l.line ? `<p>${glyphs(l.line)}</p>` : ''}<p class="muted small">${escapeHtml(said.join('; ').replace(/^./, (c) => c.toUpperCase()))}.${l.phase > 0 ? ' In preparation.' : ''}</p>${preview}` +
      (used.length ? `<p class="lbl">Try it in</p><ul class="plain lab-feat">${featured.map(link).join('')}</ul>${used.length > featured.length ? `<details class="fold"><summary><span class="fold-q">All ${used.length} lessons that use it</span></summary><div class="fold-body"><ul class="plain">${used.map(link).join('')}</ul></div></details>` : ''}`
        : plannedHtml(l)) + '</li>';
  }).join('');
  simplePage(url('labs'), 'Labs', 'Labs', sec('All labs', `<p>Every lab shows data that Lean produced at build time, or computes something small that CI checks against Lean. ${LAB_NOTE}</p><ul class="labs-list">${rows}</ul>`),
    { description: 'The in-browser labs and the lessons that use them.' });
}

function buildReview() {
  const all = lessons.flatMap((l) => l.cards.map((c) => ({ ...c, lesson: l })));
  const list = all.length ? all.map((c) => renderCard(c)).join('') : '<p class="muted">No cards yet.</p>';
  simplePage(url('review'), 'Review', 'Spaced review',
    sec('Today', `<div id="review-app" class="review-app" data-cards="${BASE}assets/data/cards.json"><p class="muted">The review queue needs JavaScript. Every card is listed below.</p></div>`) +
    sec('All cards', `<div class="cards-all">${list}</div>`),
    { lede: 'Cards come back after 1, 3, 7 and 21 days. Rate each one honestly; there are no streaks.', description: 'Spaced review of the course cards.' });
}

function buildProgress() {
  const html = `<div id="progress-app" class="progress-app" data-course="${BASE}assets/data/course.json"><p class="muted">Progress lives in this browser and needs JavaScript to show. Nothing is sent anywhere.</p></div>`;
  simplePage(url('progress'), 'Progress', 'Your progress', sec('Overview', html + (pathData().some((p) => /^mastery/.test(p.name)) ? `<p class="muted small">On a Mastery path, <a href="${url('mastery')}">the mastery page</a> lists every gate, checkpoint, capstone and drill the path asks for.</p>` : '')) +
    sec('Your data', `<p>Everything on this page is stored in this browser only, under one key. You can export it, import it on another machine, or erase it. Erasing removes this course’s data and nothing else.</p>` +
      `<div class="data-tools" hidden><p><button type="button" class="btn" data-action="export">Export progress</button> <button type="button" class="btn danger" data-action="erase">Erase progress</button></p>` +
      `<label class="paste-l" for="import-text">Paste a line from <code>./prove progress</code> or an exported file</label><textarea id="import-text" rows="3" spellcheck="false"></textarea>` +
      `<p><button type="button" class="btn" data-action="import">Import</button> <label class="filebtn btn">Import a file<input type="file" accept=".json,application/json" data-action="import-file"></label></p>` +
      `<p class="data-msg" role="status" aria-live="polite"></p></div>`, 'data'),
  { lede: 'Shown, never gated. Verdicts come from ./prove on your machine; this page only records them.', description: 'Lessons, predictions, calibration, gates and spaced review, stored only in your browser.', bodyClass: 'is-page is-progress' });
}

/* ------------------------------------------------------------------ */
/* Checkpoints and capstones (§10.1; DECISIONS/open-CP1-integrator-requests §1,                     */
/* open-capstone-essentials-integrator §3)                                                         */
/* ------------------------------------------------------------------ */

/** Course-written task files a set's page renders; fixtures (PR.md, code) and solutions/ never. */
const TASK_FILES = ['README.md', 'QUESTIONS.md', 'PROBES.md', 'REVIEW.md'];

function readDoc(relPath) {
  const p = join(ROOT, relPath);
  if (!existsSync(p)) return null;
  const fm = parseFrontMatter(readFileSync(p, 'utf8'));
  fm.errors.forEach((e) => report.error(relPath, e.line, e.msg));
  const title = (/^#\s+(.+?)\s*$/m.exec(fm.body) || [])[1] || relPath;
  return { file: relPath, fm: fm.data || {}, body: fm.body, bodyLine: fm.bodyLine, title };
}

/** The parts of a set: every course-written task file below its folder (one level of nesting), in folder order. */
function setParts(folder) {
  const out = [];
  const walk = (rel0, depth) => {
    for (const e of ls(join(ROOT, rel0))) {
      const r = `${rel0}/${e}`;
      if (!isDir(join(ROOT, r))) continue;
      if (['templates', 'worked', 'impl', 'contract', 'attempt', 'audit-fixtures'].includes(e) && depth > 0) continue;
      for (const f of TASK_FILES) { const d = readDoc(`${r}/${f}`); if (d) out.push({ ...d, dir: r, depth }); }
      if (depth < 2) walk(r, depth + 1);
    }
  };
  walk(folder, 0);
  return out;
}

/** "Graded by ./prove check …", or "grader not available yet" while site.json lists the set as pending. */
const graderLine = (id, cmd) => ((cfg.graders_pending || []).includes(id)
  ? `<span class="prep">grader not available yet</span> <span class="muted small">(<code>${escapeHtml(cmd)}</code> lands with the engine)</span>`
  : `<code>${escapeHtml(cmd)}</code>`);

/**
 * A part's anchor: its front-matter id, else the set's id and the part's folder below the set
 * (CP1-review), the shape `./prove url` prints for it (open-site-fixer §12).
 */
const partId = (d, setId, folder) => String(d.fm.id || (setId && folder && d.dir.startsWith(`${folder}/`) ? `${setScope(setId, folder)}-${d.dir.slice(folder.length + 1)}` : d.dir)).replace(/[^\w-]+/g, '-');
/**
 * The scope the engine writes in a set's item IDs: the set folder's prefix (`CP3M-after-33` gives
 * `CP3M`, as Common.setScope? reads it), not the paths key `CP3-M` (DECISIONS/open-CP3M-requests §2).
 */
function setScope(setId, folder) {
  const head = String(folder).split('/').pop().split('-')[0];
  return /^(CP\d+[SM]?|D\d+)$/.test(head) ? head : setId;
}

function partsHtml(parts, opts = {}) {
  return `<ul class="plain set-parts">${parts.map((d) => {
    const mins = Number.isInteger(d.fm.minutes) ? `${d.fm.minutes} min` : 'no time in its front matter';
    const pid = partId(d, opts.setId, opts.folder);
    const html = renderDoc(d.body, d.file, d.bodyLine, { doc: true, idPrefix: `${pid}-`, figures: opts.figures });
    const hints = opts.hints && d.fm.id && opts.hints.hints.has(`${d.fm.id} hint 1`) ? hintsBlock(hintLadder(opts.hints, d.fm.id)) : '';
    // a title that starts with the part's id ("rep-01: intro, exact and apply") shows the id once
    const id = String(d.fm.id || '');
    const title = id && String(d.title).startsWith(id) ? String(d.title).slice(id.length).replace(/^\s*[:·]\s*/, '') : String(d.title);
    // a checkpoint's transfer probes (§5.3 item 5): the reader may note each result here, in this browser
    const probes = opts.probes && /\/transfer$/.test(d.dir) ? (d.body.match(/^##\s+Probe\s+\d+\s*$/gm) || []).length : 0;
    const rec = probes ? `<div class="probe-rec" data-probes="${escapeHtml(opts.probes)}" data-n="${probes}" hidden></div>` : '';
    return `<li class="set-part" id="${escapeHtml(pid)}"><p><span class="lid">${escapeHtml(id)}</span> ${titleHtml(title || d.title)} <span class="muted small">· ${mins} · <code class="path">${escapeHtml(d.file)}</code></span></p>` +
      `<details class="fold"><summary><span class="fold-q">Read the task</span></summary><div class="fold-body">${html}</div></details>${rec}${hints}</li>`;
  }).join('')}</ul>`;
}

// partsMinutes (lib/sets.mjs): the sum of the parts' front matter; twins, and a set's software/ and
// math/ variants, are alternatives.

/**
 * A set's parts in the order its README names them (the first `` `folder/…` `` mention of each
 * part's folder in the README's table of parts), so the page lists them in the order to do them; a
 * part the README does not name keeps folder order, after the named ones (CP3-S round 1).
 */
function readmeOrder(parts, folder, body) {
  // the table rows when the README has a table of parts, else its whole text
  const rows = body.split('\n').filter((l) => l.startsWith('|')).join('\n');
  const text = rows.includes('`') ? rows : body;
  // a part's folder as the README writes it: below the set folder (`spec/`), or in full (a drill's
  // math variant, `math/drills/mastery/D1/math/`, sits in the math package)
  const at = (d) => {
    const keys = [d.dir.startsWith(`${folder}/`) ? d.dir.slice(folder.length + 1) : null, d.dir].filter(Boolean);
    const is = keys.map((k) => text.indexOf('`' + k + '/')).filter((i) => i >= 0);
    return is.length ? Math.min(...is) : Infinity;
  };
  return parts.map((d, i) => [at(d), i, d]).sort((a, b) => (a[0] - b[0]) || (a[1] - b[1])).map((x) => x[2]);
}

const SETS = { checkpoints: [], capstones: [], drills: { built: false } };

/** "after chapter 12 · ", unless the checkpoint's title already says it ("Checkpoint 2: after chapter 12"). */
const afterNote = (c) => {
  const after = String(c.def.after || '');
  return !after || new RegExp(`after chapter ${after}\\b`, 'i').test(String(c.title)) ? '' : `after chapter ${escapeHtml(after)} · `;
};

function buildCheckpoints() {
  for (const [id, def] of Object.entries(PATHS.checkpoints || {})) {
    const readme = def.folder ? readDoc(`${def.folder}/README.md`) : null;
    if (!readme) { SETS.checkpoints.push({ id, def, built: false }); continue; }
    const parts = readmeOrder(setParts(def.folder), def.folder, readme.body);
    const { minutes, untimed } = partsMinutes(parts);
    const href = url('checkpoints', id);
    SETS.checkpoints.push({ id, def, built: true, href, title: readme.title, minutes, parts: parts.map((d) => partId(d, id, def.folder)) });
    // A checkpoint's time is generated only: its README quotes it with {{time CPn}}, never a typed total (open-CP3M-requests §9).
    if (readme.fm.minutes !== undefined) report.error(readme.file, 1, `a checkpoint README has no minutes in its front matter: the page's time is the sum of the parts' own estimates, and the README quotes it with {{time ${id}}}`);
    const variants = parts.some((d) => /\/(software|math)$/.test(d.dir));
    const timeLine = `${fmtMinutes(minutes)}, the sum of the parts’ own estimates${variants ? ', one variant of each part that has a software and a math variant' : ''}${untimed.length ? ` (${untimed.map((d) => `<code class="path">${escapeHtml(d.file)}</code>`).join(', ')} has none)` : ''}`;
    // A timed checkpoint (CP4, paths.json `timed_minutes`): the clock starts with `--start`, which
    // records the time for the learner only; nothing is graded on time (CURRICULUM §4.8).
    const timed = Number.isInteger(def.timed_minutes) ? `<li>Timed: ${fmtMinutes(def.timed_minutes)}, from <code>./prove check --checkpoint ${escapeHtml(id.replace(/^CP/, ''))} --start</code>, which records the start time for your own timing only</li>` : '';
    if (timed && minutes > def.timed_minutes) report.warn(readme.file, 1, `the parts' own estimates add up to ${minutes} minutes, more than the ${def.timed_minutes} minutes the checkpoint is timed at (site/paths.json)`);
    const body = renderDoc(readme.body, readme.file, readme.bodyLine, { doc: true });
    const head = `<ul class="meta"><li>After chapter ${escapeHtml(String(def.after || readme.fm.after || ''))}</li><li>Time: ${timeLine}</li>${timed}<li>${graderLine(id, `./prove check --checkpoint ${id.replace(/^CP/, '')}`)}</li></ul>` +
      `<p class="muted small">Every part is checked on your machine by <code>./prove</code>. This page shows the task text only; the answer keys stay in <code class="path">solutions/</code>, which you open only after a part is finished.</p>`;
    simplePage(href, 'Checkpoint', readme.title, sec('About', head + body, 'about') + sec('The parts', partsHtml(parts, { setId: id, folder: def.folder, probes: id }), 'parts') + setPager('checkpoint', id),
      { description: `${id}: ${readme.title}. The task text of every part, with a generated time.` });
  }
  simplePage(url('checkpoints'), 'Checkpoints', 'Checkpoints', sec('All checkpoints', `<p>A checkpoint mixes questions from several chapters, so it tests what you can do when nothing tells you which chapter a question comes from.</p><ul class="plain">${SETS.checkpoints.map((c) =>
    `<li><span class="lid">${escapeHtml(c.id)}</span> ${c.built ? `<a href="${c.href}">${titleHtml(c.title)}</a> <span class="muted small">· ${afterNote(c)}${fmtMinutes(c.minutes)}</span>` : `after chapter ${escapeHtml(String(c.def.after || ''))} <span class="prep">in preparation</span>`}</li>`).join('')}</ul>`),
  { description: 'The checkpoints of the course and where each sits on the paths.' });
}

/** Minutes of a capstone: the longest of its one_of options, every required part, and the documents (D3). */
function capstoneMinutes(folder, readme, parts) {
  // `folder` is the capstone's folder from PATHS.capstones (`math/capstones/blueprint` for a math capstone).
  const tomlP = join(ROOT, folder, 'capstone.toml');
  const toml = existsSync(tomlP) ? readFileSync(tomlP, 'utf8') : '';
  const listOf = (k) => [...((new RegExp(`^${k}\\s*=\\s*(\\[[\\s\\S]*?\\])\\s*$`, 'm').exec(toml) || [])[1] || '').matchAll(/"([^"]+)"/g)].map((m) => m[1]);
  const required = listOf('required');
  const options = listOf('one_of');
  const of = (part) => parts.find((d) => d.dir === `${folder}/${part}`)?.fm.minutes || 0;
  // D3, the documents: `documents_minutes` in the README's front matter, else its Time table's documents row.
  let docs = Number.isInteger(readme.fm.documents_minutes) ? readme.fm.documents_minutes : null;
  if (docs === null) { const m = /^\s*\|[^|\n]*documents[^|\n]*\|\s*(\d+)/im.exec(readme.body); docs = m ? Number(m[1]) : 0; }
  const option = options.length ? Math.max(...options.map(of)) : 0;
  return { total: option + required.reduce((n, p) => n + of(p), 0) + docs, option, docs, required: required.reduce((n, p) => n + of(p), 0), hasRequired: required.length > 0 };
}

/**
 * The prose lint over every document of a capstone (README, BRIEF, RUBRIC, HINTS, the parts'
 * READMEs, templates/, worked/), outside the untrusted `impl/` fixtures: banned words (§2.8) and
 * overclaims (§12.7) are errors, as in lessons (policy-engine capstone review). The hand-typed
 * number check is left out here: a capstone's step numbers and task parameters (300 cases, at
 * most 3 nodes) have no generated fact to cite, so they need no `lint-allow: number` (site owner's
 * ruling on DECISIONS/open-capstone-stack-vm-requests.md §6, 2026-12-02).
 */
function lintCapstoneProse(folder) {
  const walk = (rel0) => ls(join(ROOT, rel0)).flatMap((e) => {
    const r = `${rel0}/${e}`;
    if (isDir(join(ROOT, r))) return e === 'impl' ? [] : walk(r);
    return e.endsWith('.md') ? [r] : [];
  });
  const r = { error: (f, l, m) => { if (!/^hand-typed number /.test(m)) report.error(f, l, m); }, warn: (f, l, m) => report.warn(f, l, m) };
  for (const f of walk(folder)) {
    const fm = parseFrontMatter(readFileSync(join(ROOT, f), 'utf8'));
    lint.lintProse(f, fm.body, fm.bodyLine, r);
  }
}

/** "5 h for the option, 2 h 30 min for the documents": the capstone's time terms, zero-minute terms left out. */
function capstoneTimeParts(t) {
  const terms = [[t.option, 'for the option'], [t.hasRequired ? t.required : 0, 'for the required part'], [t.docs, 'for the documents']].filter(([m]) => m > 0);
  return terms.length ? terms.map(([m, w]) => `${fmtMinutes(m)} ${w}`).join(', ') : 'no part states its minutes';
}

/**
 * The course's own blueprint of a capstone (generated/deps/capstone-<name>-*.json, from
 * labs/models/blueprint-viewer/): a Blueprint Viewer in a fold that says it is hint-4 level, because
 * it shows the course's node statements (DECISIONS/open-capstone-blueprint-requests.md §2(b)).
 */
function capstoneBlueprints(name) {
  const dir = join(ROOT, 'generated', 'deps');
  const keys = ls(dir).filter((f) => f.startsWith(`capstone-${name}-`) && f.endsWith('.json')).map((f) => f.replace(/\.json$/, ''));
  return keys.map((key, i) => {
    const data = loadDeps(key, { file: `generated/deps/${key}.json`, line: 0 });
    if (!data) return '';
    const target = `assets/data/blueprint-viewer/${key}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const cap = "What you're looking at: the course's blueprint of this option, one stage at a time; a node is proved, sorry, or blocked by a sorry it uses.";
    const stat = `<div class="bp-static"><p class="bp-title">${glyphs(data.title)}</p>${data.stages.map((_, k) => depsStageHtml(data, k)).join('')}</div>`;
    return `<details class="fold"><summary><span class="fold-q">The course’s blueprint of ${glyphs(data.title)}: open it after you pass, to compare with yours (opening it before counts as hint 4)</span></summary><div class="fold-body">` +
      labFrame('blueprint-viewer', `lab-bp-${i + 1}`, target, cap, escapeHtml(cap.replace(/^What you're looking at:\s*/, '')), stat, '') + '</div></details>';
  }).join('');
}

function buildCapstones() {
  for (const [name, folder] of Object.entries(PATHS.capstones || {})) {
    const readme = readDoc(`${folder}/README.md`);
    if (!readme) { SETS.capstones.push({ name, built: false }); continue; }
    lintCapstoneProse(folder);
    const id = `capstone-${name}`;
    const href = url('capstones', name);
    const parts = setParts(folder).filter((d) => d.depth === 0 && d.fm.id);
    const hp = join(ROOT, folder, 'HINTS.md');
    const hints = { folder, hints: new Map() };
    if (existsSync(hp)) {
      let cur = null;
      readFileSync(hp, 'utf8').replace(/\r\n?/g, '\n').split('\n').forEach((l, k) => {
        const m = /^###\s+(.+?)\s*$/.exec(l);
        if (m) { cur = { title: m[1], line: k + 2, lines: [] }; hints.hints.set(m[1], cur); return; }
        if (/^#{1,2}\s/.test(l)) { cur = null; return; }
        if (cur) cur.lines.push(l);
      });
    }
    const t = capstoneMinutes(folder, readme, parts);
    SETS.capstones.push({ name, built: true, href, title: readme.title, minutes: t.total, parts: parts.map((d) => partId(d, id, folder)) });
    const figUses = { count: 0 };
    const doc = (f, label, sid) => { const d = readDoc(`${folder}/${f}`); return d ? sec(label, renderDoc(d.body, d.file, d.bodyLine, { doc: true, idPrefix: `${sid}-`, figures: figUses }), sid) : ''; };
    const worked = readDoc(`${folder}/worked/README.md`);
    // A capstone with no part (`your-theorem`, CURRICULUM §4.12 "rubric only") is self-checked: no
    // grader command, no parts section, and its worked examples are not hints
    // (DECISIONS/open-capstone-your-theorem-requests.md §2).
    const selfChecked = parts.length === 0;
    const head = selfChecked
      ? `<ul class="meta"><li>Time: about ${fmtMinutes(t.docs)} for the documents; the Lean work depends on your claim</li><li>Self-checked: score it with <code>RUBRIC.md</code>; <code>${escapeHtml(`./prove check --capstone ${name}`)}</code> grades no part</li></ul>`
      : `<ul class="meta"><li>Time: about ${fmtMinutes(t.total)}: ${capstoneTimeParts(t)}</li><li>${graderLine(id, `./prove check --capstone ${name}`)}</li></ul>`;
    const bp = capstoneBlueprints(name);
    const partsSec = selfChecked
      ? (worked ? sec('Worked examples', `<p>Worked examples: <code class="path">${escapeHtml(worked.file)}</code>. Your claim is neither of them, so reading them is not a hint: read them after you score your own work.</p>`, 'worked') : '')
      : sec('The parts', partsHtml(parts, { hints, setId: id, folder, figures: figUses }) + (worked ? `<p>Worked examples of both options: <code class="path">${escapeHtml(worked.file)}</code>. Reading the one for your own option is the same as opening hint 4.</p>` : ''), 'parts');
    simplePage(href, 'Capstone', readme.title,
      sec('About', head + renderDoc(readme.body, readme.file, readme.bodyLine, { doc: true, figures: figUses }), 'about') + doc('BRIEF.md', 'Brief', 'brief') + doc('RUBRIC.md', 'Rubric', 'rubric') +
      partsSec +
      (bp ? sec('The course’s blueprint', bp, 'course-blueprint') : '') + setPager('capstone', name),
      { description: `${readme.title}: the brief, the rubric, the parts and their hints.`, head: `<link rel="stylesheet" href="${BASE}assets/figures.css">\n${bp ? `<link rel="stylesheet" href="${BASE}assets/labs/labs.css">\n` : ''}` });
  }
  simplePage(url('capstones'), 'Capstones', 'Capstones', sec('All capstones', `<p>A capstone ends a path with one piece of work done end to end: statements, proofs, the documents that say what is proved, and an audit.</p><ul class="plain">${SETS.capstones.map((c) =>
    `<li><code>${escapeHtml(c.name)}</code> ${c.built ? `<a href="${c.href}">${titleHtml(c.title)}</a> <span class="muted small">· about ${fmtMinutes(c.minutes)}</span>` : '<span class="prep">in preparation</span>'}</li>`).join('')}</ul>`),
  { description: 'The capstones that end each path.' });
}

/**
 * The drills page (CURRICULUM §4.13): `drills/reps/<rep>/` (ten-minute reps, each one `./prove check`)
 * and `drills/mastery/D<n>/` (blank-page drills graded like gates, each with `software/` and `math/`
 * variants and their twins). Built once either folder holds a part; until then the Mastery path
 * pages say "in preparation". `drills/CARDS.md` is the terminal copy of the review cards.
 */
/** Lesson id -> the reps (`drills/reps/`, `math/drills/reps/`) whose README names it as `lesson:`. */
let REPS_BY_LESSON = null;
function repsByLesson() {
  if (REPS_BY_LESSON) return REPS_BY_LESSON;
  REPS_BY_LESSON = new Map();
  for (const base of ['drills/reps', 'math/drills/reps']) {
    for (const r of ls(join(ROOT, base))) {
      const f = join(ROOT, base, r, 'README.md');
      if (!existsSync(f)) continue;
      const fm = parseFrontMatter(readFileSync(f, 'utf8')).data || {};
      if (!fm.id || !fm.lesson) continue;
      const k = String(fm.lesson);
      REPS_BY_LESSON.set(k, [...(REPS_BY_LESSON.get(k) || []), { id: String(fm.id), minutes: fm.minutes }].sort((a, b) => a.id.localeCompare(b.id)));
    }
  }
  return REPS_BY_LESSON;
}

function buildDrills() {
  const repsDir = 'drills/reps';
  // the reps and drill variants that need Mathlib sit at the same path under math/ (the math
  // package): the page merges both packages (open-drills-site-requests §1)
  const repId = (d) => String(d.fm.id || d.dir.split('/').pop());
  const reps = [...setParts(repsDir), ...setParts(`math/${repsDir}`)].filter((d) => d.depth === 0).sort((a, b) => repId(a).localeCompare(repId(b)));
  const drillIds = [...new Set([...ls(join(ROOT, 'drills', 'mastery')), ...ls(join(ROOT, 'math', 'drills', 'mastery'))])];
  const drills = drillIds.filter((e) => /^D\d+$/.test(e) && (isDir(join(ROOT, 'drills', 'mastery', e)) || isDir(join(ROOT, 'math', 'drills', 'mastery', e)))).sort((a, b) => Number(a.slice(1)) - Number(b.slice(1)))
    .map((id) => {
      const folder = `drills/mastery/${id}`;
      const readme = readDoc(`${folder}/README.md`);
      const parts = [...setParts(folder), ...setParts(`math/${folder}`)];
      return { id, folder, readme, parts, ...partsMinutes(parts) };
    }).filter((d) => d.readme || d.parts.length);
  if (!reps.length && !drills.length) return;
  // each rep has its four hint levels in its package's reps HINTS.md, and a level that names the
  // protected solution names a file that exists (drills review: rep 9's hints named a dropped file)
  for (const pre of ['', 'math/']) {
    const hp = `${pre}${repsDir}/HINTS.md`;
    const mine = reps.filter((d) => d.dir.startsWith(`${pre}${repsDir}/`));
    if (!mine.length || !existsSync(join(ROOT, hp))) continue;
    const text = readFileSync(join(ROOT, hp), 'utf8');
    for (const d of mine) for (let k = 1; k <= 4; k++) if (!text.includes(`### ${repId(d)} hint ${k}\n`)) report.error(hp, 0, `missing "### ${repId(d)} hint ${k}" (four levels, §5.7)`);
    for (const m of text.matchAll(/protected solution is `([^`]+)`/g)) if (!existsSync(join(ROOT, m[1]))) report.error(hp, 0, `a hint names ${m[1]}, which does not exist`);
  }
  const intro = readDoc('drills/README.md');
  const repTime = partsMinutes(reps);
  const href = url('drills');
  const minutes = repTime.minutes + drills.reduce((n, d) => n + d.minutes, 0);
  SETS.drills = { built: true, href, minutes, parts: [...reps.map((d) => partId(d, 'reps', repsDir)), ...drills.flatMap((d) => [d.id, ...d.parts.map((x) => partId(x, d.id, d.folder))])] };
  for (const d of drills) if (d.readme && d.readme.fm.minutes !== undefined) report.error(d.readme.file, 1, 'a drill README has no minutes in its front matter: the page\'s time is the longer of its variants\' own estimates');
  const untimed = (u) => (u.length ? ` (${u.map((d) => `<code class="path">${escapeHtml(d.file)}</code>`).join(', ')} has none)` : '');
  const repsSec = reps.length ? sec('Reps', `<p class="muted small">About ${fmtMinutes(repTime.minutes)} in all${untimed(repTime.untimed)}. Each rep is one <code>./prove check</code>; do one when a skill feels rusty.</p>` +
    partsHtml(reps, { setId: 'reps', folder: repsDir }), 'reps') : '';
  const drillSecs = drills.map((d) => sec(`Mastery drill ${d.id}`,
    `<ul class="meta"><li>Time: ${fmtMinutes(d.minutes)}, one variant, software or math${untimed(d.untimed)}</li><li>${graderLine(d.id, `./prove check --drill ${d.id.slice(1)} [--twin]`)}</li></ul>` +
    (d.readme ? renderDoc(d.readme.body, d.readme.file, d.readme.bodyLine, { doc: true, idPrefix: `${d.id}-` }) : '') +
    partsHtml(readmeOrder(d.parts, d.folder, d.readme ? d.readme.body : ''), { setId: d.id, folder: d.folder }), d.id)).join('');
  const about = `<ul class="meta"><li>Time: about ${fmtMinutes(minutes)}: ${[reps.length && `${fmtMinutes(repTime.minutes)} of reps`, drills.length && `${fmtMinutes(minutes - repTime.minutes)} for ${drills.length === 1 ? 'the mastery drill' : `${drills.length} mastery drills`}`].filter(Boolean).join(', ')}</li></ul>` +
    (intro ? renderDoc(intro.body, intro.file, intro.bodyLine, { doc: true }) : '<p>Reps keep a skill fresh in ten minutes. The mastery drills are two hours on a blank page in a domain you have not seen, graded like a gate, with no AI and no hint files.</p>') +
    // the README may already say where the cards are; the page says it once (Mastery review)
    (intro && intro.body.includes('CARDS.md') ? '' : `<p class="muted small">The review cards of every lesson are also in <code class="path">drills/CARDS.md</code>, for reading in a terminal; the <a href="${url('review')}">review page</a> schedules them.</p>`);
  simplePage(href, 'Drills', 'Drills', sec('About', about, 'about') + repsSec + drillSecs + setPager('drills', 'drills'),
    { description: 'Ten-minute reps and the two-hour mastery drills, with a generated time.' });
}

/** The mastery drills (§5.3 item 4): the D<n> folders of either package, or D1 and D2 until two exist. */
function masteryDrillIds() {
  const ds = [...new Set([...ls(join(ROOT, 'drills', 'mastery')), ...ls(join(ROOT, 'math', 'drills', 'mastery'))])].filter((e) => /^D\d+$/.test(e));
  return ds.length >= 2 ? ds.sort((a, b) => Number(a.slice(1)) - Number(b.slice(1))) : ['D1', 'D2'];
}

/**
 * The mastery page (AUTHORING §5.3, §10.1 `/mastery/`): for each Mastery path, every item the five
 * criteria name, generated from the paths (the gates of the chapters on the route, the checkpoints,
 * the capstones, the mastery drills). Server-rendered as a checklist of open items; course.js marks
 * an item met from the `./prove progress` results imported on the progress page (ids `NN-gate`,
 * `NN-gate-twin`, `CP4`, `capstone-<name>`, `D1`), and shows calibration over the final third of the
 * path's lessons. Nothing is gated and nothing leaves the browser.
 */
function buildMastery() {
  const mpaths = pathData().filter((p) => /^mastery/.test(p.name));
  if (!mpaths.length) return;
  // `via`: the variants of the path that have the item (course.js hides the others for the reader's base path)
  const li = (ids, kind, html, via = null) => `<li data-m="${escapeHtml(ids.join(' '))}" data-kind="${kind}"${via ? ` data-via="${escapeHtml(via.join(' '))}"` : ''}><span class="g" aria-hidden="true">○</span><span>${html}${via ? viaNote(via) : ''}<span class="m-state vh"> (not yet)</span></span></li>`;
  let viaNote = () => '';
  const setLabel = (kind, id) => {
    const x = kind === 'checkpoint' ? SETS.checkpoints.find((c) => c.id === id) : SETS.capstones.find((c) => c.name === id);
    return x && x.built ? `<a href="${x.href}">${escapeHtml(id)}</a>` : `${escapeHtml(id)} <span class="prep">in preparation</span>`;
  };
  const drillIds = masteryDrillIds();
  const secs = mpaths.map((p) => {
    const vs = p.variants.length ? p.variants : [{ via: null, title: p.title, ex: p.ex, lens: p.lens, gates: p.gates }];
    const all = vs.map((v) => v.via);
    // an item on every route needs no note; one on some routes names them (shown without JavaScript)
    const on = (pred) => { const xs = vs.filter(pred).map((v) => v.via); return p.variants.length && xs.length < vs.length ? xs : null; };
    viaNote = (via) => ` <span class="muted small m-via">(through ${via.map((x) => escapeHtml(vs.find((v) => v.via === x).title)).join(' or ')} only)</span>`;
    const gateChs = chapters.filter((c) => vs.some((v) => v.gates.includes(c)));
    const gates = gateChs.map((c) => li([`${c.n}-gate`, `${c.n}-gate-twin`], 'gate', `Gate ${c.n}: ${c.built ? `<a href="${c.href}">${titleHtml(c.title)}</a>` : `${titleHtml(c.title)} <span class="prep">in preparation</span>`}`, on((v) => v.gates.includes(c)))).join('');
    const cpIds = [...new Set(vs.flatMap((v) => v.ex.steps.filter((s) => s.kind === 'checkpoint').map((s) => s.id)))];
    const timed = (id) => Number.isInteger(PATHS.checkpoints?.[id]?.timed_minutes);
    const cps = cpIds.map((id) => li([id], 'set', `Checkpoint ${setLabel('checkpoint', id)}${timed(id) ? ` (take it timed: <code>./prove check --checkpoint ${escapeHtml(id.replace(/^CP/, ''))} --start</code>)` : ''}`, on((v) => v.ex.steps.some((s) => s.kind === 'checkpoint' && s.id === id)))).join('');
    const caps = p.ex.steps.filter((s) => s.kind === 'capstone');
    const capItem = (s, label) => li((s.choice || [s.id]).map((c) => `capstone-${c}`), 'set', `${label}: ${(s.choice || [s.id]).map((c) => setLabel('capstone', c)).join(' or ')}`);
    const capHtml = caps.map((s, k) => capItem(s, k === caps.length - 1 && caps.length > 1 ? 'Metaprogramming capstone' : 'Branch capstone, its <code class="path">DECISIONS.md</code> naming every modelling choice and what is not proved')).join('');
    const drills = drillIds.map((d) => li([d], 'set', `Mastery drill ${SETS.drills.built ? `<a href="${SETS.drills.href}#${d}">${d}</a>` : `${d} <span class="prep">in preparation</span>`}, software or math variant, under gate criteria`)).join('');
    // calibration over the last third of each route's lessons (§5.3 item 5)
    const thirds = Object.fromEntries(vs.map((v) => { const r = v.lens.both.route; return [v.via || '', r.slice(Math.floor((r.length * 2) / 3))]; }));
    const third = thirds[vs[0].via || ''];
    const ul = (x) => `<ul class="checklist">${x}</ul>`;
    return `<section class="sec m-path" id="${escapeHtml(p.name)}" data-mastery-path="${escapeHtml(p.name)}" data-third="${escapeHtml(third.join(' '))}"${p.variants.length ? ` data-thirds="${escapeHtml(JSON.stringify(thirds))}" data-vias="${escapeHtml(all.join(' '))}"` : ''}><h2 class="label">${escapeHtml(p.title)}</h2><div class="body">` +
      `<p><a href="${p.href}">The path</a>: ${escapeHtml(p.info.line || '')} <span class="m-sum muted small" aria-live="polite"></span></p>` +
      (p.variants.length ? `<p class="muted small">This path follows ${vs.map((v) => `<a href="${url('paths', v.via)}">${escapeHtml(v.title)}</a>`).join(' or ')} before Mastery, and the two ask for different gates and checkpoints; an item marked "only" belongs to one route.</p>${viaPick(p)}` : '') +
      `<h3>1. Every gate on the path, once without hint 3 or 4</h3>${ul(gates)}` +
      `<h3>2. The checkpoints</h3>${ul(cps)}` +
      `<h3>3. Two capstones</h3>${ul(capHtml)}` +
      `<h3>4. Two timed mastery drills</h3>${ul(drills)}` +
      `<h3>5. Calibration and transfer, shown and never gated</h3><div class="m-cal"><p class="muted">Your predictions at 60, 75 and 90 % in the last third of the path's lessons (from <span class="lid">${escapeHtml(third[0] || '')}</span>), with a likely range, your first-attempt accuracy there, and the checkpoint transfer probes you recorded. This needs JavaScript.</p></div>` +
      '</div></section>';
  }).join('');
  simplePage(url('mastery'), 'Mastery', 'Mastery, measurably',
    sec('How it works', `<p>Mastery is not a grade the site gives. It is a list of things you can show: each gate, checkpoint, capstone and drill below passes on your machine under <code>./prove check</code>, and you record the result here by pasting the line <code>./prove progress</code> prints on the <a href="${url('progress')}#data">progress page</a>. The list lives in this browser only.</p>` +
      '<p class="muted small">Hints are an honour system. A gate counts as passed with help when the line you paste records hint 3 or 4 for it (<code>./prove hint</code> records each level you open), or when you opened hint 3 or 4 on these pages; mastery needs one pass of the gate or its twin without them. ' +
      'The transfer probes of a checkpoint are done first and graded by you against its answer file; <code>./prove</code> records nothing about them, but you can note each result on the checkpoint’s page, and this page shows how many you got right beside your first-attempt accuracy.</p>', 'how') + secs,
    { lede: 'Shown, never gated. Every item is checked by ./prove on your machine; this page only lists what you recorded.', description: 'The items Mastery asks for on each Mastery path, marked from the results you import.', bodyClass: 'is-page is-mastery' });
}

/**
 * The coverage page (§10.1 `/coverage/`, "Coverage and where next"): what the course covers,
 * generated from the chapters and the registries, then `site/pages/coverage.md`, the areas it leaves
 * out with the primary sources to go to next (cited, never copied).
 */
function buildCoverage() {
  // Like the workbench card, the page's source belongs to the generator (SITE), not to a course root.
  const p = join(SITE, 'pages', 'coverage.md');
  if (!existsSync(p)) return;
  const fm = parseFrontMatter(readFileSync(p, 'utf8'));
  const doc = { file: 'site/pages/coverage.md', body: fm.body, bodyLine: fm.bodyLine };
  lint.lintProse(doc.file, doc.body, doc.bodyLine, report);
  const blocks = [['spine', 'The spine, on every path'], ['software', 'The software branch'], ['math', 'The mathematics branch'], ['mastery', 'Mastery']];
  const blockOf = (c) => (c.branch && c.branch !== 'spine' ? c.branch : c.block || (Number(c.n) < 20 ? 'spine' : c.block));
  const rows = blocks.map(([b, label]) => {
    const cs = chapters.filter((c) => blockOf(c) === b);
    if (!cs.length) return '';
    return `<h3>${escapeHtml(label)}</h3><ul class="plain cov-ch">${cs.map((c) => `<li><span class="lid">${escapeHtml(c.n)}</span> ${c.built ? `<a href="${c.href}">${titleHtml(c.title)}</a>` : `${titleHtml(c.title)} <span class="prep">in preparation</span>`}</li>`).join('')}</ul>`;
  }).join('');
  const tactics = [...TACTICS.entries.values()].filter((e) => e.firsts.length).length;
  const names = CONSTRUCTS.notation.length + [...CONSTRUCTS.constants.values()].length;
  const counts = `<p>The <a href="${url('reference')}">reference page</a> lists the ${tactics} tactics and tactic forms the course introduces and the ${names} constructs and library names, each with the lesson that introduces it on each path.</p>`;
  const scope = cfg.paths_info?.math?.scope ? `<p class="scope"><strong>The mathematics branch.</strong> ${renderInline(cfg.paths_info.math.scope, {})}</p>` : '';
  simplePage(url('coverage'), 'Coverage', 'Coverage and where next',
    sec('What the course covers', `${counts}${scope}${rows}`, 'covers') +
    sec('Where next', renderDoc(doc.body, doc.file, doc.bodyLine, { doc: true, lessonRef: (id) => lessonRef(id) || { href: null, title: '' } }), 'where-next'),
    { lede: 'What the course teaches, and where to go for what it does not.', description: 'What the course covers, and the primary sources for the areas it leaves out.' });
}

/**
 * "Your computer" (`/computer/`, Phase 5): files, folders, paths, the terminal, commands and the
 * editor, for a reader who has used none of them, before lesson 00-05 sets up the workbench. The
 * prose is `site/pages/computer.md`; the course folder's tree comes from the repository itself and
 * the terminal windows from figgen, placed at the page's `FIGURE: tree` and `FIGURE: terminals` lines.
 */
function buildComputer() {
  const p = join(SITE, 'pages', 'computer.md');
  if (!existsSync(p)) return;
  const fm = parseFrontMatter(readFileSync(p, 'utf8'));
  const file = 'site/pages/computer.md';
  lint.lintProse(file, fm.body, fm.bodyLine, report);
  const title = (/^#\s+(.+?)\s*$/m.exec(fm.body) || [])[1] || 'Your computer';
  let html = renderDoc(fm.body.replace(/^#\s+.+$/m, ''), file, fm.bodyLine, { doc: true, lessonRef: (id) => lessonRef(id) || { href: null, title: '' } });
  // The top of the course folder, as it is on disk: what a reader sees after `cd prove-it` and `ls`.
  const top = ['START.md', 'README.md', 'prove', 'prove.cmd', 'chapters', 'math'].filter((f) => existsSync(join(ROOT, f)));
  const ch = chapters.filter((c) => c.folder.startsWith('chapters/')).slice(0, 2);
  const say = { 'START.md': 'the setup guide; the folder that holds it is the repository root', 'README.md': 'what the course is', prove: 'the course’s checker, for Linux and macOS', 'prove.cmd': 'the same checker, for Windows', chapters: 'one folder per chapter', math: 'the chapters that use Mathlib' };
  const sub = (f) => (f === 'chapters' && ch.length ? `<ul>${ch.map((c) => `<li><code class="path">${escapeHtml(c.folder.slice('chapters/'.length))}/</code> <span class="muted">lessons, exercises and the gate of chapter ${c.n}</span></li>`).join('')}<li class="muted">and the rest, one per chapter</li></ul>` : '');
  const tree = `<figure class="fig-tree"><ul class="tree-text"><li><code class="path">prove-it/</code> <span class="muted">the course folder</span><ul>${top.map((f) => `<li><code class="path">${escapeHtml(f)}${isDir(join(ROOT, f)) ? '/' : ''}</code> <span class="muted">${escapeHtml(say[f] || '')}</span>${sub(f)}</li>`).join('')}</ul></li></ul>` +
    `<figcaption class="muted small">What you’re looking at: the top of the course folder, read from the repository when this page was built. A name ending in / is a folder.</figcaption></figure>`;
  const win = terminalSvg({ title: 'Windows PowerShell', desc: 'A PowerShell window. The prompt names the current folder, C:\\Users\\you. The reader types cd prove-it, and the prompt then ends in prove-it; then the reader types .\\prove.cmd doctor.', lines: [{ prompt: 'PS C:\\Users\\you> ', text: 'cd prove-it' }, { prompt: 'PS C:\\Users\\you\\prove-it> ', text: '.\\prove.cmd doctor' }] }, { id: 'term-win' });
  const mac = terminalSvg({ title: 'Terminal on macOS', desc: 'A macOS Terminal window. The prompt names the current folder; ~ is the home folder. The reader types cd prove-it, and the prompt then names prove-it; then the reader types ./prove doctor.', lines: [{ prompt: 'you@mac ~ % ', text: 'cd prove-it' }, { prompt: 'you@mac prove-it % ', text: './prove doctor' }] }, { id: 'term-mac' });
  const terms = `<figure class="fig-pair">${win}${mac}<figcaption class="muted small">What you’re looking at: the same two commands in PowerShell on Windows and in Terminal on macOS. The part before each command is the prompt, which the terminal prints; you type only what follows it.</figcaption></figure>`;
  for (const [mark, fig] of [['tree', tree], ['terminals', terms]]) {
    if (!html.includes(`<p>FIGURE: ${mark}</p>`)) report.error(file, 0, `the page needs a line "FIGURE: ${mark}" where the figure goes`);
    html = html.replace(`<p>FIGURE: ${mark}</p>`, fig);
  }
  simplePage(url('computer'), 'Before you start', titleText(title), sec('Your computer', html, 'computer'),
    { lede: 'Files, folders, the terminal and the editor, from the beginning, for Windows and macOS.', description: 'Files, folders, paths, the terminal, commands and the editor, explained from the beginning before the course sets up Lean.', head: `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` });
}

function build404() {
  simplePage(`${BASE}404.html`, '404', 'No such page', sec('Try', `<p>That page is not part of the course. The <a href="${BASE}">course map</a> lists every chapter and lesson.</p>`), { bodyClass: 'is-page is-404', noindex: true });
}

/* ------------------------------------------------------------------ */
/* Write                                                               */
/* ------------------------------------------------------------------ */

lessons.forEach(buildLesson);
chapters.filter((c) => c.built).forEach(buildChapter);
buildIndex();
buildCheckpoints();
buildCapstones();
buildDrills();
buildPaths();
buildStart();
buildReference();
buildLabsPage();
buildReview();
buildProgress();
buildMastery();
buildCoverage();
buildComputer();
build404();
// A document may say a `./prove` command is missing only while the engine lacks it (essentials capstone round 1).
lint.lintCommandClaimsTree(ROOT, cfg.graders_pending || [], report);

rmSync(OUT, { recursive: true, force: true });
mkdirSync(DIST, { recursive: true });
const write = (p, s) => { mkdirSync(dirname(p), { recursive: true }); writeFileSync(p, s); };
for (const pg of pages) {
  const target = pg.path.endsWith('.html') ? join(OUT, pg.path) : join(OUT, pg.path, 'index.html');
  write(target, pg.html);
}
// Cloudflare's not_found_handling serves the 404 page from the assets root.
write(join(OUT, '404.html'), pages.find((p) => p.path.endsWith('404.html')).html);

/** Comments and whitespace only; quoted strings (content: "…") are kept as written. */
function minifyCss(src) {
  const strings = [];
  const s = src.replace(/\/\*[\s\S]*?\*\//g, '').replace(/"[^"]*"/g, (m) => { strings.push(m); return `\u0000${strings.length - 1}\u0000`; });
  return s.replace(/\s+/g, ' ').replace(/\s*([{};,>])\s*/g, '$1').replace(/:\s+/g, ':').replace(/;}/g, '}').trim()
    .replace(/\u0000(\d+)\u0000/g, (m, k) => strings[Number(k)]);
}
const copyTree = (from, to) => { for (const e of ls(from)) { const p = join(from, e); if (isDir(p)) copyTree(p, join(to, e)); else { mkdirSync(to, { recursive: true }); copyFileSync(p, join(to, e)); } } };
copyTree(join(SITE, 'assets'), join(DIST, 'assets'));
// Shared modules: one source for Node and the browser.
copyFileSync(join(SITE, 'lib', 'state-parse.mjs'), join(DIST, 'assets', 'labs', 'state-parse.js'));
copyFileSync(join(SITE, 'lib', 'prop.mjs'), join(DIST, 'assets', 'labs', 'prop.js'));
copyFileSync(join(SITE, 'lib', 'quant.mjs'), join(DIST, 'assets', 'labs', 'quant.js'));
copyFileSync(join(SITE, 'lib', 'epsn.mjs'), join(DIST, 'assets', 'labs', 'epsn.js'));
copyFileSync(join(SITE, 'lib', 'blueprint.mjs'), join(DIST, 'assets', 'labs', 'blueprint.js'));
copyFileSync(join(SITE, 'lib', 'lean-highlight.mjs'), join(DIST, 'assets', 'labs', 'lean-highlight.js'));
// Stylesheets ship minified: comments and whitespace only, nothing semantic.
const STYLESHEETS = ['course.css', 'pages.css', 'figures.css', 'labs/labs.css'];
for (const f of STYLESHEETS) {
  const src = readFileSync(join(SITE, 'assets', f), 'utf8');
  writeFileSync(join(DIST, 'assets', f), '/* SPDX-License-Identifier: MIT */\n' + minifyCss(src) + '\n');
}
for (const [target, json] of dataFiles) write(join(DIST, target), json);

const cardJson = lessons.flatMap((l) => l.cards.map((c) => ({
  id: c.id, lesson: l.id, href: l.href, title: titleText(l.title),
  q: renderInline(c.q || '', { file: l.file, link: resolveLink, outputInline: (k, o) => outputInline(k, { file: l.file, line: o?.line }) }),
  a: renderInline(c.a || '', { file: l.file, link: resolveLink, outputInline: (k, o) => outputInline(k, { file: l.file, line: o?.line }) }),
})));
write(join(DIST, 'assets', 'data', 'cards.json'), JSON.stringify(cardJson));
// The assembled course data (§6: site/course.json is a build output; it ships with the site).
write(join(DIST, 'assets', 'data', 'course.json'), JSON.stringify({
  title: cfg.title,
  lessons: lessons.map((l) => ({ id: l.id, title: titleText(l.title), href: l.href, chapter: l.ch.n, track: l.fm.track, lane: l.fm.lane || 'none', essentials: ESSENTIALS.has(l.id), minutes: l.fm.minutes, lens: l.lensMinutes })),
  chapters: chapters.map((c) => ({ n: c.n, title: titleText(c.title), href: c.built ? c.href : `${BASE}#ch-${c.n}`, built: c.built, gate: !!c.gate })),
  exercises: chapters.flatMap((c) => c.exercises.map((e) => ({ id: e.id, tier: e.fm.tier, lesson: String(e.fm.lesson) }))),
  // Per path and lens: lessons on the route, how many are written, their generated minutes (§3.4).
  cap: LESSON_CAP,
  paths: pathData().map((p) => ({ name: p.name, title: p.title, href: p.href, fast: !!p.ex.fast,
    lens: Object.fromEntries(LENSES.map((k) => [k, { lessons: p.lens[k].route.length, written: p.lens[k].built.length, minutes: p.lens[k].minutes }])),
    ...pathCourseData(p.name, p.gates),
    ...(p.variants.length ? { variants: p.variants.map((v, i) => ({ via: v.via, title: v.title, ...pathCourseData(i ? `${p.name}~${v.via}` : p.name, v.gates) })) } : {}) })),
  // Each non-lesson step of the step lists: its page, its title, and the ./prove progress ids that
  // complete it (every group needs one passing id: a capstone choice is one group, the drills two).
  sets: courseSets(),
}));

/**
 * A path's (or variant's) data for course.js: its gated chapters and its ordered steps per lens
 * (`steps.both` always, another lens only where it differs), for the home page's "Where you are"
 * and /progress/. A path's own lists are its first variant's.
 */
function pathCourseData(key, gates) {
  const lists = Object.fromEntries(LENSES.map((k) => [k, pathSequences()[`${key} ${k}`].steps.map(stepKey)]));
  const steps = { both: lists.both };
  for (const k of ['code', 'math']) if (JSON.stringify(lists[k]) !== JSON.stringify(lists.both)) steps[k] = lists[k];
  return { gates: gates.map((c) => c.n), steps };
}
function courseSets() {
  const out = {};
  const seen = new Set();
  for (const k of Object.keys(pathSequences())) for (const st of pathSequences()[k].steps) {
    if (st.kind === 'lesson' || seen.has(stepKey(st))) continue;
    seen.add(stepKey(st));
    const it = stepItem(st);
    const done = st.kind === 'checkpoint' ? [[st.id]] : st.kind === 'capstone' ? [(st.choice || [st.id]).map((c) => `capstone-${c}`)] : masteryDrillIds().map((d) => [d]);
    out[stepKey(st)] = { kind: st.kind, href: it[0], title: it[2], done };
  }
  return out;
}

if (TIMES_OUT) {
  const times = Object.fromEntries(lessons.map((l) => [l.id, l.lensMinutes]));
  writeFileSync(resolve(TIMES_OUT), JSON.stringify({ v: 1, _comment: 'Generated by node site/build.mjs --times: core minutes per lesson and lens (AUTHORING §2.7, §3.4).', lessons: times }, null, 1) + '\n');
}

// _headers (§10.8), copied from the TLA course.
write(join(OUT, '_headers'), `${BASE}*
  Strict-Transport-Security: max-age=31536000
  Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; font-src 'self'; connect-src 'self'; worker-src 'self'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: strict-origin-when-cross-origin
  Permissions-Policy: camera=(), microphone=(), geolocation=(), browsing-topics=()
`);

// Short URLs (§10.1): lessons at /NN-LL, everything else at /x/<ID>.
const shortMap = new Map();
for (const c of chapters.filter((x) => x.built)) {
  shortMap.set(c.n, c.href);
  if (isDir(join(ROOT, c.folder, 'review'))) shortMap.set(`${c.n}-review`, `${c.href}#${c.n}-review`);
  if (isDir(join(ROOT, c.folder, 'gate'))) shortMap.set(`${c.n}-gate`, `${c.href}#${c.n}-gate`);
  if (isDir(join(ROOT, c.folder, 'gate', 'twin'))) shortMap.set(`${c.n}-gate-twin`, `${c.href}#${c.n}-gate-twin`);
  ls(join(ROOT, c.folder, 'ai')).forEach((d) => { const k = d.split('-')[0]; if (/^\d+$/.test(k)) shortMap.set(`${c.n}-ai${k}`, `${c.href}#${c.n}-ai${k}`); });
  for (const e of c.exercises) { const l = lessonById.get(String(e.fm.lesson)); if (l) shortMap.set(e.id, `${l.href}#${e.id}`); }
}
for (const l of lessons) shortMap.set(l.id, l.href);
// Checkpoints and capstones, and their parts, in the shapes `./prove url` prints: /CP1, /x/CP1-spec,
// /x/capstone-essentials, /x/capstone-essentials-sort; plus /essentials and /x/essentials-sort.
const topLevel = new Map();
for (const c of SETS.checkpoints.filter((x) => x.built)) {
  shortMap.set(c.id, c.href);
  topLevel.set(c.id, c.href);
  for (const p of c.parts) shortMap.set(p, `${c.href}#${p}`);
}
for (const c of SETS.capstones.filter((x) => x.built)) {
  shortMap.set(`capstone-${c.name}`, c.href);
  shortMap.set(c.name, c.href);
  topLevel.set(c.name, c.href);
  for (const p of c.parts) { shortMap.set(p, `${c.href}#${p}`); shortMap.set(p.replace(/^capstone-/, ''), `${c.href}#${p}`); }
}
// The drills page (/drills), each mastery drill (/x/D1) and each part (/x/D1-software, /x/D1-software-twin).
if (SETS.drills.built) {
  shortMap.set('drills', SETS.drills.href);
  topLevel.set('drills', SETS.drills.href);
  for (const p of SETS.drills.parts) shortMap.set(p, `${SETS.drills.href}#${p}`);
}
const engineMap = join(ROOT, 'generated', 'short-urls.json');
if (existsSync(engineMap)) {
  for (const [id, to] of Object.entries(readJson(engineMap).urls || {})) {
    if (shortMap.has(id) && shortMap.get(id) !== to) report.error('generated/short-urls.json', 0, `short URL for ${id} is ${to}, but the site builds ${shortMap.get(id)}`);
    shortMap.set(id, to);
  }
}
const redirects = [];
// A row whose source is its own target loops (the drills page: /drills/ to /drills/), so `red` never
// writes one; the lint below also refuses any row that loops or shadows a page the build writes.
const red = (from, to) => {
  if (from !== to) redirects.push([from, to]);
  if (!from.endsWith('/') && !/\.html$/.test(from) && from + '/' !== to) redirects.push([from + '/', to]);
};
// Every /x/<ID> short URL is a tiny forwarding page rather than a _redirects row: Cloudflare allows
// 2,000 static redirect rules and the course has more IDs than that. The asset server's
// auto-trailing-slash handling sends /x/<ID> to /x/<ID>/, and the page's meta refresh (allowed by
// the CSP, no script) lands on the target with its fragment.
const shortPages = [];
for (const [id, to] of [...shortMap].sort()) {
  if (/^\d\d-\d\d$/.test(id) || /^\d\d$/.test(id) || topLevel.get(id) === to) red(`${BASE}${id}`, to);
  shortPages.push([`${BASE}x/${id}/`, to]);
}
// Old URLs (§10.1, site/redirects.old.json): to the new page once it is built, else to the course
// map's anchor for that chapter, which lists it as "in preparation".
const oldMap = existsSync(join(ROOT, 'site', 'redirects.old.json')) ? readJson(join(ROOT, 'site', 'redirects.old.json')) : {};
const built = new Set(pages.map((p) => p.path));
// Each old URL also answers in its other spelling, with or without the trailing slash (Phase 5:
// /chapters/05/ and a renamed lesson without its slash were 404s), unless the map lists that
// spelling itself, the build writes it, or a row already starts there.
const fromSeen = new Set(redirects.map(([a]) => a));
for (const [from, to] of Object.entries(oldMap)) {
  if (to === null || from === to || from.startsWith('_')) continue;
  const [p, frag] = to.split('#');
  let target = to;
  if (!built.has(p)) {
    const ch = chapters.find((c) => p.startsWith(url(c.slug)));
    target = ch ? `${BASE}#ch-${ch.n}` : BASE;
  } else if (frag && !pages.find((x) => x.path === p).html.includes(` id="${frag}"`)) target = p;
  for (const src of [from, oldTwin(from)]) {
    if (!src || fromSeen.has(src) || (src !== from && (src in oldMap || built.has(src) || src === target.split('#')[0]))) continue;
    fromSeen.add(src);
    redirects.push([src, target]);
  }
}
/** The other spelling of an old URL path (trailing slash added or dropped); none for a file name. */
function oldTwin(from) {
  if (from === BASE || /\.[a-z0-9]+$/i.test(from)) return null;
  return from.endsWith('/') ? from.slice(0, -1) : from + '/';
}
write(join(OUT, '_redirects'), redirects.map(([a, b]) => `${a} ${b} 301`).join('\n') + '\n');
if (redirects.length > 2000) report.error('_redirects', 0, `${redirects.length} rules; Cloudflare allows 2,000 static redirects`);
const attr = (v) => v.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');
for (const [from, to] of shortPages) {
  write(join(OUT, from, 'index.html'), `<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="color-scheme" content="light dark"><meta name="robots" content="noindex"><meta http-equiv="refresh" content="0; url=${attr(to)}"><link rel="icon" href="${BASE}assets/favicon.svg" type="image/svg+xml"><title>Prove It</title></head><body><p><a href="${attr(to)}">Continue to the page</a></p></body></html>\n`);
}
for (const [id, to] of shortMap) {
  const [p, frag] = to.split('#');
  const pg = pages.find((x) => x.path === p);
  if (!pg) { report.error('_redirects', 0, `short URL ${id} points to ${p}, which the build did not produce`); continue; }
  if (frag && !pg.html.includes(` id="${frag}"`)) report.error('_redirects', 0, `short URL ${id} points to #${frag}, which is not on ${p}`);
}
for (const [from, to] of redirects) {
  const [p, frag] = to.split('#');
  const pg = pages.find((x) => x.path === p);
  // a row that sends a URL to itself, or away from a page the build writes, makes that page unreachable
  if (from === to || from === p) report.error('_redirects', 0, `${from} redirects to itself, so the page loops`);
  else if (built.has(from)) report.error('_redirects', 0, `${from} is a page the build writes, but a row redirects it to ${to}`);
  if (!pg) report.error('_redirects', 0, `${from} redirects to ${p}, which the build did not produce`);
  else if (frag && !pg.html.includes(` id="${frag}"`)) report.error('_redirects', 0, `${from} redirects to #${frag}, which is not on ${p}`);
}
const sitemap = pages.filter((p) => !p.path.endsWith('404.html')).map((p) => `  <url><loc>${ORIGIN}${p.path}</loc></url>`).join('\n');
write(join(DIST, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${sitemap}\n</urlset>\n`);

/* ------------------------------------------------------------------ */
/* Built-output lints                                                  */
/* ------------------------------------------------------------------ */

for (const pg of pages) lint.lintHtml(`dist${pg.path}`, pg.html, report, BASE);
const jsWalk = (d) => ls(d).flatMap((e) => (isDir(join(d, e)) ? jsWalk(join(d, e)) : e.endsWith('.js') ? [join(d, e)] : []));
for (const f of jsWalk(join(DIST, 'assets'))) lint.lintJs(relative(OUT, f), readFileSync(f, 'utf8'), report);
for (const f of STYLESHEETS) {
  const t = readFileSync(join(DIST, 'assets', f), 'utf8');
  if (/url\(\s*['"]?(https?:|data:)/i.test(t) || /@import/i.test(t)) report.error(`assets/${f}`, 0, 'CSS may not load external or data: resources');
  if (f !== 'course.css' && /#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(/i.test(t.replace(/\/\*[\s\S]*?\*\//g, ''))) report.error(`assets/${f}`, 0, 'this stylesheet must take colours from the course tokens (var(--…)), not set its own');
}
const css = readFileSync(join(DIST, 'assets', 'course.css'), 'utf8');
const tokens = lint.checkTokens(css, cfg, report);
const budgets = lint.checkBudgets(join(DIST, 'assets'), report);
lint.checkLinks(OUT, new Set(redirects.map(([a]) => a.replace(/\/$/, ''))), report);
// "you" is the placeholder user of the Your computer page's PowerShell prompt (C:\Users\you), not a builder's path.
for (const pg of pages) if (/\/home\/[a-z]|\/Users\/(?!you\b)[A-Za-z]|\/tmp\/|[A-Z]:\\Users\\(?!you\b)/.test(pg.html)) report.error(`dist${pg.path}`, 0, 'absolute local path in output');
const digest = createHash('sha256').update(pages.map((p) => p.html).join('\n')).digest('hex').slice(0, 12);

if (!QUIET) {
  report.print();
  const minC = tokens.pairs.length ? Math.min(...tokens.pairs.map((p) => p.ratio)) : 0;
  console.log(`\nbuilt ${pages.length} pages from ${relative(process.cwd(), ROOT) || '.'} into ${relative(process.cwd(), OUT) || '.'}: ${chapters.length} chapters (${chapters.filter((c) => c.built).length} built), ${lessons.length} lessons, digest ${digest}`);
  console.log(`budgets: course.css ${((budgets.css || 0) / 1024).toFixed(1)} KB / 20 KB, lab runtime ${(budgets.runtimeGz / 1024).toFixed(1)} KB gz / 30 KB, ${budgets.models.filter((m) => !/(cards|course)\.json$/.test(m.file)).length} lab data files`);
  if (budgets.labModules?.length) console.log(`lab modules (gz): ${budgets.labModules.map((m) => `${m.file} ${(m.gz / 1024).toFixed(1)} KB`).join(', ')}`);
  console.log(`tokens: lowest text contrast ${minC.toFixed(2)}:1; accent hue distance ${tokens.hue.map((h) => `${h.dist.toFixed(1)}°${h.waiver ? ' (waived)' : ''}`).join(', ')}`);
  console.log(`lint: ${report.errors.length} errors, ${report.warnings.length} warnings`);
}
process.exit(report.errors.length ? 1 : 0);
