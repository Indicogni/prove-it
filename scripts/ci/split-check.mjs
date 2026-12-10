#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Cross-checks the [DATA] files of the Phase 0 split (AUTHORING §4.2, §4.3, §4.9, §4.10, §16.1):
//   chapters/*/chapter.json, math/chapters/*/chapter.json      lessons, introduces, constructs, placements
//   chapters/*/figures/figures.json, math/chapters/*/figures/figures.json   figure register rows
//   site/misconceptions/M<n>.json                                misconception rows and placements
//   site/paths.json                                              paths and the Essentials list
//   generated/schedule.tactics.json, generated/schedule.constructs.json     registry seeds
//
// Every lesson ID is unique; every misconception and figure is placed in lessons (or checkpoints,
// pages, stretches) that exist; placements agree in both directions between chapter.json and the
// misconception and figure files; every schedule row agrees with the lessons' introduces/constructs;
// every lesson, chapter, checkpoint and capstone a path names exists.
//
//   node scripts/ci/split-check.mjs [--root <dir>] [--quiet]
// Exit codes: 0 consistent, 1 inconsistencies found, 2 a file is missing or not valid JSON.
import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs';
import { join, dirname, basename } from 'node:path';
import { fileURLToPath } from 'node:url';

const argv = process.argv.slice(2);
const rootArg = argv.indexOf('--root');
const root = rootArg >= 0 ? argv[rootArg + 1] : join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const quiet = argv.includes('--quiet');

const errors = [];
const err = (msg) => errors.push(msg);
function load(rel) {
  const p = join(root, rel);
  try {
    return JSON.parse(readFileSync(p, 'utf8'));
  } catch (e) {
    console.error(`split-check: cannot read ${rel}: ${e.message}`);
    process.exit(2);
  }
}
const listDirs = (rel) => (existsSync(join(root, rel)) ? readdirSync(join(root, rel)).filter((d) => statSync(join(root, rel, d)).isDirectory()).sort() : []);

const TRACKS = ['essentials', 'core', 'mastery'];
const BRANCHES = ['spine', 'software', 'math', 'mastery'];
const LANES = ['none', 'math-fast', 'first-time', 'bridge'];
const LENSES = ['code', 'math', 'both'];
const SKILLS = ['reading-goals', 'intent', 'evidence', 'adversarial-inputs', 'abstraction', 'acceptance', 'search'];
const AI_KINDS = ['spot', 'review', 'claim', 'repair', 'contract', 'summary'];
const AI_TAGS = ['sorry-hidden', 'axiom-smuggled', 'native-decide-trust', 'hallucinated-lemma', 'hallucinated-tactic',
  'deprecated-name', 'heartbeat-masking', 'implemented-by-swap', 'partial-def', 'forbidden-lemma', 'statement-weakened',
  'vacuous-hypotheses', 'spec-tautology', 'spec-incomplete', 'spec-mismatch', 'wrong-type', 'tests-not-proof',
  'soundness-only', 'fuel-blind', 'cti-ignored', 'overclaimed-evidence', 'spec-gaming', 'correct'];
const REVEALED_BY = ['elab-error', 'sorry', 'axioms', 'statement-lock', 'mutation', 'kills', 'eval', 'witness', 'linter', 'policy', 'human'];
const SLUG_RE = /^[a-z0-9]+(-[a-z0-9]+){0,5}$/;

