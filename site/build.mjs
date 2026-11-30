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
import { parseFrontMatter, render, splitBeats, escapeHtml, slugify, renderInline, BEATS } from './lib/md.mjs';
import { highlightLean, UNICODE, glyphs } from './lib/lean-highlight.mjs';
import { parseStates, stepAt } from './lib/state-parse.mjs';
import { goalsHtml, goalHtml, stateHtml, stepsHtml, inlineGoalsHtml, sourceHtml, messagesHtml } from './lib/goal.mjs';
import { validateFigure, inlineFigure, goalTreeSvg } from './lib/figgen.mjs';
import { liveLink, liveSource, MAX_CODE, CAVEAT } from './lib/livelink.mjs';
import { toLean, show as showProp } from './lib/prop.mjs';
import * as lint from './lib/lint.mjs';
import { checkPredictor, checkTruthModel } from './lib/labdata.mjs';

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

const FACT_FIELDS = ['verdict', 'first_error_kind', 'first_error_line', 'errors', 'warnings', 'sorries', 'axioms', 'goals_after', 'cases', 'eval', 'version_scoped'];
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

function loadRegistry(kind) {
  for (const f of [`${kind}.core.json`, `schedule.${kind}.json`]) {
    const p = join(ROOT, 'generated', f);
    if (existsSync(p)) return { file: `generated/${f}`, data: readJson(p) };
  }
  return null;
}
const TACTIC_REG = loadRegistry('tactics');
const CONSTRUCT_REG = loadRegistry('constructs');
const TACTIC_NAMES = new Set((TACTIC_REG?.data.entries || []).map((e) => e.name));
const CONSTRUCT_NAMES = new Set((CONSTRUCT_REG?.data.rows || CONSTRUCT_REG?.data.entries || []).flatMap((r) => r.items || [r.name]).filter(Boolean));
const anchorOf = (prefix, s) => `${prefix}-${String(s).replace(/[^\p{L}\p{N}_.-]+/gu, '-').replace(/^-|-$/g, '')}`;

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
  return { st, d, srcPath, source };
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
    const data = { v: 1, key: model, file: t.st.raw.file || model, decl: t.d.decl, toolchain: t.st.raw.toolchain || null, source: t.source, steps: t.st.raw.steps };
    const lines = t.st.decls[0].steps.map((s) => (s.range ? s.range[2] - s.range[0] + 1 : 1));
    for (const s of t.d.steps) for (const g of [...s.before, ...s.after]) if (g.text.split('\n').length > 12) report.warn(L.file, line, `step ${s.n} of ${model} shows a goal longer than 12 lines; choose a more readable anchor (§10.4)`);
    void lines;
    const target = `assets/data/proof-theater/${model}.json`;
    dataFiles.set(target, JSON.stringify(data));
    const stat = `<div class="pt-static"><div class="pt-srcwrap"><p class="lbl">Source <code class="path">${escapeHtml(t.srcPath || model)}</code></p>${sourceHtml(t.source)}</div>${stepsHtml(t.d)}</div>`;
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
  report.error(L.file, line, `lab "${id}" has no renderer yet`);
  return '';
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
      `<p class="ex-run"><code>./prove check ${e.id}</code><button type="button" class="copy" data-copy="./prove check ${e.id}" hidden>Copy</button></p>` +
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
      const st = loadStates(key, where(o));
      if (!st) return '';
      const r = goalTreeSvg(decl0(st), { id: `tree-${++treeN}` });
      r.problems.forEach((x) => report.error(L.file, o.line, `:::tree ${key}: ${x}`));
      return `<figure class="figure tree"><div class="fig-art tree-art" tabindex="0">${r.svg}</div><figcaption><span class="lbl">Goal tree</span> <code class="path">${escapeHtml(key)}</code>, generated from Lean’s proof states.</figcaption>` +
        `<details class="lab-text"><summary>Text view of the tree</summary>${r.text}</details></figure>`;
    },
    goals: (key, anchor, o) => { const s = findStep(key, anchor, where(o)); return s ? inlineGoalsHtml(s) : ''; },
    figure: (fid, kv, o) => renderFigure(L, fid, kv, where(o), figUses),
    misconception: (id) => MISCONCEPTIONS.get(id) || null,
    tactic: (name) => (TACTIC_NAMES.has(name) ? { href: `${url('reference')}#${anchorOf('tactic', name)}` } : null),
    name: (c) => (CONSTRUCT_NAMES.has(c) ? { href: `${url('reference')}#${anchorOf('name', c)}` } : null),
    live: (key, decl, o) => {
      const p = leanSourcePath(key);
      if (!p) { report.error(L.file, o.line, `{{live ${key}}}: no file chapters/${key}.lean`); return ''; }
      const src = liveSource(readRepo(p), decl);
      if (src === null) { report.error(L.file, o.line, `{{live ${key}#${decl}}}: no declaration ${decl} in ${p}`); return ''; }
      if (src.length > MAX_CODE) { report.error(L.file, o.line, `{{live ${key}}}: the source is over ${MAX_CODE} characters; link the raw file with #url= instead (§10.6)`); return ''; }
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
    `${sofar.length ? `<details class="sofar"><summary>Tactics so far</summary><p>${sofar.map((t) => `<code>${glyphs(t)}</code>`).join(' ')}</p><p class="muted small">On the course order; your path may differ.</p></details>` : ''}` +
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
const sec = (label, html, id) => `<section class="sec"${id ? ` id="${id}"` : ''}><h2 class="label">${escapeHtml(label)}</h2><div class="body">${html}</div></section>`;

function lessonRow(l) {
  const ess = ESSENTIALS.has(l.id);
  return `<li data-lesson="${l.id}"${ess ? ' data-essentials=""' : ''}><a href="${l.href}"><span class="lid">${l.id}</span><span class="lt">${glyphs(l.title)}</span>` +
    `<span class="lm">${ess ? '<span class="trk" title="Essentials"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span> ' : ''}${l.fm.minutes} min</span>` +
    `<span class="ld" data-done-for="${l.id}"></span></a></li>`;
}

function buildIndex() {
  const ess = lessons.filter((l) => ESSENTIALS.has(l.id));
  const core = minutesOf(lessons);
  const stats = `<dl class="stats"><div><dt>Chapters</dt><dd>${chapters.length}</dd></div><div><dt>Lessons built</dt><dd>${lessons.length}</dd></div>` +
    `<div><dt>Essentials built</dt><dd>${ess.length ? about(minutesOf(ess)) : '—'}</dd></div><div><dt>All built lessons</dt><dd>${lessons.length ? about(core) : '—'}</dd></div></dl>`;
  const first = lessons[0];
  const resume = `<div class="resume" data-resume><p class="lbl">Where you are</p><p class="resume-line">${first ? `Start with <a href="${first.href}"><span class="lid">${first.id}</span> ${glyphs(first.title)}</a>.` : 'The first lessons are being written.'}</p>` +
    `<p class="muted small">Progress stays in this browser. Nothing is sent anywhere. <a href="${url('start')}">Set up Lean</a> before chapter 01 asks you to run it.</p></div>`;
  let parts = '';
  for (const p of PARTS) {
    const chs = chapters.filter((c) => c.part === p.id);
    const rows = chs.map((c) => {
      const title = c.built ? `<a href="${c.href}">${glyphs(c.title)}</a>` : `${glyphs(c.title)} <span class="prep">in preparation</span>`;
      const planned = c.entries.size;
      const ls2 = c.built ? c.lessons : [];
      return `<li class="ch${c.built ? '' : ' unbuilt'}" id="ch-${c.n}" data-lessons="${ls2.map((l) => l.id).join(' ')}"><div class="ch-row"><span class="num">${c.n}</span><div class="main">` +
        `<h3>${title}</h3>${ls2.length ? `<ol class="lessons">${ls2.map(lessonRow).join('')}</ol>` : ''}</div>` +
        `<ul class="facts"><li>${c.built ? `${ls2.length} lesson${ls2.length === 1 ? '' : 's'}` : `${planned} lesson${planned === 1 ? '' : 's'} planned`}</li>${c.built ? `<li>${fmtMinutes(minutesOf(ls2))} core</li>` : ''}<li>${escapeHtml(c.block || c.branch || '')}</li><li class="prog" data-prog></li></ul></div></li>`;
    }).join('');
    parts += `<section class="sec part"><h2 class="label">Part ${escapeHtml(p.id)}<span class="sub">${escapeHtml(p.title)}</span></h2><div class="body"><ol class="chapters">${rows}</ol></div></section>`;
  }
  const filter = `<section class="sec"><h2 class="label">Map</h2><div class="body"><p>Every chapter is listed; chapters still being written say so. <span class="trk"><span aria-hidden="true">◆</span> Essentials</span> marks the lessons of the shortest path. Every time shown here is a sum of the lessons’ own estimates.</p>` +
    `<p class="map-filter" hidden><label class="tt-check"><input type="checkbox" data-filter="essentials"> Show only Essentials lessons</label></p></div></section>`;
  const main = `<section class="hero"><p class="kicker">A course by ${escapeHtml(cfg.publisher)}</p><h1>Prove <em>It</em></h1><p class="subtitle">Hands-On Mastery of Theorem Proving in Lean 4</p>` +
    `<p class="tagline">${escapeHtml(cfg.tagline)}</p><p class="lede">${escapeHtml(cfg.sentence)}</p>${stats}${resume}</section>${filter}${parts}`;
  page({ path: BASE, title: cfg.title, description: cfg.blurb, bodyClass: 'is-index', main });
}

function buildChapter(c) {
  const core = minutesOf(c.lessons);
  const lessonsHtml = `<ol class="lessons big">${c.lessons.map(lessonRow).join('')}</ol>`;
  const body = c.body.replace(/^##\s+Lessons?\b[\s\S]*?(?=^##\s|(?![\s\S]))/im, '');
  const readme = renderDoc(body, c.file, c.bodyLine);
  lint.lintProse(c.file, c.body, c.bodyLine, report);
  const extra = [];
  if (isDir(join(ROOT, c.folder, 'review'))) extra.push(`<li id="${c.n}-review"><span class="lid">${c.n}-review</span> Review a teammate’s proof · <code class="path">${c.folder}/review/</code> · <code>./prove check ${c.n}-review</code></li>`);
  for (const d of ls(join(ROOT, c.folder, 'ai')).filter((x) => isDir(join(ROOT, c.folder, 'ai', x)))) {
    const k = d.split('-')[0];
    extra.push(`<li id="${c.n}-ai${k}"><span class="lid">${c.n}-ai${k}</span> AI item · <code class="path">${c.folder}/ai/${d}/</code> · <code>./prove check ${c.n}-ai${k}</code></li>`);
  }
  if (isDir(join(ROOT, c.folder, 'gate'))) extra.push(`<li id="${c.n}-gate"><span class="lid">${c.n}-gate</span> Gate · <code>./prove check ${c.n}-gate</code><div class="hints"><p class="lbl">Hints</p>${hintLadder(c, `${c.n}-gate`)}</div></li>`);
  if (isDir(join(ROOT, c.folder, 'gate', 'twin'))) extra.push(`<li id="${c.n}-gate-twin"><span class="lid">${c.n}-gate-twin</span> Gate twin, another domain · <code>./prove check ${c.n}-gate-twin</code><div class="hints"><p class="lbl">Hints</p>${hintLadder(c, `${c.n}-gate-twin`)}</div></li>`);
  lint.lintChapterLessons(c, c.lessons.map((l) => l.directives || []), report);
  const main = `<header class="sec hero-c"><p class="label">Chapter</p><div><p class="bignum">${c.n}</p><h1>${glyphs(c.title)}</h1>` +
    `<p class="kicker">Part ${escapeHtml(c.part)} · ${escapeHtml(c.part_title || '')}</p><ul class="meta"><li>${c.lessons.length} lesson${c.lessons.length === 1 ? '' : 's'}</li><li>${fmtMinutes(core)} of core lessons</li>` +
    `<li>Skills: ${(c.fm.skills || []).map(escapeHtml).join(', ')}</li></ul></div></header>` +
    sec('Lessons', lessonsHtml) + sec('About', readme) + (extra.length ? sec('Beyond the lessons', `<ul class="plain">${extra.join('')}</ul>`) : '');
  page({ path: c.href, title: `${c.n} · ${c.title} · ${cfg.short}`, description: `Chapter ${c.n} of ${cfg.title}: ${c.title}.`, bodyClass: 'is-chapter', main });
}

function simplePage(path, label, title, bodyHtml, opts = {}) {
  const main = `<header class="sec hero-c"><p class="label">${escapeHtml(label)}</p><div><h1>${escapeHtml(title)}</h1>${opts.lede ? `<p class="lede">${opts.lede}</p>` : ''}</div></header>${bodyHtml}`;
  page({ path, title: `${title} · ${cfg.short}`, description: opts.description, bodyClass: opts.bodyClass || 'is-page', main, head: opts.head || '' });
}

function buildStart() {
  const p = join(ROOT, 'START.md');
  const src = existsSync(p) ? readFileSync(p, 'utf8') : readFileSync(join(SITE, 'pages', 'start.md'), 'utf8');
  const fm = parseFrontMatter(src);
  const html = renderDoc(fm.body.replace(/^<!--.*-->\s*$/gm, ''), existsSync(p) ? 'START.md' : 'site/pages/start.md', fm.bodyLine);
  simplePage(url('start'), 'Start', 'Set up Lean', sec('Setup', html), { description: 'Codespaces, the dev container, or a local install, then ./prove doctor.' });
}

function buildReference() {
  const uni = `<div class="table-wrap"><table class="ops"><caption>Glyph, what to type in the editor, and how to read it aloud</caption><thead><tr><th scope="col">Glyph</th><th scope="col">Type</th><th scope="col">Read aloud as</th></tr></thead><tbody>` +
    UNICODE.map(([g, ab, say]) => `<tr><td class="glyph" aria-hidden="true">${escapeHtml(g)}</td><td><code>${escapeHtml(ab)}</code></td><td>${escapeHtml(say)}</td></tr>`).join('') + '</tbody></table></div>';
  const tacs = (TACTIC_REG?.data.entries || []);
  const tacHtml = tacs.length ? `<p class="muted small">From <code class="path">${escapeHtml(TACTIC_REG.file)}</code>. The full registry entry (plain meaning, territory, how it fails) arrives with <code>./prove dev tactics</code>.</p><ul class="plain reg">` +
    [...new Map(tacs.map((e) => [e.name, e])).values()].map((e) => {
      const firsts = tacs.filter((x) => x.name === e.name).flatMap((x) => (x.introduced_in || []).map((i) => i.lesson));
      return `<li id="${anchorOf('tactic', e.name)}"><code>${escapeHtml(e.name)}</code> <span class="taught">first in ${[...new Set(firsts)].map((id) => lessonById.get(id) ? `<a href="${lessonById.get(id).href}">${id}</a>` : `<span class="lid">${id}</span>`).join(', ')}</span></li>`;
    }).join('') + '</ul>' : '<p class="muted">The tactic registry has not been generated yet.</p>';
  const rows = CONSTRUCT_REG?.data.rows || [];
  const seen = new Set();
  const conHtml = rows.length ? `<ul class="plain reg">${rows.flatMap((r) => (r.items || []).filter((it) => !seen.has(it) && seen.add(it)).map((it) =>
    `<li id="${anchorOf('name', it)}"><code>${glyphs(it)}</code> <span class="taught">first in ${lessonById.get(r.lesson) ? `<a href="${lessonById.get(r.lesson).href}">${r.lesson}</a>` : `<span class="lid">${r.lesson}</span>`}</span></li>`)).join('')}</ul>` : '<p class="muted">The construct registry has not been generated yet.</p>';
  const mis = `<ol class="mis">${[...MISCONCEPTIONS.values()].sort((a, b) => Number(a.id.slice(1)) - Number(b.id.slice(1))).map((m) => {
    const links = (m.placements || []).map((p) => lessonById.get(p.lesson) ? `<a href="${lessonById.get(p.lesson).href}">${p.lesson}</a>` : `<span class="lid">${p.lesson}</span>`).join(', ');
    return `<li id="${m.id.toLowerCase()}"><span class="lid">${m.id}</span> ${glyphs(m.belief)} <span class="taught">${glyphs(m.truth)} · ${links}</span></li>`;
  }).join('')}</ol>`;
  const tax = `<ul class="tags">${cfg.ai_tags.map((t) => `<li><code>${t}</code></li>`).join('')}</ul>`;
  const toc = `<nav class="toc" aria-label="On this page"><a href="#unicode">Unicode</a><a href="#tactics">Tactics</a><a href="#constructs">Constructs</a><a href="#misconceptions">Misconceptions</a><a href="#taxonomy">AI taxonomy</a></nav>`;
  simplePage(url('reference'), 'Reference', 'Reference', sec('Contents', toc) + sec('Unicode', uni, 'unicode') + sec('Tactics', tacHtml, 'tactics') + sec('Constructs', conHtml, 'constructs') +
    sec('Misconceptions', mis, 'misconceptions') + sec('AI taxonomy', tax, 'taxonomy'),
  { description: 'Unicode input and readings, tactics, constructs, misconceptions and the AI taxonomy.', lede: escapeHtml(cfg.sentence) });
}

function buildLabsPage() {
  const rows = cfg.labs.map((l) => {
    const used = lessons.filter((x) => x.fm.lab === l.id);
    const parts = String(l.tier).split('+').map((t) => t.trim());
    const said = [parts.includes('A') && 'shows data Lean produced at build time', parts.includes('B') && 'computes in your browser, and every shipped example is checked by Lean in CI', parts.includes('local file') && 'reads a proof-state file you choose, in your browser'].filter(Boolean);
    return `<li id="${l.id}"><h3>${escapeHtml(l.name)}</h3><p class="muted small">${escapeHtml(said.join('; ').replace(/^./, (c) => c.toUpperCase()))}.${l.phase > 0 ? ' In preparation.' : ''}</p>` +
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
copyFileSync(join(SITE, 'lib', 'lean-highlight.mjs'), join(DIST, 'assets', 'labs', 'lean-highlight.js'));
// Stylesheets ship minified: comments and whitespace only, nothing semantic.
for (const f of ['course.css', 'figures.css', 'labs/labs.css']) {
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
}));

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
for (const f of ['course.css', 'figures.css', 'labs/labs.css']) {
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
