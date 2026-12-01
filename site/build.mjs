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
import { parseFrontMatter, render, splitBeats, escapeHtml, slugify, stripInline, renderInline, BEATS } from './lib/md.mjs';
import { highlightLean, highlightLabelled, splitHtmlLines, UNICODE, glyphs, stripLabels } from './lib/lean-highlight.mjs';
import { parseStates, stepAt } from './lib/state-parse.mjs';
import { goalsHtml, goalHtml, stateHtml, stepsHtml, inlineGoalsHtml, sourceHtml, messagesHtml } from './lib/goal.mjs';
import { validateFigure, figureWarnings, inlineFigure, goalTreeSvg, deltaText } from './lib/figgen.mjs';
import { liveLink, liveUrlLink, decodeLiveLink, liveSource, MAX_CODE, CAVEAT, PRACTICE_CAVEAT } from './lib/livelink.mjs';
import { toLean, show as showProp } from './lib/prop.mjs';
import { checkQuantModel, showStatement, toLean as quantLean } from './lib/quant.mjs';
import * as lint from './lib/lint.mjs';
import { checkPredictor, checkTruthModel, checkStepperModel, checkPlausible, checkArena, defBlock } from './lib/labdata.mjs';
import { tacticIndex, constructIndex, introducedBy } from './lib/registry.mjs';
import { expandPath, onLens, lensRoute } from './lib/paths.mjs';

const SITE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(SITE, '..');

/* ------------------------------------------------------------------ */
/* Arguments and configuration                                         */
/* ------------------------------------------------------------------ */

const args = process.argv.slice(2);
const arg = (name, dflt) => { const k = args.indexOf(`--${name}`); return k >= 0 ? args[k + 1] : dflt; };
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

function outBlock(text, key, label) {
  return `<figure class="out"><figcaption><span class="lbl">${label}</span> <code class="path">${escapeHtml(key)}</code>` +
    `<button type="button" class="copy" hidden>Copy</button></figcaption><pre tabindex="0" data-src="${escapeHtml(text)}"><code>${markOutput(text)}</code></pre></figure>`;
}

/** Engine output with message headers marked (word plus glyph, never colour alone). */
function markOutput(text) {
  return text.split('\n').map((l) => {
    const m = /^(.*?:\d+:\d+: )?(error|warning)(:.*)$/.exec(l);
    if (m) return `<span class="ol ${m[2]}">${escapeHtml(m[1] || '')}<span class="ow">${m[2] === 'error' ? '✗ ' : '! '}${m[2]}</span>${glyphs(m[3])}</span>`;
    return glyphs(l);
  }).join('\n');
}