// ------------------------------------------------------------------ chapters
const chapterFiles = [
  ...listDirs('chapters').map((d) => `chapters/${d}`),
  ...listDirs('math/chapters').map((d) => `math/chapters/${d}`),
].filter((f) => existsSync(join(root, f, 'chapter.json')));
const chapters = new Map(); // NN -> fragment
const lessons = new Map(); // id -> {lesson, chapter}
for (const folder of chapterFiles) {
  const c = load(`${folder}/chapter.json`);
  const where = `${folder}/chapter.json`;
  if (c.folder !== folder) err(`${where}: folder field "${c.folder}" does not match its location`);
  if (c.slug !== basename(folder)) err(`${where}: slug "${c.slug}" is not the folder name`);
  if (!basename(folder).startsWith(`${c.chapter}-`)) err(`${where}: chapter "${c.chapter}" does not match the folder`);
  if ((c.package === 'math') !== folder.startsWith('math/')) err(`${where}: package "${c.package}" does not match the location`);
  if (!BRANCHES.includes(c.block)) err(`${where}: unknown block "${c.block}"`);
  if (chapters.has(c.chapter)) err(`${where}: chapter ${c.chapter} defined twice`);
  chapters.set(c.chapter, c);
  for (const s of c.skills || []) if (!SKILLS.includes(s)) err(`${where}: unknown skill "${s}"`);
  const aiIds = new Set();
  for (const a of c.ai || []) {
    if (!new RegExp(`^${c.chapter}-ai\\d$`).test(a.id)) err(`${where}: AI item id "${a.id}" is not ${c.chapter}-aiK`);
    if (aiIds.has(a.id)) err(`${where}: AI item ${a.id} listed twice`);
    aiIds.add(a.id);
    if (a.kind && !AI_KINDS.includes(a.kind)) err(`${where}: ${a.id} has unknown kind "${a.kind}"`);
    for (const t of a.tags || []) if (!AI_TAGS.includes(t)) err(`${where}: ${a.id} has unknown tag "${t}"`);
    if (a.revealed_by && !REVEALED_BY.includes(a.revealed_by)) err(`${where}: ${a.id} has unknown revealed_by "${a.revealed_by}"`);
  }
  const slugs = new Set();
  for (const l of c.lessons || []) {
    const lw = `${where} ${l.id}`;
    if (!/^\d\d-\d\d$/.test(l.id) || !l.id.startsWith(`${c.chapter}-`)) err(`${lw}: lesson id does not belong to chapter ${c.chapter}`);
    if (lessons.has(l.id)) err(`${lw}: lesson id is not unique (also in ${lessons.get(l.id).chapter.folder})`);
    lessons.set(l.id, { lesson: l, chapter: c });
    if (!SLUG_RE.test(l.slug || '')) err(`${lw}: slug "${l.slug}" is not ASCII kebab-case of at most six words`);
    if (slugs.has(l.slug)) err(`${lw}: slug "${l.slug}" repeats within the chapter`);
    slugs.add(l.slug);
    if (!TRACKS.includes(l.track)) err(`${lw}: unknown track "${l.track}"`);
    if (!BRANCHES.includes(l.branch)) err(`${lw}: unknown branch "${l.branch}"`);
    if (!LANES.includes(l.lane)) err(`${lw}: unknown lane "${l.lane}"`);
    if ((l.lane === 'none') !== !l.id.endsWith('-00')) err(`${lw}: only NN-00 lessons carry a lane, and every NN-00 lesson does (§7.1)`);
    if (l.lane === 'bridge' && !(l.for_paths || []).length) err(`${lw}: a bridge lesson needs for_paths (§4.1)`);
    for (const x of l.lenses || []) if (!LENSES.includes(x)) err(`${lw}: unknown lens "${x}"`);
    if (l.experimental && l.track !== 'mastery') err(`${lw}: experimental lessons set track: mastery (§4.2)`);
    if ((l.introduces || []).length > 4) err(`${lw}: introduces ${l.introduces.length} tactics; the cap is four (§3.7 rule 1)`);
    if (!Number.isInteger(l.milestone) || l.milestone < 0 || l.milestone > 8) err(`${lw}: milestone must be 0-8`);
  }
}

// ------------------------------------------------------------------ paths.json (loaded early: names checkpoints)
const paths = load('site/paths.json');
const checkpoints = new Set(Object.keys(paths.checkpoints || {}));
const capstones = new Set(Object.keys(paths.capstones || {}));
const pathNames = new Set(Object.keys(paths.paths || {}));
for (const [, c] of chapters) {
  for (const l of c.lessons) for (const p of l.for_paths || []) if (!pathNames.has(p)) err(`${c.folder} ${l.id}: for_paths names unknown path "${p}"`);
  if (c.checkpoint_after) {
    const cp = paths.checkpoints[c.checkpoint_after.id];
    if (!cp) err(`${c.folder}: checkpoint_after ${c.checkpoint_after.id} is not in site/paths.json`);
    else if (cp.after !== c.chapter || cp.folder !== c.checkpoint_after.folder) err(`${c.folder}: checkpoint ${c.checkpoint_after.id} disagrees with site/paths.json`);
  }
}

