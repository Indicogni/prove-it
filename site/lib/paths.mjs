// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Paths and lenses (AUTHORING §2.7, §3.4, §4.1, §4.2): the ordered lesson list of each path in
// site/paths.json, expanded the way the engine expands it (tools/Prove/Course.lean, Course.expand),
// plus the lens rules the published hours need.
//
//   expandPath(pathsJson, chapters, name)  -> { steps: [{ kind, id }], lessons: [id], fast: [id] | null,
//                                               variants: [{ via, steps, lessons, fast }] | null }
//   onLens(lesson, lens, pathsJson)        -> is this lesson on the lens's route?
//   lensRoute(ids, lens, pathsJson, byId)  -> the ids a reader of that lens takes
//
// `chapters` is [{ n, lessons: [{ id, lane, experimental, for_paths, branch, requires }] }] from
// chapter.json; checkpoints, capstones and drills come back as steps of their own kind, never as
// lessons. A `path_choice` step makes one variant per choice (the engine's variants; its fast-lane
// variant is the Math lens's route here), each with the Mastery `closure` applied; `steps`,
// `lessons` and `fast` are the first variant's, and `variants` lists them all (null without a choice).

/** Insert without repeating; a checkpoint goes after the last lesson of its chapter (engine addSteps). */
function addSteps(out, xs, pathsJson) {
  for (const x of xs) {
    if (out.some((s) => s.id === x.id)) continue;
    const after = x.kind === 'checkpoint' ? pathsJson.checkpoints?.[x.id]?.after : null;
    const at = after ? out.map((s, i) => (s.kind === 'lesson' && s.id.startsWith(`${after}-`) ? i : -1)).filter((i) => i >= 0).pop() : undefined;
    if (at !== undefined) out.splice(at + 1, 0, x); else out.push(x);
  }
}

/** The math fast lane: drop `replaces`; each `with` lesson takes the place of its chapter's first replaced lesson. */
export function replaceLane(ids, replaces, withs) {
  const out = [];
  for (const x of ids) {
    if (!replaces.includes(x)) { out.push(x); continue; }
    if (ids.find((y) => replaces.includes(y) && y.slice(0, 3) === x.slice(0, 3)) === x) out.push(...withs.filter((w) => w.slice(0, 3) === x.slice(0, 3)));
  }
  return out;
}

/**
 * The Mastery `closure` (engine Course.closeRequires): every lesson a lesson of the variant
 * `requires` and the variant lacks, followed transitively, inserted in course order before the
 * variant's first lesson of chapter 40 or later. Each inserted step is marked `closure: true`.
 */
export function closeRequires(steps, chapters) {
  const byId = new Map(chapters.flatMap((c) => c.lessons.map((l) => [l.id, l])));
  const have = new Set(steps.filter((s) => s.kind === 'lesson').map((s) => s.id));
  const need = [];
  const todo = [...have].flatMap((id) => byId.get(id)?.requires || []);
  while (todo.length) {
    const r = todo.pop();
    if (have.has(r) || need.includes(r) || !byId.has(r)) continue;
    need.push(r);
    todo.push(...(byId.get(r).requires || []));
  }
  if (!need.length) return steps;
  const mastery = (s) => s.kind === 'lesson' && /^\d\d-\d\d$/.test(s.id) && Number(s.id.slice(0, 2)) >= 40;
  const at = steps.findIndex(mastery);
  const ins = need.sort().map((id) => ({ kind: 'lesson', id, closure: true }));
  return at < 0 ? [...steps, ...ins] : [...steps.slice(0, at), ...ins, ...steps.slice(at)];
}

/** One variant as the site uses it: its steps, its lesson ids and, with the fast lane, the Math lens's ids. */
function finish(v, pathsJson) {
  const lessons = v.steps.filter((s) => s.kind === 'lesson').map((s) => s.id);
  const fl = pathsJson.math_fast_lane;
  return { via: v.via, steps: v.steps, lessons, fast: v.fast && fl ? replaceLane(lessons, fl.replaces || [], fl.with || []) : null };
}