function renderOutput(key, where, expected) {
  const text = readOutput(key, where);
  return text === null ? '' : outBlock(text, key, expected ? 'Expected output' : 'Output');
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
const anchorOf = (prefix, s) => `${prefix}-${String(s).replace(/[^\p{L}\p{N}_.-]+/gu, '-').replace(/^-|-$/g, '')}`;
/** {{tactic …}} and {{name …}}: the link, plus a warning when the lesson comes before every introducing lesson. */
function registryLink(kind, name, where, lessonId) {
  const e = kind === 'tactic' ? TACTICS.resolve(name) : CONSTRUCTS.resolve(name);
  if (!e) return null;
  if (lessonId && !introducedBy(e, lessonId)) report.warn(where.file, where.line, `{{${kind} ${name}}} is first introduced in ${e.firsts.map((f) => f.lesson).join(', ')}, after ${lessonId} (§3.7)`);
  return { href: `${url('reference')}#${anchorOf(kind === 'tactic' ? 'tactic' : 'name', kind === 'tactic' ? e.id : name)}`, title: e.meaning || '' };
}

const FIGURES = new Map(); // id -> { row, chapter }
const chapterJsonFiles = [
  ...ls(join(ROOT, 'chapters')).map((d) => join('chapters', d)),
  ...ls(join(ROOT, 'math', 'chapters')).map((d) => join('math', 'chapters', d)),
].filter((d) => existsSync(join(ROOT, d, 'chapter.json')));
for (const d of chapterJsonFiles) {
  const p = join(ROOT, d, 'figures', 'figures.json');
  if (!existsSync(p)) continue;
  for (const row of readJson(p).figures || []) FIGURES.set(row.id, { row, folder: d.split('\\').join('/') });
}

/* ------------------------------------------------------------------ */
/* Content discovery                                                   */
/* ------------------------------------------------------------------ */

const chapters = [];
const MISC = new Set([...MISCONCEPTIONS.keys(), ...cfg.ai_tags]);
for (const d of chapterJsonFiles) {
  const meta = readJson(join(ROOT, d, 'chapter.json'));
  const folder = d.split('\\').join('/');
  for (const t of meta.local_tags || []) MISC.add(typeof t === 'string' ? t : t.tag);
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
const PARTS = [];
for (const c of chapters) if (!PARTS.some((p) => p.id === c.part)) PARTS.push({ id: c.part, title: c.part_title || '' });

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
  for (const f of ls(join(ROOT, ch.folder, 'lessons')).filter((x) => /^\d\d-[a-z0-9-]+\.md$/.test(x))) {
    const file = `${ch.folder}/lessons/${f}`;
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'lesson needs front matter'); continue; }
    const id = `${ch.n}-${f.slice(0, 2)}`;
    const entry = ch.entries.get(id) || null;
    lint.lintLessonFrontMatter(fm.data, file, id, cfg, entry, report);
    const slug = f.replace(/\.md$/, '');
    if (entry && entry.slug && slug !== `${f.slice(0, 2)}-${entry.slug}`) report.error(file, 0, `file name should be ${f.slice(0, 2)}-${entry.slug}.md (the slug in chapter.json)`);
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
  for (const d of ls(join(ROOT, ch.folder, 'exercises')).filter((x) => isDir(join(ROOT, ch.folder, 'exercises', x)))) {
    const m = /^(\d\d)-(ex\d+m?|st)-[a-z0-9-]+$/.exec(d) || /^(mx)-[a-z0-9-]+$/.exec(d);
    const path = `${ch.folder}/exercises/${d}`;
    if (!m) { report.error(path, 0, 'exercise folder must be LL-exK-slug, LL-exKm-slug, LL-st-slug or mx-slug (§7.1)'); continue; }
    const id = m[1] === 'mx' ? `${ch.n}-mx` : `${ch.n}-${m[1]}-${m[2]}`;
    const file = `${path}/README.md`;
    if (!existsSync(join(ROOT, file))) { report.error(file, 0, 'exercise README.md is missing'); continue; }
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'exercise README needs front matter'); continue; }
    lint.lintExerciseFrontMatter(fm.data, file, id, report);
    if (!/(^|\n)Done when: `\.\/prove check [^`]+` prints "[^"]+"\.?\s*$/.test(fm.body.trimEnd())) report.error(file, 0, 'exercise README must end with: Done when: `./prove check <id>` prints "<goal line>".');
    ch.exercises.push({ id, dir: d, path, file, fm: fm.data, body: fm.body, bodyLine: fm.bodyLine });
  }
}
const lessonById = new Map(lessons.map((l) => [l.id, l]));
const LENSES = ['code', 'math', 'both'];
const LENS_NAME = { code: 'Code', math: 'Math', both: 'Both' };
const PATH_CHAPTERS = chapters.map((c) => ({ n: c.n, lessons: [...c.entries.values()] }));
const ENTRY = new Map(PATH_CHAPTERS.flatMap((c) => c.lessons.map((l) => [l.id, { ...l, ch: c.n }])));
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

function page({ path, title, description, main, bodyClass = '', strip = '', head = '' }) {
  const canonical = ORIGIN + path;
  const html = LAYOUT
    .replace(/\{\{(\w+)\}\}/g, (all, k) => ({
      title: escapeHtml(title),
      description: escapeHtml(description || cfg.blurb),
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
    }[k] ?? all))
    .replace(/(<nav class="nav"[^>]*>)([\s\S]*?)(<\/nav>)/, (all, open, links, close) => open + links.replace(`<a href="${path}">`, `<a href="${path}" aria-current="page">`) + close);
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
    `${opts.intro || ''}<div class="lab-stage"><div class="lab-static">${stat}</div></div>` +
    `<p class="lab-status" role="status" aria-live="polite"></p>` +
    `<p class="lab-note">${LAB_NOTE}</p>${text}</figure>`;
}

function theaterData(key, where) {
  const st = loadStates(key, where);
  if (!st) return null;
  const d = decl0(st);
  const srcPath = leanSourcePath(key);
  if (!srcPath) report.error(where.file, where.line, `no Lean source for states key ${key} (chapters/${key}.lean)`);
  const source = srcPath ? readRepo(srcPath).replace(/\r\n?/g, '\n') : '';
  return { st, d, srcPath, source, hide: guardedLines(source) };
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
  const st = loadStates(key, where);
  if (!st) return null;
  const dead = [];
  for (const d of String(deadSpec || '').split(/[\s,]+/).filter(Boolean)) {
    const m = /^(.+)@([A-Za-z][\w-]*)$/.exec(d);
    if (!m) { report.error(where.file, where.line, `:::tree dead=${d}: write dead=<key>@<anchor>`); continue; }
    const ds = loadStates(m[1], where);
    if (ds) dead.push({ decl: decl0(ds), anchor: m[2] });
  }
  const wide = goalTreeSvg(decl0(st), { id, dead });
  const narrow = goalTreeSvg(decl0(st), { id: `${id}n`, dead, layout: 'indented' });
  wide.problems.forEach((x) => report.error(where.file, where.line, `:::tree ${key}: ${x}`));
  const hasDelta = /class="fig-delta"/.test(wide.svg);
  return { art: `<div class="fig-art tree-art" tabindex="0" role="group" aria-label="Goal tree; scrolls sideways if it is wider than the screen"><div class="tree-wide">${wide.svg}</div><div class="tree-narrow">${narrow.svg}</div></div>`, text: wide.text, dead: dead.length > 0, hasDelta, model: wide };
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
    const data = { v: 1, key: model, file: t.st.raw.file || model, decl: t.d.decl, toolchain: t.st.raw.toolchain || null, source: stripLabels(t.source).text, steps: t.st.raw.steps };
    const lines = t.st.decls[0].steps.map((s) => (s.range ? s.range[2] - s.range[0] + 1 : 1));
    for (const s of t.d.steps) for (const g of [...s.before, ...s.after]) if (g.text.split('\n').length > 12) report.warn(L.file, line, `step ${s.n} of ${model} shows a goal longer than 12 lines; choose a more readable anchor (§10.4)`);
    void lines;
    const target = `assets/data/proof-theater/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const note = t.hide.size ? '<p class="muted small">Lines that pin Lean’s messages with <code>#guard_msgs</code> are left out here; they are in the file.</p>' : '';
    const stat = `<div class="pt-static"><div class="pt-srcwrap"><p class="lbl">Source <code class="path">${escapeHtml(t.srcPath || model)}</code></p>${sourceHtml(t.source, 1, { hide: t.hide, hideNote: '-- a #guard_msgs check, left out here' })}${note}</div>${stepsHtml(t.d)}</div>`;
    const text = '<details class="lab-text pt-open"><summary>Open your own proof</summary><p>Run <code>./prove goals &lt;file&gt; --json</code>, then choose <code>.prove-out/proof-states.json</code> here. The file is read in your browser and never uploaded. This needs JavaScript.</p></details>';
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'tactic-predictor') {
    const p = join(ROOT, 'generated', 'labs', 'tactic-predictor', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab data generated/labs/tactic-predictor/${model}.json`); return ''; }
    const data = readJson(p);
    const probs = checkPredictor(data);
    probs.forEach((x) => report.error(rel(p), 0, x));
    if (probs.length) return '';
    const target = `assets/data/tactic-predictor/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = data.anchors.map((a) => `<div class="tp-static"><p class="tp-at"><span class="lbl">At ${escapeHtml(a.anchor)}</span> ${a.prompt ? glyphs(a.prompt) : ''}</p>${goalsHtml(a.before, { label: 'Goal' })}` +
      `<details class="lab-text"><summary>Every recorded outcome (open after you predict)</summary><div class="table-wrap"><table class="tp-table"><thead><tr><th scope="col">Tactic</th><th scope="col">What Lean did</th></tr></thead><tbody>` +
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
    const stat = tables.map(({ f, t, parsed }) => `<div class="tt-static"><p class="tt-f"><code>${glyphs(showProp(parsed.ast))}</code></p>` +
      `<details class="lab-text"><summary>The truth table (open after you predict)</summary>${truthTableHtml(t, parsed, data.skin)}<p class="muted small">Lean checks the verdict with <code>${glyphs(toLean(parsed, t.verdict))}</code>.</p></details></div>`).join('');
    return labFrame(id, n, target, cap, capHtml, stat, '', { intro });
  }
  if (id === 'quantifier-game') {
    // Tier B: hand-written statements over Fin k; CI decides each one in Lean (site/tools/quantifier-game-lean.mjs).
    const p = join(ROOT, 'labs', 'models', 'quantifier-game', `${model}.json`);
    if (!existsSync(p)) { report.error(L.file, line, `no lab model labs/models/quantifier-game/${model}.json`); return ''; }
    const data = readJson(p);
    const { problems, statements } = checkQuantModel(data);
    problems.forEach((x) => report.error(rel(p), 0, x));
    if (problems.length) return '';
    const target = `assets/data/quantifier-game/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = statements.map(({ st, ast, truth }) => `<div class="qg-static"><p class="qg-stmt"><span class="lbl">Statement</span> <code>${glyphs(showStatement(st, ast))}</code></p>` +
      `<p class="muted small">${st.quantifiers.map((q) => `${escapeHtml(q.var)} ranges over 0 to ${q.k - 1}`).join('; ')}.${st.note ? ` ${renderInline(st.note, { file: rel(p) })}` : ''}</p>` +
      `<details class="lab-text"><summary>Is it true? (open after you predict)</summary><p><span class="lbl">The statement</span> is ${truth ? 'true: ∃ has an answer to every pick ∀ can make' : 'false: ∀ has a pick that ∃ cannot answer'}.</p>` +
      `<p class="muted small">Lean checks it with <code>${glyphs(quantLean(st, ast).example)}</code>.</p></details></div>`).join('');
    const text = '<p class="muted small">∀ picks, ∃ answers, in the order the statement names them. ∃ wins when the body holds for the values picked. With JavaScript you play one side against the course.</p>';
    return labFrame(id, n, target, cap, capHtml, stat, text, { intro });
  }
  if (id === 'goal-tree') {
    // Tier A: the same generated states as Proof Theater, drawn as a tree that grows step by step.
    const t = treeFigure(model, kv.dead, where, `${n}-t`);
    if (!t) return '';
    const d = decl0(loadStates(model, where));
    const first = (x) => String(x || '').split('\n')[0];
    const data = {
      v: 1, key: model, decl: d.decl, dead: kv.dead || null,
      steps: d.steps.map((s, k) => ({ n: k + 1, tactic: s.tactic, label: s.label, line: s.range ? s.range[0] : null, on: s.before[0]?.mvar || null, failed: s.failed, messages: s.messages })),
      nodes: t.model.nodes.map((x) => ({
        id: x.id, text: x.goal.text, born: x.born, closedAt: x.closedAt, closedBy: x.closedBy ? first(x.closedBy.tactic) : null, failedBy: x.failedBy ? first(x.failedBy) : null,
        sorry: x.sorry, dead: x.dead, delta: deltaText(x.delta), via: x.via ? { tactic: first(x.via.tactic), label: x.via.label } : null,
      })),
    };
    const target = `assets/data/goal-tree/${model}${kv.dead ? `.${kv.dead.replace(/[^\w.-]+/g, '_')}` : ''}.json`;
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
    const stat = defsHtml + traces.map((t) => `<div class="es-static"><p class="es-title"><span class="lbl">Trace</span> ${glyphs(t.title)}${t.binders ? ` <code>${glyphs(t.binders)}</code>` : ''}</p>` +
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
    dataFiles.set(target, JSON.stringify(data));
    const code = (t) => `<pre tabindex="0"><code>${highlightLean(t)}</code></pre>`;
    const stat = `<div class="ma-static"><p class="lbl">The implementation <code class="path">${escapeHtml(data.source)}</code></p>${code(data.implText)}` +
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

/** Mutation Arena: one mutant as a one-line change or its WHAT.md line, and the kill table. */
function arenaMutantHtml(m) {
  return m.kind === 'hand' ? `<span class="ma-what">${glyphs(m.what)}</span> <span class="muted small">(hand-written)</span>`
    : `<span class="ma-diff">line ${m.line}: <code class="ma-before">${highlightLean(m.before.trim())}</code> <span aria-hidden="true">→</span><span class="vh"> becomes </span> <code class="ma-after">${highlightLean(m.after.trim())}</code></span>`;
}
function arenaTableHtml(data) {
  const cell = (k) => `<td class="${k ? 'ma-k' : 'ma-s'}"><span class="g" aria-hidden="true">${k ? '✗' : '·'}</span> ${k ? 'rejects' : 'accepts'}</td>`;
  return `<div class="table-wrap"><table class="ma-table"><thead><tr><th scope="col">Mutant</th>${data.statements.map((st) => `<th scope="col"><code>${escapeHtml(st.name)}</code></th>`).join('')}</tr></thead><tbody>` +
    data.mutants.map((m) => `<tr><th scope="row">${m.id}</th>${data.statements.map((st) => cell(m.killedBy.includes(st.name))).join('')}</tr>`).join('') + '</tbody></table></div>';
}

/** Spot the Plausible Proof: what the tools said, the flagged lines and the tag (static view and reveal). */
function verdictsHtml(data, suspect) {
  const v = `<ul class="plain pp-verdicts">${data.verdicts.map((x) => `<li class="${x.flag ? 'flag' : 'clear'}"><p class="lbl"><span class="g" aria-hidden="true">${x.flag ? '✗' : '✓'}</span> ${escapeHtml(x.tool)} <span class="vh">${x.flag ? '(flags a problem)' : '(no problem found)'}</span></p><pre tabindex="0">${glyphs(x.says)}</pre></li>`).join('')}</ul>`;
  const lines = data.suspect.length ? `<p class="lbl">Lines that carry the flaw</p><ul class="plain">${data.suspect.map((x) => `<li><span class="lid">line ${x.lines.join(', ')}</span> ${renderInline(x.why, {})}</li>`).join('')}</ul>` : '<p>No line carries a flaw: the proof is correct as stated.</p>';
  return `${v}${lines}<p class="pp-tag"><span class="lbl">Tag</span> <code>${escapeHtml(data.tag)}</code></p>`;
  void suspect;
}

const RESULT_WORD = { progress: ['→', 'progress'], closed: ['✓', 'closes the goal'], error: ['✗', 'error'], 'no-change': ['=', 'no change'] };
function outcomeHtml(c) {
  const [g, w] = RESULT_WORD[c.result];
  return `<p class="tp-res r-${c.result}"><span class="g" aria-hidden="true">${g}</span> ${w}</p>${c.result === 'error' ? '' : goalsHtml(c.after, { label: 'Goals after' })}${messagesHtml(c.messages || [])}`;
}

function truthTableHtml(t, parsed, skin) {
  const head = (a) => (skin === 'sets' ? `x ∈ ${a}` : a);
  const cell = (v) => `<td class="tv-${v ? 't' : 'f'}"><span aria-hidden="true">${v ? 'T' : 'F'}</span><span class="vh">${v ? 'true' : 'false'}</span></td>`;
  return `<div class="table-wrap"><table class="tt-table"><thead><tr>${t.atoms.map((a) => `<th scope="col">${escapeHtml(head(a))}</th>`).join('')}<th scope="col">${glyphs(showProp(parsed.ast))}</th></tr></thead><tbody>` +
    t.rows.map((r) => `<tr>${t.atoms.map((a) => cell(r.env[a])).join('')}${cell(r.value)}</tr>`).join('') + `</tbody></table></div>` +
    `<p class="tt-verdict"><span class="lbl">Verdict</span> ${t.verdict === 'tautology' ? 'true in every row' : t.verdict === 'contradiction' ? 'false in every row' : 'true in some rows, false in others'}</p>`;
}

/* ------------------------------------------------------------------ */
/* Lesson pages                                                        */
/* ------------------------------------------------------------------ */

function renderFigure(L, fid, kv, where, figUses) {
  const reg = FIGURES.get(fid);
  if (!reg) { report.error(where.file, where.line, `figure ${fid} is not in any figures/figures.json register (§4.10)`); return ''; }
  const dir = join(ROOT, reg.folder, 'figures');
  const files = ls(dir).filter((f) => f.startsWith(`${fid}-`) && f.endsWith('.svg'));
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
  const cap = (kv.caption || '').replace(/^What you['’]re looking at:\s*/, '');
  const fctx = { file: L.file, error: (m) => report.error(L.file, where.line, m) };
  const body = frames.length > 1
    ? `<ol class="fig-frames" data-frames="${frames.length}">${frames.map((s, k) => `<li class="fig-frame"><p class="lbl">Frame ${k + 1} of ${frames.length}</p>${s}</li>`).join('')}</ol>`
    : frames[0];
  return `<figure class="figure" id="fig-${fid.toLowerCase()}"><div class="fig-art">${body}</div>` +
    `<figcaption><span class="lbl">Figure ${escapeHtml(fid)}</span> <strong>What you’re looking at:</strong> ${renderInline(cap, fctx, where.line)}` +
    `<span class="misread"><span class="lbl">Do not read this as</span> ${renderInline(kv.misread || reg.row.misread || '', fctx, where.line)}</span></figcaption></figure>`;
}

function renderDoc(md, file, line0, opts = {}) {
  let src = md.replace(/\r\n?/g, '\n');
  if (opts.dropTitle !== false) src = src.replace(/^((?:\s*<!--[\s\S]*?-->)*)\s*#\s+.*\n/, '$1\n');
  src = src.replace(/^#\s+/gm, '## ').replace(/!\[([^\]]*)\]\(([^)]*)\)/g, '$1');
  return render(src, {
    file, line0, link: resolveLink, highlight: highlightLean, base: BASE,
    error: (m, l) => report.warn(file, l, m), warn: (m, l) => report.warn(file, l, m),
    lesson: (id) => lessonById.get(id) ? { href: lessonById.get(id).href, title: lessonById.get(id).title } : null,
    tactic: (name, o) => registryLink('tactic', name, { file, line: o?.line }, opts.lessonId),
    name: (c, o) => registryLink('name', c, { file, line: o?.line }, opts.lessonId),
    time: (n, lens, o) => chapterTime(n, lens, { file, line: o?.line }),
    fact: (k, f, o) => factValue(k, f, { file, line: o?.line }, o),
    output: (k, o) => renderOutput(k, { file, line: o?.line }, o?.expected),
    version: (w) => versionOf(w),
    idPrefix: opts.idPrefix || '',
  });
}

function hintBody(ch, title) {
  const h = ch.hints.get(title);
  if (!h) return null;
  return renderDoc(h.lines.join('\n'), `${ch.folder}/HINTS.md`, h.line, { dropTitle: false });
}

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
      `<p class="ex-path"><span class="lbl">Repo</span> <code class="path">${escapeHtml(e.path)}/</code></p>` +
      `<div class="hints"><p class="lbl">Hints</p>${hintLadder(L.ch, e.id)}</div>` +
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
  return `<div class="exercises">${out.join('')}</div>`;
}

/**
 * §10.6: every Essentials Warm-up and Core item (both lens variants) gets a live link to an
 * ungraded browser version of its starter, so Essentials can be worked in the browser. The
 * starter is the item's .lean file as shipped (course labels removed); a long one is fetched by URL.
 */
function browserVersion(L, e) {
  if (!ESSENTIALS.has(L.id) || !['warm-up', 'core'].includes(e.fm.tier)) return '';
  const files = ls(join(ROOT, e.path)).filter((f) => f.endsWith('.lean'));
  if (!files.length) { report.warn(e.file, 0, `${e.id} is an Essentials ${e.fm.tier} item but has no .lean starter for its browser version (§10.6)`); return ''; }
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

function renderCard(c, cls = '') {
  const ctx = { file: c.lesson.file, link: resolveLink, error: (m) => report.error(c.lesson.file, c.line, m) };
  return `<article class="card ${cls}" data-card="${escapeHtml(c.id)}"><p class="card-k"><span class="lid">${escapeHtml(c.id)}</span> from <a href="${c.lesson.href}">${escapeHtml(c.lesson.title)}</a></p>` +
    `<p class="card-q">${renderInline(c.q || '', ctx)}</p>` +
    `<details class="card-a"><summary>Show answer</summary><p>${renderInline(c.a || '', ctx)}</p></details></article>`;
}

function summaryLine(keys) {
  for (const k of keys) {
    const p = join(ROOT, 'generated', 'out', `${k}.txt`);
    if (!existsSync(p)) continue;
    const line = readFileSync(p, 'utf8').split('\n').find((x) => /^(goal met|goal not met|expect)/.test(x.trim()));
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

function buildLesson(L, k) {
  const perBeat = {};
  const used = new Set();
  const figUses = { count: 0 };
  // Pre-scan the labs so :::steps can link to a Proof Theater on the same page, whatever the order.
  const labScan = [...L.body.matchAll(/^:::lab\s+(\S+)(.*)$/gm)].map((m, i) => ({ id: m[1], model: (/model=(\S+)/.exec(m[2]) || [])[1], n: `lab-${i + 1}` }));
  let labIdx = 0;
  const theaterFor = (key) => labScan.find((x) => x.id === 'proof-theater' && x.model === key);
  const where = (o) => ({ file: L.file, line: o?.line });
  let treeN = 0;
  const ctxBase = {
    file: L.file, lessonId: L.id, link: resolveLink, highlight: highlightLean, base: BASE,
    error: (m, l) => report.error(L.file, l, m), warn: (m, l) => report.warn(L.file, l, m),
    fact: (key, field, o) => { used.add(key.split('#')[0]); return factValue(key, field, where(o), o); },
    output: (key, o) => { used.add(key); return renderOutput(key, where(o), o?.expected); },
    readError: (key, body, o) => { used.add(key); return renderReadError(key, body, where(o)); },
    builtBut: function (key, prompt, body, o) { if (key) used.add(key); return renderBuiltBut(key, prompt, body, where(o), this); },
    state: (key, anchor, which, o) => {
      const s = findStep(key, anchor, where(o));
      if (!s) return '';
      for (const g of [...s.before, ...s.after]) if (g.text.split('\n').length > 12) report.warn(L.file, o.line, `the state at ${key}@${anchor} is longer than 12 lines; choose a more readable anchor (§10.4)`);
      return stateHtml(s, { key, which, anchor });
    },
    steps: (key, o) => {
      const st = loadStates(key, where(o));
      if (!st) return '';
      const t = theaterFor(key);
      if (!t) report.warn(L.file, o.line, `:::steps ${key} has no Proof Theater lab with the same model on this page to link to`);
      return stepsHtml(decl0(st), { theaterHref: t ? `#${t.n}` : null });
    },
    tree: (key, o) => {
      const t = treeFigure(key, o?.kv?.dead, where(o), `tree-${++treeN}`);
      return t ? `<figure class="figure tree">${t.art}<figcaption><span class="lbl">Goal tree</span> <code class="path">${escapeHtml(key)}</code>, generated from Lean’s proof states.${t.dead ? ' The dashed branch is a wrong choice from another run of the same proof, drawn from its own generated states.' : ''}${t.hasDelta ? ' The small line on a card lists the hypotheses the step added (+) or removed (−).' : ''}</figcaption>` +
        `<details class="lab-text"><summary>Text view of the tree</summary>${t.text}</details></figure>` : '';
    },
    goals: (key, anchor, o) => { const s = findStep(key, anchor, where(o)); return s ? inlineGoalsHtml(s) : ''; },
    figure: (fid, kv, o) => renderFigure(L, fid, kv, where(o), figUses),
    misconception: (id) => MISCONCEPTIONS.get(id) || null,
    tactic: (name, o) => registryLink('tactic', name, where(o), L.id),
    name: (c, o) => registryLink('name', c, where(o), L.id),
    live: (key, decl, o) => {
      const p = leanSourcePath(key);
      if (!p) { report.error(L.file, o.line, `{{live ${key}}}: no file chapters/${key}.lean`); return ''; }
      const src = liveSource(stripLabels(readRepo(p)).text, decl);
      if (src === null) { report.error(L.file, o.line, `{{live ${key}#${decl}}}: no declaration ${decl} in ${p}`); return ''; }
      if (src.length > MAX_CODE) { report.error(L.file, o.line, `{{live ${key}}}: the source is over ${MAX_CODE} characters; link the raw file with #url= instead (§10.6)`); return ''; }
      if (decodeLiveLink(liveLink(src)).source !== src) report.error(L.file, o.line, `{{live ${key}}}: the link does not decode to its source (§10.6)`);
      const a = `<a class="ext live-a" href="${escapeHtml(liveLink(src))}" rel="noopener noreferrer">Open <code>${escapeHtml(decl || p.split('/').pop())}</code> in the Lean playground</a> <span class="live-cap muted">${escapeHtml(CAVEAT)}</span>`;
      return o.block ? `<p class="live">${a}</p>` : `<span class="live">${a}</span>`;
    },
    version: (w) => versionOf(w),
    lesson: (id) => { const x = lessonById.get(id); return x ? { href: x.href, title: x.title } : null; },
    lab: (id, kv, line, body) => { const n = labScan[labIdx++]?.n || `lab-x${labIdx}`; return renderLab(L, id, kv, line, body, n); },
    exercises: (line) => renderExercises(L, line),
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
      const ids = (Array.isArray(L.fm.recall) ? L.fm.recall : []).map(String);
      const cards = ids.map((id) => cardById.get(id)).filter(Boolean);
      for (const id of ids) if (!cardById.has(id)) report.warn(L.file, b.line, `recall card ${id} is not in any built lesson yet`);
      body += `<div class="recall" data-recall="${escapeHtml(ids.join(' '))}">${cards.map((c) => renderCard(c)).join('')}` +
        `${cards.length ? '' : '<p class="muted">No earlier cards yet.</p>'}</div><p class="skip-recall"><a href="#commit">Skip recall</a> <span class="muted">Recall is never required.</span></p>`;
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
  lint.lintLesson({ file: L.file, id: L.id, fm: L.fm, cfg, pre: L.split.pre, beats: L.split.beats, perBeat, misc: MISC, leanFiles, exists, readRepo }, report);
  const allows = Object.values(perBeat).flatMap((c) => c.allows || []);
  lint.lintProse(L.file, L.body.replace(/^```card[\s\S]*?^```/gm, ''), L.bodyLine, report, allows);
  lint.lintHandTyped(L.file, L.body, L.bodyLine, report, allows);
  L.directives = directives;

  // Per-lens time (§2.7): minutes minus the reading time of passages marked familiar for that lens.
  const famWords = (lens) => directives.filter((d) => d.name === 'familiar' && d.args.pos[0] === lens).reduce((s, d) => s + lint.wordCount(d.body), 0);
  const lensMin = (lens) => Math.max(1, Math.round(L.fm.minutes - famWords(lens) / READ_WPM));
  L.lensMinutes = { code: lensMin('code'), math: lensMin('math'), both: L.fm.minutes };

  // Sticky repo strip: path, command, expected summary, Proof Theater, Tactics so far.
  const keys = [...new Set([...directives.filter((d) => d.name === 'expected').map((d) => d.args.pos[0]), ...used].filter(Boolean))];
  const sum = summaryLine(keys);
  const cmd = `./prove check ${L.id}`;
  const pt = labScan.find((x) => x.id === 'proof-theater');
  const sofar = tacticsSoFar(L);
  const strip = `<aside class="strip" aria-label="Repository"><div class="strip-in"><div class="strip-row">` +
    `<span class="lbl">Repo</span><code class="path">${escapeHtml(L.ch.folder)}/</code>` +
    `<span class="cmd"><code>${cmd}</code><button type="button" class="copy" data-copy="${cmd}" hidden>Copy</button></span>` +
    `${sum ? `<span class="exp"><span class="lbl">Expect</span><code>${escapeHtml(sum)}</code></span>` : ''}` +
    `${pt ? `<a class="strip-pt" href="#${pt.n}">Open this state in Proof Theater</a>` : ''}` +
    `${sofar.length ? `<details class="sofar" data-by-path="${escapeHtml(JSON.stringify(tacticsByPath(L)))}"><summary>Tactics so far</summary><p>${sofar.map((t) => `<code>${glyphs(t)}</code>`).join(' ')}</p><p class="muted small">In course order; choose a path and this card follows it.</p></details>` : ''}` +
    `</div><button type="button" class="strip-toggle" aria-expanded="true" hidden>Hide</button></div></aside>`;

  const prev = lessons[k - 1], next = lessons[k + 1];
  const ess = ESSENTIALS.has(L.id);
  const toc = sections.map((s) => `<a href="#${s.id}">${BEAT_TITLE[s.name]}</a>`).join('');
  const head = `<header class="sec hero-l"><p class="label"><span class="lid">${L.id}</span></p><div>` +
    `<p class="kicker"><a href="${L.ch.href}">Chapter ${L.ch.n} · ${escapeHtml(L.ch.title)}</a></p>` +
    `<h1>${glyphs(L.title)}</h1><ul class="meta"><li>${L.fm.minutes} min core</li>` +
    `<li class="lens-time" data-code="${L.lensMinutes.code}" data-math="${L.lensMinutes.math}" data-both="${L.lensMinutes.both}">Code lens ${L.lensMinutes.code} min · Math lens ${L.lensMinutes.math} min</li>` +
    `<li>${ess ? '<span class="trk"><span aria-hidden="true">◆</span> Essentials</span>' : L.fm.track === 'mastery' ? 'Mastery' : 'Core'}</li>` +
    `${L.fm.lab && L.fm.lab !== 'none' ? `<li>Lab: ${escapeHtml(labName(L.fm.lab))}</li>` : ''}` +
    `${Number(L.fm.milestone) > 0 ? `<li>Milestone ${L.fm.milestone}</li>` : ''}` +
    `<li>Skills: ${(L.fm.skills || []).map(escapeHtml).join(', ')}</li></ul>` +
    `<nav class="toc" aria-label="Lesson beats">${toc}</nav></div></header>`;
  const end = `<section class="sec end" aria-label="Next steps"><p class="label">Done?</p><div class="body">` +
    `<p class="done-row"><button type="button" class="btn primary mark-done" data-lesson="${L.id}" hidden>Mark lesson done</button><span class="done-state muted" aria-live="polite"></span></p>` +
    `<nav class="pn" aria-label="Previous and next">` +
    `${prev ? `<a class="prev" href="${prev.href}"><span class="lbl">Previous</span><span class="lid">${prev.id}</span> ${glyphs(prev.title)}</a>` : '<span></span>'}` +
    `${next ? `<a class="next" href="${next.href}"><span class="lbl">Next</span><span class="lid">${next.id}</span> ${glyphs(next.title)}</a>` : `<a class="next" href="${BASE}"><span class="lbl">Next</span>Back to the course map</a>`}` +
    `</nav></div></section>`;
  const needs = (n) => directives.some((d) => n.includes(d.name));
  page({
    path: L.href,
    title: `${L.title} · ${L.id} · ${cfg.short}`,
    description: `Lesson ${L.id} of ${cfg.title}: ${L.title}. Chapter ${L.ch.n}, ${L.ch.title}.`,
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

const minutesOf = (ls2) => ls2.reduce((n, l) => n + (Number.isInteger(l.fm.minutes) ? l.fm.minutes : 0), 0);
const lensOf = (l) => ({ lane: l.fm.lane, branch: l.fm.branch });
/** Generated minutes of some built lessons for one lens (§2.7: minutes minus familiar passages). */
const lensMinutesOf = (ls2, lens) => ls2.filter((l) => onLens(lensOf(l), lens)).reduce((n, l) => n + (l.lensMinutes ? l.lensMinutes[lens] : Number(l.fm.minutes) || 0), 0);
/** {{time NN lens}} in a chapter README, exercise README or HINTS (DECISIONS/open-05-readme-times). */
function chapterTime(n, lens, where) {
  const c = chapters.find((x) => x.n === n);
  if (!c || !c.built || !c.lessons.length) { report.warn(where.file, where.line, `{{time ${n} ${lens}}}: chapter ${n} has no built lessons`); return null; }
  return fmtMinutes(lensMinutesOf(c.lessons, lens));
}
const sec = (label, html, id) => `<section class="sec"${id ? ` id="${id}"` : ''}><h2 class="label">${escapeHtml(label)}</h2><div class="body">${html}</div></section>`;

function lessonRow(l) {
  const ess = ESSENTIALS.has(l.id);
  return `<li data-lesson="${l.id}"${ess ? ' data-essentials=""' : ''}><a href="${l.href}"><span class="lid">${l.id}</span><span class="lt">${glyphs(l.title)}</span>` +
    `<span class="lm">${ess ? '<span class="trk" title="Essentials"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span> ' : ''}${l.fm.minutes} min</span>` +
    `<span class="ld" data-done-for="${l.id}"></span></a></li>`;
}

let outTexts = null;
function generatedOutputs() {
  if (outTexts) return outTexts;
  const walk = (d) => ls(d).flatMap((e) => (isDir(join(d, e)) ? walk(join(d, e)) : e.endsWith('.txt') ? [join(d, e)] : []));
  outTexts = walk(join(ROOT, 'generated', 'out')).map((f) => lint.normOutput(readFileSync(f, 'utf8')));
  return outTexts;
}

function buildChapter(c) {
  for (const f of ['CONCEPTS.md', 'HINTS.md']) {
    const p = join(ROOT, c.folder, f);
    if (existsSync(p)) lint.lintCopiedOutput(`${c.folder}/${f}`, readFileSync(p, 'utf8'), generatedOutputs(), report);
  }
  const core = minutesOf(c.lessons);
  const lessonsHtml = `<ol class="lessons big">${c.lessons.map(lessonRow).join('')}</ol>`;
  const body = c.body.replace(/^##\s+Lessons?\b[\s\S]*?(?=^##\s|(?![\s\S]))/im, '');
  const readme = renderDoc(body, c.file, c.bodyLine);
  lint.lintProse(c.file, c.body, c.bodyLine, report);
  const extra = [];
  // Reviews and AI items get the same four-level ladder as gates when HINTS.md has one (§5.7).
  const ladder = (id) => (c.hints.has(`${id} hint 1`) ? `<div class="hints"><p class="lbl">Hints</p>${hintLadder(c, id)}</div>` : '');
  if (isDir(join(ROOT, c.folder, 'review'))) extra.push(`<li id="${c.n}-review"><span class="lid">${c.n}-review</span> Review a teammate’s proof · <code class="path">${c.folder}/review/</code> · <code>./prove check ${c.n}-review</code>${ladder(`${c.n}-review`)}</li>`);
  for (const d of ls(join(ROOT, c.folder, 'ai')).filter((x) => isDir(join(ROOT, c.folder, 'ai', x)))) {
    const k = d.split('-')[0];
    extra.push(`<li id="${c.n}-ai${k}"><span class="lid">${c.n}-ai${k}</span> AI item · <code class="path">${c.folder}/ai/${d}/</code> · <code>./prove check ${c.n}-ai${k}</code>${ladder(`${c.n}-ai${k}`)}</li>`);
  }
  if (isDir(join(ROOT, c.folder, 'gate'))) extra.push(`<li id="${c.n}-gate"><span class="lid">${c.n}-gate</span> Gate · <code>./prove check ${c.n}-gate</code><div class="hints"><p class="lbl">Hints</p>${hintLadder(c, `${c.n}-gate`)}</div></li>`);
  if (isDir(join(ROOT, c.folder, 'gate', 'twin'))) extra.push(`<li id="${c.n}-gate-twin"><span class="lid">${c.n}-gate-twin</span> Gate twin, another domain · <code>./prove check ${c.n}-gate-twin</code><div class="hints"><p class="lbl">Hints</p>${hintLadder(c, `${c.n}-gate-twin`)}</div></li>`);
  lint.lintChapterLessons(c, c.lessons.map((l) => l.directives || []), report);
  const main = `<header class="sec hero-c"><p class="label">Chapter</p><div><p class="bignum">${c.n}</p><h1>${glyphs(c.title)}</h1>` +
    `<p class="kicker">Part ${escapeHtml(c.part)} · ${escapeHtml(c.part_title || '')}</p><ul class="meta"><li>${c.lessons.length} lesson${c.lessons.length === 1 ? '' : 's'}</li><li>${fmtMinutes(core)} of core lessons</li>` +
    `<li>Skills: ${(c.fm.skills || []).map(escapeHtml).join(', ')}</li></ul></div></header>` +
    sec('Lessons', lessonsHtml) + sec('About', readme) + (extra.length ? sec('Beyond the lessons', `<ul class="plain">${extra.join('')}</ul>`) : '');
  page({ path: c.href, title: `${c.n} · ${c.title} · ${cfg.short}`, description: `Chapter ${c.n} of ${cfg.title}: ${c.title}.`, bodyClass: 'is-chapter', main, head: `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` });
}

function simplePage(path, label, title, bodyHtml, opts = {}) {
  const main = `<header class="sec hero-c"><p class="label">${escapeHtml(label)}</p><div><h1>${escapeHtml(title)}</h1>${opts.lede ? `<p class="lede">${opts.lede}</p>` : ''}</div></header>${bodyHtml}`;
  page({ path, title: `${title} · ${cfg.short}`, description: opts.description, bodyClass: opts.bodyClass || 'is-page', main, head: pageCss + (opts.head || '') });
}

/* ------------------------------------------------------------------ */
/* Paths, lenses and generated hours (§3.4, §4.2, §10.3)               */
/* ------------------------------------------------------------------ */


let pathCache = null;
/** Every path in site/paths.json, expanded as the engine expands it, with per-lens counts and generated minutes. */
function pathData() {
  if (pathCache) return pathCache;
  pathCache = Object.entries(PATHS.paths || {}).map(([name, def]) => {
    const ex = expandPath(PATHS, PATH_CHAPTERS, name);
    const lens = Object.fromEntries(LENSES.map((k) => {
      const route = lensRoute(ex, k, ENTRY);
      const built = route.filter((id) => lessonById.has(id));
      const minutes = built.reduce((n, id) => n + (lessonById.get(id).lensMinutes?.[k] ?? lessonById.get(id).fm.minutes), 0);
      return [k, { route, built, minutes }];
    }));
    const all = new Set([...ex.lessons, ...(ex.fast || [])]);
    return { name, title: def.title || name, info: cfg.paths_info?.[name] || {}, ex, lens, all, href: url('paths', name) };
  });
  return pathCache;
}
const pathsOf = (id) => pathData().filter((p) => p.all.has(id)).map((p) => p.name);

/** Three small figures: the generated minutes of the written lessons, per lens. */
function lensTimes(p) {
  return `<table class="lt3"><caption class="vh">Lessons written so far on ${escapeHtml(p.title)}, and their generated core time, per lens</caption><thead class="vh"><tr><th scope="col">Lens</th><th scope="col">Core time written</th><th scope="col">Lessons written</th></tr></thead><tbody>` +
    LENSES.map((k) => `<tr class="l-${k}"><th scope="row">${LENS_NAME[k]} lens</th><td class="lt-t">${p.lens[k].built.length ? fmtMinutes(p.lens[k].minutes) : '—'}</td><td class="lt-n">${p.lens[k].built.length} of ${p.lens[k].route.length}</td></tr>`).join('') + '</tbody></table>';
}

function pathCard(p) {
  const n = p.lens.both.route.length;
  const caps = p.ex.steps.filter((s) => s.kind === 'capstone').map((s) => (s.choice || [s.id]).map((c) => `<code>${escapeHtml(c)}</code>`).join(' or ')).join(', then ');
  const cps = p.ex.steps.filter((s) => s.kind === 'checkpoint').map((s) => s.id).join(', ');
  return `<li class="path-card" id="path-${escapeHtml(p.name)}" data-path="${escapeHtml(p.name)}"><h3><a href="${p.href}">${escapeHtml(p.title)}</a></h3>` +
    `<p>${escapeHtml(p.info.line || '')}</p>${p.info.for ? `<p class="muted small">${escapeHtml(p.info.for)}</p>` : ''}` +
    `<ul class="facts"><li>${n} lessons</li>${cps ? `<li>checkpoints ${escapeHtml(cps)}</li>` : ''}${caps ? `<li>capstone ${caps}</li>` : ''}</ul>` +
    `<p class="lbl">Written so far</p>${lensTimes(p)}<p class="path-go"><a href="${p.href}">See the whole path</a></p></li>`;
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
  const table = `<div class="table-wrap"><table class="way-table"><thead><tr><th scope="col">If</th><th scope="col">Take</th><th scope="col">Lens</th></tr></thead><tbody>` +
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
  let parts = '';
  for (const p of PARTS) {
    const chs = chapters.filter((c) => c.part === p.id && (!opts.only || [...c.entries.keys()].some((id) => opts.only.has(id))));
    if (!chs.length) continue;
    const rows = chs.map((c) => {
      const ids = [...c.entries.keys()].filter((id) => !opts.only || opts.only.has(id));
      const title = c.built ? `<a href="${c.href}">${glyphs(c.title)}</a>` : `${glyphs(c.title)} <span class="prep">in preparation</span>`;
      const built = c.built ? c.lessons.filter((l) => ids.includes(l.id)) : [];
      const planned = ids.filter((id) => !lessonById.has(id)).map((id) => ENTRY.get(id));
      const chPaths = [...new Set(ids.flatMap(pathsOf))];
      const plannedHtml = planned.length ? `<details class="planned"><summary>${built.length ? 'Lessons still planned' : 'The planned lessons'}</summary><ol class="lessons">${planned.map((l) =>
        `<li data-lesson="${l.id}" data-paths="${pathsOf(l.id).join(' ')}"${ESSENTIALS.has(l.id) ? ' data-essentials=""' : ''}><span class="row"><span class="lid">${l.id}</span><span class="lt">${glyphs(l.title)}</span><span class="lm">${ESSENTIALS.has(l.id) ? '<span class="trk" title="Essentials"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span>' : ''}${l.lane && l.lane !== 'none' ? ` ${escapeHtml(l.lane)}` : ''}</span></span></li>`).join('')}</ol></details>` : '';
      return `<li class="ch${c.built ? '' : ' unbuilt'}" id="ch-${c.n}" data-paths="${chPaths.join(' ')}" data-lessons="${built.map((l) => l.id).join(' ')}"><div class="ch-row"><span class="num">${c.n}</span><div class="main">` +
        `<h3>${title}</h3>${built.length ? `<ol class="lessons">${built.map(lessonRow).join('')}</ol>` : ''}${plannedHtml}</div>` +
        `<ul class="facts"><li>${built.length ? `${built.length} of ${ids.length} written` : `${ids.length} planned`}</li>${built.length ? `<li>${fmtMinutes(minutesOf(built))} core</li>` : ''}<li>${escapeHtml(c.block || c.branch || '')}</li><li class="prog" data-prog></li></ul></div></li>`;
    }).join('');
    parts += `<section class="sec part"><h2 class="label">Part ${escapeHtml(p.id)}<span class="sub">${escapeHtml(p.title)}</span></h2><div class="body"><ol class="chapters">${rows}</ol></div></section>`;
  }
  return parts;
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

function buildIndex() {
  const written = lessons.length;
  const planned = ENTRY.size;
  const labsBuilt = cfg.labs.filter((l) => l.phase === 0).length;
  const stats = `<dl class="stats"><div><dt>Chapters</dt><dd>${chapters.length}</dd></div><div><dt>Lessons written</dt><dd>${written}<span class="of"> of ${planned}</span></dd></div>` +
    `<div><dt>Core time written</dt><dd>${written ? about(minutesOf(lessons)) : '—'}</dd></div><div><dt>Labs in your browser</dt><dd>${labsBuilt}</dd></div></dl>`;
  const start = browserStart();
  const first = lessons[0];
  const resume = `<div class="resume" data-resume><p class="lbl">Where you are</p><p class="resume-line">${first ? `Start with <a href="${first.href}"><span class="lid">${first.id}</span> ${glyphs(first.title)}</a>.` : 'The first lessons are being written.'}</p>` +
    `<p class="muted small">Progress stays in this browser. Nothing is sent anywhere. <a href="${url('progress')}">Your progress</a>.</p></div>`;
  const cta = `<p class="cta">${start ? `<a class="btn primary big" href="${start.href}">${start.label}</a>` : ''}<a class="btn big" href="#way-in">Choose your way in</a><a class="btn big" href="${url('start')}">Set up Lean</a></p>` +
    `<p class="cta-note muted small">${start ? `${escapeHtml(start.note)} ` : ''}Free, with no account. Lean runs on your machine or in Codespaces from chapter 01 on.</p>`;
  const opts = `<option value="">Every lesson</option>${pathData().map((p) => `<option value="${escapeHtml(p.name)}">${escapeHtml(p.title)}</option>`).join('')}`;
  const mapIntro = `<p>Every chapter is listed. Chapters still being written say so and list their planned lessons. <span class="trk"><span aria-hidden="true">◆</span> Essentials</span> marks the lessons of the shortest path. Every time shown is a sum of the written lessons’ own estimates; no lesson’s core is planned for more than ${LESSON_CAP} minutes.</p>${stats}` +
    `<p class="map-filter" hidden><label class="mf-l" for="map-path">Show one path</label> <select id="map-path" class="btn tt-sel" data-filter="path">${opts}</select></p>`;
  const main = `<section class="hero"><div class="hero-t"><p class="kicker">A free course by ${escapeHtml(cfg.publisher)}</p><h1>Prove <em>It</em></h1><p class="subtitle">Hands-On Mastery of Theorem Proving in Lean 4</p>` +
    `<p class="tagline">${escapeHtml(cfg.tagline)}</p><p class="lede">${escapeHtml(cfg.sentence)}</p>${cta}${resume}</div>${heroExample()}</section>` +
    sec('How a lesson works', `<p>Every lesson follows the same loop, and none asks for more than ${LESSON_CAP} minutes of core work.</p>${loopHtml()}`, 'how') +
    sec('Who it is for', `<p>You need some programming in any language, or some proof-based mathematics. Not both: everything else is taught from zero, and every lesson explains its ideas for both backgrounds.</p>${personas()}`, 'who') +
    sec('Choose your way in', wayIn(), 'way-in') +
    sec('Paths', `<p>Every learner takes the spine, chapters 00 to 12. Then one branch, then Mastery if you want it. Lesson counts are generated from the course data, and no lesson’s core is planned for more than ${LESSON_CAP} minutes; times count only the lessons written so far.</p><ol class="path-grid">${pathData().map(pathCard).join('')}</ol>`, 'paths') +
    sec('Course map', mapIntro, 'map') + mapParts();
  page({ path: BASE, title: cfg.title, description: cfg.blurb, bodyClass: 'is-index', main, head: pageCss + `<link rel="stylesheet" href="${BASE}assets/figures.css">\n` });
}

/** /paths/ and /paths/<name>/: one path, its lessons in order, other branches hidden (§10.1). */
function buildPaths() {
  for (const p of pathData()) {
    const only = new Set(p.all);
    const steps = p.ex.steps.filter((s) => s.kind !== 'lesson').map((s) => `<li><span class="lbl">${s.kind === 'checkpoint' ? 'Checkpoint' : s.kind === 'capstone' ? (s.choice ? 'Capstone, one of' : 'Capstone') : 'Drills'}</span> ${escapeHtml(s.choice ? s.choice.join(' or ') : s.id)}${s.kind === 'checkpoint' && PATHS.checkpoints?.[s.id]?.after ? ` <span class="muted">after chapter ${escapeHtml(PATHS.checkpoints[s.id].after)}</span>` : ''}</li>`).join('');
    const fast = p.ex.fast ? `<aside class="callout"><p class="callout-h"><span class="g" aria-hidden="true">»</span>Math fast lane</p><p>On the Math lens, lessons ${PATHS.math_fast_lane.with.map((id) => `<span class="lid">${id}</span>`).join(' and ')} replace ${PATHS.math_fast_lane.replaces.map((id) => `<span class="lid">${id}</span>`).join(', ')}. Their predictions double as a placement check.</p></aside>` : '';
    const lensOnly = [...p.all].filter((id) => !LENSES.every((k) => p.lens[k].route.includes(id)));
    const lensNote = lensOnly.length ? `<p class="muted small">Not on every lens: ${lensOnly.map((id) => `<span class="lid">${id}</span> (${LENSES.filter((k) => p.lens[k].route.includes(id)).map((k) => LENS_NAME[k]).join(', ')})`).join('; ')}.</p>` : '';
    const head = `<p class="lede">${escapeHtml(p.info.line || '')}</p>${p.info.for ? `<p>${escapeHtml(p.info.for)}</p>` : ''}` +
      `<p class="cta"><button type="button" class="btn primary" data-use-path="${escapeHtml(p.name)}" hidden>Make this my path</button> <span class="use-state muted" aria-live="polite"></span></p>`;
    const body = sec('This path', `${head}<p class="lbl">Lessons on the path, written so far, per lens</p>${lensTimes(p)}${lensNote}${fast}` +
      (steps ? `<p class="lbl">Beyond the lessons</p><ul class="plain">${steps}</ul>` : ''), 'about') + mapParts({ only });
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
  const body = fm.body.replace(/^<!--.*-->\s*$/gm, '');
  const html = renderDoc(body, existsSync(p) ? 'START.md' : 'site/pages/start.md', fm.bodyLine);
  // The three ways in, read off START.md's own "## Option N: …" sections, so the cards never drift from the guide.
  const options = [...body.matchAll(/^##\s+(Option\s+\d+:\s*(.+?))\s*\n+([^\n#][^\n]*)/gm)].map((m) => ({ id: slugify(stripInline(m[1])), title: m[2].charAt(0).toUpperCase() + m[2].slice(1), first: m[3] }));
  const cards = options.length ? `<ol class="path-grid ways">${options.map((o, k) => `<li class="path-card"><p class="lbl">Way ${k + 1}</p><h3><a href="#${escapeHtml(o.id)}">${renderInline(o.title, {})}</a></h3><p>${renderInline(o.first.replace(/^\d+\.\s*/, ''), { link: resolveLink, file: 'START.md' })}</p></li>`).join('')}</ol>` : '';
  const start = browserStart();
  const before = `<p>${start ? `${escapeHtml(start.note)} <a href="${start.href}">Open it</a>.` : ''} Every Essentials practice item also has an ungraded browser version in the Lean playground, so you can install Lean only when a gate asks for <code>./prove</code>.</p>` +
    `<p>From chapter 01 on, pick one way in. Each ends with <code>./prove doctor</code> printing “Ready.”</p>${cards}`;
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
    const h = c ? `${c.built ? `<a href="${c.href}">` : ''}Chapter ${n} · ${glyphs(c.title)}${c.built ? '</a>' : ''}` : 'Not scheduled yet';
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

function buildReference() {
  lintRegistryProse();
  const uni = `<div class="table-wrap"><table class="ops"><caption>Glyph, what to type in the editor, and how to read it aloud</caption><thead><tr><th scope="col">Glyph</th><th scope="col">Type</th><th scope="col">Read aloud as</th></tr></thead><tbody>` +
    UNICODE.map(([g, ab, say]) => `<tr><td class="glyph" aria-hidden="true">${escapeHtml(g)}</td><td><code>${escapeHtml(ab)}</code></td><td>${escapeHtml(say)}</td></tr>`).join('') + '</tbody></table></div>';
  const tacs = [...TACTICS.entries.values()];
  const sources = (xs) => [...new Set(xs.map((e) => e.source))].map((f) => `<code class="path">${escapeHtml(f)}</code>`).join(' and ');
  const tacHtml = tacs.length ? `<p class="muted small">Generated from ${sources(tacs)} and the schedule. Each entry says what the tactic does, where it works, the lesson that introduces it on each path, and how it usually fails. A tactic may be used from its first lesson on (§3.7).</p>` +
    byChapter(tacs, (e) => `<li class="reg-e" id="${anchorOf('tactic', e.id)}"><p class="reg-h"><code>${glyphs(e.display)}</code>${e.forms.length ? ` <span class="muted small">forms: ${e.forms.map((f) => `<code>${glyphs(f)}</code>`).join(', ')}</span>` : ''} <span class="taught">${firstsHtml(e.firsts)}</span></p>` +
      `${e.meaning ? `<p class="reg-m">${glyphs(e.meaning)}</p>` : ''}${e.territory || e.fails ? `<p class="reg-x">${e.territory ? `<span class="lbl">Works on</span> ${glyphs(e.territory)}` : ''}${e.territory && e.fails ? '<br>' : ''}${e.fails ? `<span class="lbl">Fails with</span> ${glyphs(e.fails)}` : ''}</p>` : ''}</li>`)
    : '<p class="muted">The tactic registry has not been generated yet.</p>';
  const conRow = (anchor, e) => `<li class="reg-e" id="${anchor}"><p class="reg-h"><code>${glyphs(e.display)}</code>${e.reading ? ` <span class="reg-r">read “${glyphs(e.reading)}”</span>` : ''} <span class="taught">${firstsHtml(e.firsts)}</span></p>` +
    `${e.meaning ? `<p class="reg-m">${glyphs(e.meaning)}</p>` : ''}${e.type ? `<p class="reg-x"><code>${glyphs(e.type)}</code></p>` : ''}</li>`;
  const notation = CONSTRUCTS.notation;
  const consts = [...CONSTRUCTS.constants.entries()];
  const conHtml = notation.length + consts.length
    ? `<p class="muted small">Generated from ${sources([...notation, ...consts.map(([, e]) => e)])} and the schedule.</p>` +
      `<h3 id="notation">Notation, binders and commands</h3>${byChapter(notation, (e) => conRow(anchorOf('construct', e.id), e))}` +
      `<h3 id="library-names">Library names</h3><p class="muted small">Each name is checked against the pinned Lean when its registry entry is generated. The <code>#check</code> card that shows its type is in the lesson that introduces it.</p>` +
      byChapter(consts.map(([name, e]) => ({ ...e, display: name })), (e) => conRow(anchorOf('name', e.display), e))
    : '<p class="muted">The construct registry has not been generated yet.</p>';
  const lessonLinks = (ids) => ids.map((id) => lessonById.get(id) ? `<a href="${lessonById.get(id).href}">${id}</a>` : `<span class="lid">${id}</span>`).join(', ');
  const mis = `<ol class="mis">${[...MISCONCEPTIONS.values()].sort((a, b) => Number(a.id.slice(1)) - Number(b.id.slice(1))).map((m) =>
    `<li id="${m.id.toLowerCase()}"><span class="lid">${m.id}</span> ${glyphs(m.belief)} <span class="taught">${glyphs(m.truth)} · ${lessonLinks((m.placements || []).map((p) => p.lesson))}</span></li>`).join('')}</ol>`;
  // Chapter-local tags (chapter.json local_tags: { tag, lesson, belief, truth }).
  const local = chapters.flatMap((c) => (c.local_tags || []).filter((t) => t && typeof t === 'object').map((t) => ({ ...t, ch: c })));
  const localHtml = local.length ? `<h3 id="local-tags">Chapter tags</h3><p class="muted small">Narrower beliefs a single chapter tests in its predictions.</p><ul class="plain">${local.map((t) =>
    `<li id="tag-${escapeHtml(t.tag)}"><code>${escapeHtml(t.tag)}</code> ${renderInline(t.belief || '', { file: `${t.ch.folder}/chapter.json` })} <span class="taught">${renderInline(t.truth || '', { file: `${t.ch.folder}/chapter.json` })}${t.lesson ? ` · ${lessonLinks([String(t.lesson)])}` : ''}</span></li>`).join('')}</ul>` : '';
  const tax = `<ul class="tags">${cfg.ai_tags.map((t) => `<li><code>${t}</code></li>`).join('')}</ul>`;
  const toc = `<nav class="toc" aria-label="On this page"><a href="#unicode">Unicode</a><a href="#tactics">Tactics</a><a href="#constructs">Constructs</a><a href="#misconceptions">Misconceptions</a><a href="#taxonomy">AI taxonomy</a></nav>`;
  simplePage(url('reference'), 'Reference', 'Reference', sec('Contents', toc) + sec('Unicode', uni, 'unicode') + sec('Tactics', tacHtml, 'tactics') + sec('Constructs', conHtml, 'constructs') +
    sec('Misconceptions', mis + localHtml, 'misconceptions') + sec('AI taxonomy', tax, 'taxonomy'),
  { description: 'Unicode input and readings, tactics, constructs, misconceptions and the AI taxonomy.', lede: escapeHtml(cfg.sentence) });
}

function buildLabsPage() {
  const rows = cfg.labs.map((l) => {
    const used = lessons.filter((x) => x.fm.lab === l.id || (x.directives || []).some((d) => d.name === 'lab' && d.args.pos[0] === l.id));
    const parts = String(l.tier).split('+').map((t) => t.trim());
    const said = [parts.includes('A') && 'shows data Lean produced at build time', parts.includes('B') && 'computes in your browser, and every shipped example is checked by Lean in CI', parts.includes('local file') && 'reads a proof-state file you choose, in your browser'].filter(Boolean);
    return `<li id="${l.id}"><h3>${escapeHtml(l.name)}</h3>${l.line ? `<p>${glyphs(l.line)}</p>` : ''}<p class="muted small">${escapeHtml(said.join('; ').replace(/^./, (c) => c.toUpperCase()))}.${l.phase > 0 ? ' In preparation.' : ''}</p>` +
      `<p>${used.length ? used.map((x) => `<a href="${x.href}"><span class="lid">${x.id}</span> ${glyphs(x.title)}</a>`).join(' · ') : '<span class="muted">Not used by a built lesson yet.</span>'}</p></li>`;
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
  simplePage(url('progress'), 'Progress', 'Your progress', sec('Overview', html) +
    sec('Your data', `<p>Everything on this page is stored in this browser only, under one key. You can export it, import it on another machine, or erase it. Erasing removes this course’s data and nothing else.</p>` +
      `<div class="data-tools" hidden><p><button type="button" class="btn" data-action="export">Export progress</button> <button type="button" class="btn danger" data-action="erase">Erase progress</button></p>` +
      `<label class="paste-l" for="import-text">Paste a line from <code>./prove progress</code> or an exported file</label><textarea id="import-text" rows="3" spellcheck="false"></textarea>` +
      `<p><button type="button" class="btn" data-action="import">Import</button> <label class="filebtn btn">Import a file<input type="file" accept=".json,application/json" data-action="import-file"></label></p>` +
      `<p class="data-msg" role="status" aria-live="polite"></p></div>`, 'data'),
  { lede: 'Shown, never gated. Verdicts come from ./prove on your machine; this page only records them.', description: 'Lessons, predictions, calibration, gates and spaced review, stored only in your browser.', bodyClass: 'is-page is-progress' });
}

function build404() {
  simplePage(`${BASE}404.html`, '404', 'No such page', sec('Try', `<p>That page is not part of the course. The <a href="${BASE}">course map</a> lists every chapter and lesson.</p>`), { bodyClass: 'is-page is-404' });
}

/* ------------------------------------------------------------------ */
/* Write                                                               */
/* ------------------------------------------------------------------ */

lessons.forEach(buildLesson);
chapters.filter((c) => c.built).forEach(buildChapter);
buildIndex();
buildPaths();
buildStart();
buildReference();
buildLabsPage();
buildReview();
buildProgress();
build404();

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
copyFileSync(join(SITE, 'lib', 'lean-highlight.mjs'), join(DIST, 'assets', 'labs', 'lean-highlight.js'));
// Stylesheets ship minified: comments and whitespace only, nothing semantic.
const STYLESHEETS = ['course.css', 'pages.css', 'figures.css', 'labs/labs.css'];
for (const f of STYLESHEETS) {
  const src = readFileSync(join(SITE, 'assets', f), 'utf8');
  writeFileSync(join(DIST, 'assets', f), '/* SPDX-License-Identifier: MIT */\n' + minifyCss(src) + '\n');
}
for (const [target, json] of dataFiles) write(join(DIST, target), json);

const cardJson = lessons.flatMap((l) => l.cards.map((c) => ({
  id: c.id, lesson: l.id, href: l.href, title: l.title,
  q: renderInline(c.q || '', { file: l.file, link: resolveLink }), a: renderInline(c.a || '', { file: l.file, link: resolveLink }),
})));
write(join(DIST, 'assets', 'data', 'cards.json'), JSON.stringify(cardJson));
// The assembled course data (§6: site/course.json is a build output; it ships with the site).
write(join(DIST, 'assets', 'data', 'course.json'), JSON.stringify({
  title: cfg.title,
  lessons: lessons.map((l) => ({ id: l.id, title: l.title, href: l.href, chapter: l.ch.n, track: l.fm.track, essentials: ESSENTIALS.has(l.id), minutes: l.fm.minutes, lens: l.lensMinutes })),
  chapters: chapters.map((c) => ({ n: c.n, title: c.title, href: c.built ? c.href : `${BASE}#ch-${c.n}`, built: c.built, gate: !!c.gate })),
  exercises: chapters.flatMap((c) => c.exercises.map((e) => ({ id: e.id, tier: e.fm.tier, lesson: String(e.fm.lesson) }))),
  // Per path and lens: lessons on the route, how many are written, their generated minutes (§3.4).
  cap: LESSON_CAP,
  paths: pathData().map((p) => ({ name: p.name, title: p.title, href: p.href, fast: !!p.ex.fast,
    lens: Object.fromEntries(LENSES.map((k) => [k, { lessons: p.lens[k].route.length, written: p.lens[k].built.length, minutes: p.lens[k].minutes }])) })),
}));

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
const engineMap = join(ROOT, 'generated', 'short-urls.json');
if (existsSync(engineMap)) {
  for (const [id, to] of Object.entries(readJson(engineMap).urls || {})) {
    if (shortMap.has(id) && shortMap.get(id) !== to) report.error('generated/short-urls.json', 0, `short URL for ${id} is ${to}, but the site builds ${shortMap.get(id)}`);
    shortMap.set(id, to);
  }
}
const redirects = [];
const red = (from, to) => { redirects.push([from, to]); if (!from.endsWith('/') && !/\.html$/.test(from)) redirects.push([from + '/', to]); };
for (const [id, to] of [...shortMap].sort()) {
  if (/^\d\d-\d\d$/.test(id) || /^\d\d$/.test(id)) red(`${BASE}${id}`, to);
  red(`${BASE}x/${id}`, to);
}
// Old URLs (§10.1, site/redirects.old.json): to the new page once it is built, else to the course
// map's anchor for that chapter, which lists it as "in preparation".
const oldMap = existsSync(join(ROOT, 'site', 'redirects.old.json')) ? readJson(join(ROOT, 'site', 'redirects.old.json')) : {};
const built = new Set(pages.map((p) => p.path));
for (const [from, to] of Object.entries(oldMap)) {
  if (to === null || from === to || from.startsWith('_')) continue;
  const [p, frag] = to.split('#');
  let target = to;
  if (!built.has(p)) {
    const ch = chapters.find((c) => p.startsWith(url(c.slug)));
    target = ch ? `${BASE}#ch-${ch.n}` : BASE;
  } else if (frag && !pages.find((x) => x.path === p).html.includes(` id="${frag}"`)) target = p;
  redirects.push([from, target]);
}
write(join(OUT, '_redirects'), redirects.map(([a, b]) => `${a} ${b} 301`).join('\n') + '\n');
for (const [id, to] of shortMap) {
  const [p, frag] = to.split('#');
  const pg = pages.find((x) => x.path === p);
  if (!pg) { report.error('_redirects', 0, `short URL ${id} points to ${p}, which the build did not produce`); continue; }
  if (frag && !pg.html.includes(` id="${frag}"`)) report.error('_redirects', 0, `short URL ${id} points to #${frag}, which is not on ${p}`);
}
for (const [from, to] of redirects) {
  const [p, frag] = to.split('#');
  const pg = pages.find((x) => x.path === p);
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
for (const pg of pages) if (/\/home\/[a-z]|\/Users\/[A-Za-z]|\/tmp\/|[A-Z]:\\Users\\/.test(pg.html)) report.error(`dist${pg.path}`, 0, 'absolute local path in output');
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