// ------------------------------------------------------------------ placements
function checkPlacement(p, owner) {
  if (p.lesson) {
    if (!lessons.has(p.lesson)) err(`${owner}: placed in lesson ${p.lesson}, which does not exist`);
    return;
  }
  if (p.checkpoint) { if (!checkpoints.has(p.checkpoint)) err(`${owner}: placed in unknown checkpoint ${p.checkpoint}`); return; }
  if (p.page) { if (!['home'].includes(p.page)) err(`${owner}: placed on unknown page ${p.page}`); return; }
  if (p.chapter) { if (!chapters.has(p.chapter)) err(`${owner}: placed in unknown chapter ${p.chapter}`); return; }
  err(`${owner}: placement ${JSON.stringify(p)} has no lesson, checkpoint, page or chapter`);
}
const key = (id, note) => `${id}\u0000${note || ''}`;

// misconceptions
const misDir = join(root, 'site/misconceptions');
const misFiles = existsSync(misDir) ? readdirSync(misDir).filter((f) => /^M\d+\.json$/.test(f)) : [];
if (!misFiles.length) err('site/misconceptions/: no M<n>.json files');
const misById = new Map();
const misFromRows = new Set(); // lesson|id|note
for (const f of misFiles) {
  const m = load(`site/misconceptions/${f}`);
  const owner = `site/misconceptions/${f}`;
  if (`${m.id}.json` !== f) err(`${owner}: id "${m.id}" does not match the file name`);
  if (!m.belief || !m.truth) err(`${owner}: belief and truth are required`);
  if (!(m.placements || []).length) err(`${owner}: not placed anywhere`);
  if (!(m.placements || []).some((p) => p.lesson && lessons.has(p.lesson))) err(`${owner}: no placement in an existing lesson`);
  misById.set(m.id, m);
  for (const p of m.placements || []) {
    checkPlacement(p, owner);
    if (p.lesson) misFromRows.add(`${p.lesson}|${key(m.id, p.note)}`);
  }
}
const misNums = [...misById.keys()].map((k) => Number(k.slice(1))).sort((a, b) => a - b);
misNums.forEach((n, i) => { if (n !== i + 1) err(`site/misconceptions/: IDs are not M1..M${misNums.length} without gaps (missing M${i + 1})`); });

// figures
const figById = new Map();
const figFromRows = new Set();
for (const [, c] of chapters) {
  const rel = `${c.folder}/figures/figures.json`;
  if (!existsSync(join(root, rel))) { err(`${rel}: missing`); continue; }
  const ff = load(rel);
  if (ff.chapter !== c.chapter) err(`${rel}: chapter field "${ff.chapter}" is not ${c.chapter}`);
  const ids = (ff.figures || []).map((f) => f.id);
  if (JSON.stringify(ids) !== JSON.stringify(c.figures_home || [])) err(`${c.folder}: figures_home does not list exactly the rows of figures/figures.json`);
  for (const f of ff.figures || []) {
    const owner = `${rel} ${f.id}`;
    if (!/^I\d+b?$/.test(f.id)) err(`${owner}: bad figure id`);
    if (figById.has(f.id)) err(`${owner}: figure defined twice (also in ${figById.get(f.id).rel})`);
    figById.set(f.id, { ...f, rel });
    if (!(f.placements || []).length) err(`${owner}: not placed anywhere`);
    for (const form of f.form || []) if (!['S', 'F', 'G', 'L'].includes(form)) err(`${owner}: unknown form "${form}"`);
    if (!f.misread) err(`${owner}: the misread counter-line is required (§4.10)`);
    const first = (f.placements || []).find((p) => p.lesson || p.chapter);
    const home = first ? (first.lesson ? first.lesson.slice(0, 2) : first.chapter) : '00';
    if (home !== c.chapter) err(`${owner}: lives in chapter ${c.chapter} but its first placement is in chapter ${home}`);
    for (const p of f.placements || []) {
      checkPlacement(p, owner);
      if (p.lesson) figFromRows.add(`${p.lesson}|${key(f.id, p.note)}`);
    }
  }
}

