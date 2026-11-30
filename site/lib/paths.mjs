// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Paths and lenses (AUTHORING §2.7, §3.4, §4.1, §4.2): the ordered lesson list of each path in
// site/paths.json, expanded the way the engine expands it (tools/Prove/Course.lean, Course.expand),
// plus the lens rules the published hours need.
//
//   expandPath(pathsJson, chapters, name)  -> { steps: [{ kind, id }], lessons: [id], fast: [id] | null }
//   onLens(lesson, lens, pathsJson)        -> is this lesson on the lens's route?
//   lensRoute(ids, lens, pathsJson, byId)  -> the ids a reader of that lens takes
//
// `chapters` is [{ n, lessons: [{ id, lane, experimental, for_paths, branch }] }] from chapter.json;
// checkpoints, capstones and drills come back as steps of their own kind, never as lessons.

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

export function expandPath(pathsJson, chapters, name, seen = []) {
  const p = pathsJson.paths?.[name];
  if (!p || seen.includes(name)) return { steps: [], lessons: [], fast: null };
  const steps = [];
  let fast = false;
  const lessonsOf = (n) => (chapters.find((c) => c.n === n)?.lessons || []);
  for (const st of p.steps || []) {
    if (st.alternative === 'math_fast_lane') fast = true;
    if (st.lessons) {
      const ids = st.lessons === '@essentials_lessons' ? pathsJson.essentials_lessons || [] : Array.isArray(st.lessons) ? st.lessons : [];
      addSteps(steps, ids.map((id) => ({ kind: 'lesson', id })), pathsJson);
    }
    if (st.chapters) {
      const ex = st.exclude || [];
      const lens = st.lens_lessons || [];
      const ids = st.chapters.flatMap((n) => lessonsOf(n)).filter((l) => !l.experimental &&
        ((l.lane === 'none' && !ex.includes(l.id)) || lens.includes(l.id) || (l.for_paths || []).includes(name))).map((l) => l.id);
      addSteps(steps, ids.map((id) => ({ kind: 'lesson', id, optional: (st.optional || []).includes(id) })), pathsJson);
    }
    if (st.checkpoint) addSteps(steps, [{ kind: 'checkpoint', id: st.checkpoint }], pathsJson);
    if (st.capstone) addSteps(steps, [{ kind: 'capstone', id: st.capstone }], pathsJson);
    if (st.capstone_choice) addSteps(steps, [{ kind: 'capstone', id: st.capstone_choice.join(' or '), choice: st.capstone_choice }], pathsJson);
    if (st.drills) addSteps(steps, [{ kind: 'drills', id: 'drills' }], pathsJson);
    const sub = st.path || (st.path_choice || [])[0];
    if (sub) addSteps(steps, expandPath(pathsJson, chapters, sub, [...seen, name]).steps, pathsJson);
  }
  const lessons = steps.filter((s) => s.kind === 'lesson').map((s) => s.id);
  const fl = pathsJson.math_fast_lane;
  return { steps, lessons, fast: fast && fl ? replaceLane(lessons, fl.replaces || [], fl.with || []) : null };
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

/** The lesson ids a reader of one lens takes on a path. */
export function lensRoute(expanded, lens, byId) {
  const ids = lens === 'math' && expanded.fast ? expanded.fast : expanded.lessons;
  return ids.filter((id) => { const l = byId.get(id); return !l || onLens(l, lens); });
}