export function expandPath(pathsJson, chapters, name, seen = []) {
  const p = pathsJson.paths?.[name];
  if (!p || seen.includes(name)) return { steps: [], lessons: [], fast: null, variants: null };
  let vs = [{ via: null, steps: [], fast: false }];
  let closure = false;
  let choice = false;
  const lessonsOf = (n) => (chapters.find((c) => c.n === n)?.lessons || []);
  for (const st of p.steps || []) {
    const add = (xs) => { for (const v of vs) addSteps(v.steps, xs.map((x) => ({ ...x })), pathsJson); };
    if (st.closure === true) closure = true;
    if (st.alternative === 'math_fast_lane') for (const v of vs) v.fast = true;
    if (st.lessons) {
      const ids = st.lessons === '@essentials_lessons' ? pathsJson.essentials_lessons || [] : Array.isArray(st.lessons) ? st.lessons : [];
      add(ids.map((id) => ({ kind: 'lesson', id })));
    }
    if (st.chapters) {
      const ex = st.exclude || [];
      const lens = st.lens_lessons || [];
      const ids = st.chapters.flatMap((n) => lessonsOf(n)).filter((l) => !l.experimental &&
        ((l.lane === 'none' && !ex.includes(l.id)) || lens.includes(l.id) || (l.for_paths || []).includes(name))).map((l) => l.id);
      add(ids.map((id) => ({ kind: 'lesson', id, optional: (st.optional || []).includes(id) })));
    }
    if (st.checkpoint) add([{ kind: 'checkpoint', id: st.checkpoint }]);
    if (st.capstone) add([{ kind: 'capstone', id: st.capstone }]);
    if (st.capstone_choice) add([{ kind: 'capstone', id: st.capstone_choice.join(' or '), choice: st.capstone_choice }]);
    if (st.drills) add([{ kind: 'drills', id: 'drills' }]);
    // `path` continues one path; `path_choice` makes a variant per choice (and per variant of each)
    const subs = st.path ? [st.path] : st.path_choice || [];
    if (subs.length) {
      if (st.path_choice) choice = true;
      const nv = [];
      for (const s of subs) {
        const sub = expandPath(pathsJson, chapters, s, [...seen, name]);
        const svs = sub.variants || [{ via: null, steps: sub.steps, fast: sub.fast }];
        for (const sv of svs) for (const v of vs) {
          const steps = v.steps.map((x) => ({ ...x }));
          addSteps(steps, sv.steps.map((x) => ({ ...x })), pathsJson);
          nv.push({ via: st.path_choice ? (sv.via ? `${s} ${sv.via}` : s) : v.via || sv.via, steps, fast: v.fast || !!sv.fast });
        }
      }
      vs = nv;
    }
  }
  if (closure) for (const v of vs) v.steps = closeRequires(v.steps, chapters);
  const variants = vs.map((v) => finish(v, pathsJson));
  return { ...variants[0], variants: choice ? variants : null };
}

/**
 * Lens rules for hours (§4.1, §4.2): first-time lessons count for the lens that lacks the
 * background (software ones on Math, math ones on Code, all of them on Both). The math fast lane
 * is the Math lens's route where a path offers it as an alternative (lensRoute); a path that lists
 * the fast-lane lessons itself (math-express) takes them on every lens.
 */
export function onLens(lesson, lens) {
  if (lesson.lane === 'first-time') return lens === 'both' || (lesson.branch === 'software' ? lens === 'math' : lesson.branch === 'math' ? lens === 'code' : true);
  return true;
}

/** The lesson ids a reader of one lens takes on a path (or on one of its variants). */
export function lensRoute(expanded, lens, byId) {
  const ids = lens === 'math' && expanded.fast ? expanded.fast : expanded.lessons;
  return ids.filter((id) => { const l = byId.get(id); return !l || onLens(l, lens); });
}