// both directions: chapter.json lessons <-> misconception and figure rows
const misFromLessons = new Set();
const figFromLessons = new Set();
for (const [id, { lesson: l, chapter: c }] of lessons) {
  for (const m of l.misconceptions || []) {
    if (!misById.has(m.id)) err(`${c.folder} ${id}: misconception ${m.id} has no site/misconceptions/${m.id}.json`);
    misFromLessons.add(`${id}|${key(m.id, m.note)}`);
  }
  for (const f of l.figures || []) {
    if (!figById.has(f.id)) err(`${c.folder} ${id}: figure ${f.id} is in no figures.json`);
    figFromLessons.add(`${id}|${key(f.id, f.note)}`);
  }
}
const show = (k) => k.replace('\u0000', ' note=').replace(/ note=$/, '');
for (const k of misFromRows) if (!misFromLessons.has(k)) err(`misconception placement ${show(k)} is in site/misconceptions but missing from the lesson's chapter.json`);
for (const k of misFromLessons) if (!misFromRows.has(k)) err(`misconception placement ${show(k)} is in chapter.json but missing from site/misconceptions`);
for (const k of figFromRows) if (!figFromLessons.has(k)) err(`figure placement ${show(k)} is in figures.json but missing from the lesson's chapter.json`);
for (const k of figFromLessons) if (!figFromRows.has(k)) err(`figure placement ${show(k)} is in chapter.json but missing from figures.json`);

// ------------------------------------------------------------------ schedules
const tactics = load('generated/schedule.tactics.json');
const tacFromSchedule = new Set();
const seenKeys = new Set();
for (const e of tactics.entries || []) {
  const k = `${e.package}|${e.key}`;
  if (seenKeys.has(k)) err(`generated/schedule.tactics.json: key "${e.key}" appears twice for package ${e.package}`);
  seenKeys.add(k);
  if (e.key !== (e.form ? `${e.name} (${e.form})` : e.name)) err(`generated/schedule.tactics.json: key "${e.key}" does not match name and form`);
  for (const i of e.introduced_in || []) {
    const hit = lessons.get(i.lesson);
    if (!hit) { err(`generated/schedule.tactics.json: "${e.key}" introduced in missing lesson ${i.lesson}`); continue; }
    if (hit.chapter.package !== e.package) err(`generated/schedule.tactics.json: "${e.key}" is a ${e.package} entry but ${i.lesson} is in the ${hit.chapter.package} package`);
    for (const p of i.paths || []) if (!pathNames.has(p) && p !== 'math-fast') err(`generated/schedule.tactics.json: "${e.key}" names unknown path "${p}"`);
    tacFromSchedule.add(`${i.lesson}|${e.key}`);
  }
}
const tacFromLessons = new Set();
for (const [id, { lesson: l }] of lessons) for (const t of l.introduces || []) tacFromLessons.add(`${id}|${t}`);
for (const k of tacFromSchedule) if (!tacFromLessons.has(k)) err(`tactic ${k.replace('|', ': ')} is scheduled but not in the lesson's introduces`);
for (const k of tacFromLessons) if (!tacFromSchedule.has(k)) err(`tactic ${k.replace('|', ': ')} is in introduces but not in generated/schedule.tactics.json`);

