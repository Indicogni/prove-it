<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-drills Integrator and chapter-owner requests for the drills

Status: open, not blocking a learner's verdict. Recorded 2026-12-09 by the drills master fixer, from the drills review round (`AUDIT-LOG/drills.md`). Companions: `open-drills-engine-requests.md` (§1 to §4 and §7 applied), `open-drills-site-requests.md`.

## §1 Nothing on a learner's path leads to a rep (integrator, chapter owners, site owner)

**Evidence.** `grep -rn "rep-\|drills/reps" chapters/*/lessons math/chapters/*/lessons` finds nothing. Owner ruling 0006 #13 relies on the minimal-working-example rep (`rep-12`) to reach Essentials learners, and CURRICULUM §2 (11-06) says the recipe is "linked from 11-03's PRACTICE, and a drill rep, §4.13"; 11-03's PRACTICE points to `CONCEPTS.md` only. The drills page lists every rep with its lesson, but a learner who never opens that page never meets them.

**Request.** Either the chapter owners add one line to the PRACTICE beat of each rep's lesson (at least `rep-12` from 11-03: "Drill it: `./prove check rep-12`, ten minutes"), or the site generates a "Drill this: rep-NN" link on each lesson page from the rep READMEs' `lesson:` front matter (the drills page already reads it). The second keeps the link in one place. The lessons are: 04-03, 06-03, 06-04, 07-05, 07-03, 08-04, 10-01, 10-02, 09-03, 08-06, 11-03 (twice), 34-02, 31-02, 35-01, 23-02, 40-02, 43-03.

## §2 The binding layout and tier list do not describe the drills as built (integrator)

**Evidence.** AUTHORING §6 places `drills/mastery/{D1,D2}/{software,math}/` at the root, but a math variant imports Mathlib and cannot live in the core package (§12 rule 5); the math variants and reps 13 to 15 sit at the same path under `math/` (`math/drills/mastery/D<n>/math/`, `math/drills/reps/`), as math-lens items of core chapters do, and the engine now resolves them there (`open-drills-engine-requests.md` §1, §2). AUTHORING §7.3's tier enum has no `rep` or `drill`, which every rep and drill README uses. The drill variants' front matter carries `lesson:` (42-02, 32-02, 35-02, …), which no tool reads for a part (a part's policy is its set's step, `drills`); the CP4 variants carry the same key.

**Request.** Amend AUTHORING §6 (the math side of `drills/` under `math/`) and §7.3 (tiers `rep` and `drill`; for a part of a set, `lesson:` is informational, the lesson the part leans on most), or record the same in a ruling.

## §3 Rep 18 waits for chapter 43's construct rows (integrator)

**Evidence.** `./prove check rep-18 --reference` prints "policy: `macro \"in_range\" : tactic => …` is not part of the course yet, so it cannot be used here (construct `macro`)", as every graded item of chapter 43 does until `open-43-construct-rows.md` lands. Until then `drills/README.md` leaves rep 18 out of its table and says why, and the rep's README opens with "Not open yet".

**Request.** When the 43-03 row lands, run `./prove check rep-18 --reference`, put the row `| \`rep-18\` | write a macro | 43-03 |` back in `drills/README.md`'s table, remove the paragraph under it and the "Not open yet" paragraph of `drills/reps/18-write-a-macro/README.md`.

## §4 Index

`DECISIONS.md` is not regenerated for the three `open-drills-*` files (`node scripts/ci/decisions-index.mjs` is the integrator's run).

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1 applied (site):** each lesson page's PRACTICE ends with "Drill this later" and the reps whose README names that lesson (`./prove check rep-NN`, linked to the drills page), and each path page lists the reps for the lessons it takes.
- **§2 applied:** AUTHORING §6 places the math side of `drills/` under `math/drills/`, and §7.3 adds the tiers `rep` and `drill` and says that a part's `lesson:` is informational.
- **§3 applied:** rep 18 passes (`./prove check rep-18 --reference`: goal met); its table row and README are restored.
