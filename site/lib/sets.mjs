// SPDX-License-Identifier: MIT
// Times of checkpoints, drills and their parts (AUTHORING §3.4, §4.8, §4.13): pure functions over
// the parts the site reads, shared by site/build.mjs and the tests.

/** Folder names of a set's lens variants: a learner does one of them (CP4's spec, a mastery drill). */
export const VARIANTS = ['software', 'math'];

/**
 * Generated minutes of a set's parts: the sum of the parts' front-matter minutes, where a `twin`
 * folder is an alternative to its parent (left out) and sibling `software/` and `math/` folders are
 * alternatives to each other (the longer counts, so the time holds for either lens).
 *
 * @param parts [{ dir, fm: { minutes } }]   `dir` is the part's folder, relative to the repository
 * @returns { minutes, untimed: [part] }
 */
export function partsMinutes(parts) {
  const main = parts.filter((d) => !/\/twin$/.test(d.dir));
  const mins = (d) => (Number.isInteger(d.fm.minutes) ? d.fm.minutes : 0);
  // a variant in the math package (`math/drills/mastery/D1/math`) is an alternative to its core twin
  // folder's siblings (`drills/mastery/D1/software`): the set folder is compared without `math/`
  const variant = (d) => { const m = /^(?:math\/)?(.*)\/([^/]+)$/.exec(d.dir); return m && VARIANTS.includes(m[2]) ? m[1] : null; };
  let minutes = 0;
  const groups = new Map();
  for (const d of main) {
    const v = variant(d);
    if (v === null) minutes += mins(d);
    else groups.set(v, Math.max(groups.get(v) || 0, mins(d)));
  }
  for (const m of groups.values()) minutes += m;
  return { minutes, untimed: main.filter((d) => !Number.isInteger(d.fm.minutes)) };
}