const constructs = load('generated/schedule.constructs.json');
const conBySchedule = new Map();
const addCon = (lesson, items) => conBySchedule.set(lesson, [...(conBySchedule.get(lesson) || []), ...items]);
for (const r of constructs.rows || []) {
  const hit = lessons.get(r.lesson);
  // a capstone step (`capstone-audit-tool`) may introduce what only its brief teaches, as check 12
  // reads the step's place on the paths (open-capstone-audit-tool-requests §1 (a): `initialize`)
  const cap = /^capstone-(.+)$/.exec(r.lesson);
  if (!hit && cap && (paths.capstones || {})[cap[1]]) { if (!r.text) err(`generated/schedule.constructs.json: ${r.lesson} row has no text`); continue; }
  if (!hit) { err(`generated/schedule.constructs.json: row for missing lesson ${r.lesson}`); continue; }
  if (hit.chapter.package !== r.package) err(`generated/schedule.constructs.json: ${r.lesson} row says package ${r.package}, chapter is ${hit.chapter.package}`);
  if (!r.text) err(`generated/schedule.constructs.json: ${r.lesson} row has no text`);
  addCon(r.lesson, r.items || []);
  for (const a of r.also_introduced_in || []) {
    if (!lessons.has(a.lesson)) err(`generated/schedule.constructs.json: ${r.lesson} also_introduced_in missing lesson ${a.lesson}`);
    addCon(a.lesson, a.items || []);
  }
}
// compared as sets: an `also_introduced_in` entry may repeat an item the lesson's own row has
// (41-00's quotient names at 32-05 on mastery-math), and the order of a list carries no meaning
const asSet = (xs) => JSON.stringify([...new Set(xs)].sort());
for (const [id, { lesson: l, chapter: c }] of lessons) {
  const want = asSet(conBySchedule.get(id) || []);
  if (asSet(l.constructs || []) !== want) err(`${c.folder} ${id}: constructs disagree with generated/schedule.constructs.json`);
}

// A path that runs through another (`path` or `path_choice` steps: mastery-math through math or
// math-express) keeps its own name in every variant, so an introduction scoped to the inner path
// does not apply to it. Every `paths` list that names an inner path must name the outer one too
// (DECISIONS/open-33-01-split-mastery.md §1: `split` and `termination_by` at 33-01/33-02 were
// refused on mastery-math).
const outerOf = new Map();
for (const [name, p] of Object.entries(paths.paths || {})) {
  for (const s of p.steps || []) for (const inner of [s.path, ...(s.path_choice || [])].filter(Boolean)) outerOf.set(inner, [...(outerOf.get(inner) || []), name]);
}
const scoped = (where, ps) => {
  for (const p of ps || []) for (const o of outerOf.get(p) || []) if (!ps.includes(o)) err(`${where}: paths [${ps.join(', ')}] name ${p} but not ${o}, which runs through it`);
};
for (const e of tactics.entries || []) for (const i of e.introduced_in || []) scoped(`generated/schedule.tactics.json "${e.key}" at ${i.lesson}`, i.paths);
for (const r of constructs.rows || []) {
  scoped(`generated/schedule.constructs.json ${r.lesson} row`, r.paths);
  for (const a of r.also_introduced_in || []) scoped(`generated/schedule.constructs.json ${r.lesson} also_introduced_in ${a.lesson}`, a.paths);
}

// ------------------------------------------------------------------ paths
const ess = paths.essentials_lessons || [];
if (new Set(ess).size !== ess.length) err('site/paths.json: essentials_lessons has duplicates');
for (const id of ess) if (!lessons.has(id)) err(`site/paths.json: Essentials lesson ${id} does not exist`);
for (const [id, { lesson: l }] of lessons) {
  if ((l.track === 'essentials') !== ess.includes(id)) err(`${id}: track "${l.track}" disagrees with the Essentials list in site/paths.json`);
}
const fast = paths.math_fast_lane || { replaces: [], with: [] };
for (const id of [...fast.replaces, ...fast.with]) if (!lessons.has(id)) err(`site/paths.json: math_fast_lane names missing lesson ${id}`);
for (const id of fast.with) if (lessons.get(id)?.lesson.lane !== 'math-fast') err(`site/paths.json: ${id} replaces lessons but is not lane math-fast`);
for (const [cp, v] of Object.entries(paths.checkpoints || {})) if (!chapters.has(v.after)) err(`site/paths.json: ${cp} follows missing chapter ${v.after}`);

function expand(name, seen = []) {
  if (seen.includes(name)) { err(`site/paths.json: path ${name} extends itself`); return []; }
  const p = paths.paths[name];
  if (!p) { err(`site/paths.json: unknown path ${name}`); return []; }
  const out = [];
  for (const s of p.steps || []) {
    const lessonList = s.lessons === '@essentials_lessons' ? ess : Array.isArray(s.lessons) ? s.lessons : [];
    for (const id of lessonList) { if (!lessons.has(id)) err(`site/paths.json ${name}: lesson ${id} does not exist`); else out.push(id); }
    for (const n of s.chapters || []) {
      const c = chapters.get(n);
      if (!c) { err(`site/paths.json ${name}: chapter ${n} does not exist`); continue; }
      for (const l of c.lessons) {
        // a bridge lesson is on the paths its `for_paths` names, in its chapter's place (as `Course.expand`)
        const bridgeHere = (l.for_paths || []).includes(name);
        if ((s.exclude || []).includes(l.id) || ((s.exclude_lanes || []).includes(l.lane) && !bridgeHere) || l.experimental) continue;
        if (l.lane === 'first-time' && !(s.lens_lessons || []).includes(l.id)) err(`site/paths.json ${name}: first-time lesson ${l.id} is not listed in lens_lessons`);
        out.push(l.id);
      }
    }
    for (const id of [...(s.exclude || []), ...(s.optional || []), ...(s.lens_lessons || [])]) if (!lessons.has(id)) err(`site/paths.json ${name}: lesson ${id} does not exist`);
    for (const id of s.lens_lessons || []) if (lessons.get(id)?.lesson.lane !== 'first-time') err(`site/paths.json ${name}: lens lesson ${id} is not lane first-time`);
    if (s.alternative && !paths[s.alternative]) err(`site/paths.json ${name}: unknown alternative ${s.alternative}`);
    if (s.checkpoint && !checkpoints.has(s.checkpoint)) err(`site/paths.json ${name}: unknown checkpoint ${s.checkpoint}`);
    for (const cap of [s.capstone, ...(s.capstone_choice || [])].filter(Boolean)) if (!capstones.has(cap)) err(`site/paths.json ${name}: unknown capstone ${cap}`);
    if (s.path) out.push(...expand(s.path, [...seen, name]));
    if (s.path_choice) { for (const q of s.path_choice) expand(q, [...seen, name]); out.push(...expand(s.path_choice[0], [...seen, name])); }
  }
  return out;
}
const pathCounts = {};
for (const name of pathNames) {
  const list = expand(name);
  if (new Set(list).size !== list.length) err(`site/paths.json ${name}: a lesson appears twice`);
  pathCounts[name] = list.length;
  for (const id of list) {
    const l = lessons.get(id).lesson;
    if (l.for_paths.length && !l.for_paths.includes(name) && !(paths.paths[name].steps || []).some((s) => s.path)) err(`site/paths.json ${name}: includes ${id}, whose for_paths is [${l.for_paths}]`);
  }
}
for (const [id, { lesson: l }] of lessons) for (const p of l.for_paths || []) if (!expand(p).includes(id)) err(`${id}: for_paths names ${p}, but that path does not include it`);

// ------------------------------------------------------------------ report
const byBlock = {};
for (const [, { chapter: c }] of lessons) byBlock[c.block] = (byBlock[c.block] || 0) + 1;
if (!quiet) {
  console.log(`split-check: ${chapters.size} chapters, ${lessons.size} lessons (${Object.entries(byBlock).map(([k, v]) => `${k} ${v}`).join(', ')})`);
  console.log(`split-check: ${misById.size} misconceptions, ${figById.size} figures, ${seenKeys.size} tactic keys, ${(constructs.rows || []).length} construct rows`);
  console.log(`split-check: path lesson counts before lens and closure rules: ${Object.entries(pathCounts).map(([k, v]) => `${k} ${v}`).join(', ')}`);
}
if (errors.length) {
  for (const e of errors) console.error(`split-check: ${e}`);
  console.error(`split-check: ${errors.length} inconsistencies`);
  process.exit(1);
}
console.log('split-check: all data files agree');
