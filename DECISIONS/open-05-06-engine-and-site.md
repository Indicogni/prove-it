<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05-06 Engine and site findings from lesson 05-06

Status: open question (site generator owner; engine owner: CLI and GRADE builders). Recorded 2026-11-29 by the lesson builder for 05-06. Each item gives the evidence, what 05-06 does now, and the request. Nothing here blocks the lesson's Lean files.

## 1. `{{name …}}` and `{{tactic …}}` never resolve (site build)

The same generator bug as `DECISIONS/open-05-04-site-registry-keys.md` (also `open-05-01-registry-links.md` and `open-05-02-registry-name-lookup.md`): `site/build.mjs` keys the registries by a `name` field they do not have. In 05-06 it fails `{{name Classical.em}}`, `{{name Classical.byContradiction}}`, `{{name mt}}` and `{{tactic by_cases}}`. The lesson keeps them, as §3.2 and §3.7 rule 6 require. On a scratch copy of `site/` keyed by `e.name ?? e.id` and `r.name ?? r.constant ?? r.id`, all four resolve and the lesson builds with no error.

**Update (integrator, 2026-11-29):** 05-06 now writes these four names as code spans; restore table in `open-05-integration.md` §1.

## 2. A correct AI item cannot ship its proof with a `-- GAP` marker

**Evidence.** The chapter brief asked for `ai/1-needless-classical/NotEditorProof.lean` to hold the assistant's proof inside a GAP region with `-- GAP` on its last line, `expect = "pass"`, as `DECISIONS/open-05-engine-requests.md` §4 spiked for the review. For a proof that passes, the engine's starter logic (`tools/Prove/Refine.lean`, the `clean` branch) adds a markers failure: `./prove check 05-ai1` printed "goal not met: your answers are in, but GAP markers are left". So the starter does not meet its `expect`, and `check --all` would count it as not met. The review is not affected because its shipped proof has an error.

**What 05-06 does.** The shipped proof sits inside the GAP region with no `-- GAP` marker. `./prove check 05-ai1` then grades it against `goal` and prints "goal met: pass" with the full evidence line (statement matches, axioms `propext, Classical.choice, Quot.sound`, witness proved), which is what the learner needs to judge the item. The protected solution replaces the proof with the constructive one; `--reference` passes with no axioms. The overlay rule holds (the region is the only difference). `./prove dev gen --check` will still report that the starter differs from the challenge rebuilt from the solution, the same known problem as engine-requests §4.

**Request.** For `ai` items with `verdict: correct`, either accept a shipped region without a marker in the authoring lint, or let the starter logic print the neutral AI line ("the AI item as shipped; judge it before you change anything") when the marker is left and the file meets `expect`.

## 3. The constructive-axioms message blames `by_cases` in general

**Evidence.** With `axioms = "constructive"` (05-06-ex2m), a learner proof that splits with `Classical.em (a ∣ c)` fails with: "the proof uses classical reasoning (axiom `Classical.choice`), which this exercise does not allow (allowed: propext, Quot.sound): `by_cases`, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in." (`tools/Grade/Axioms.lean`). Lesson 05-06 teaches that `by_cases` on a decidable proposition such as `a ∣ b` does not bring it in (`demos/AxiomFootprint.lean`), and the same item's supplied `by_cases h : a ∣ b` passes the check.

**What 05-06 does.** Nothing; the exercise README explains which split costs the axiom and which does not.

**Request.** Reword to "`by_cases` on a proposition with no decision procedure, `Classical.em`, …", so the message agrees with the lesson.

## 4. Round-2 additions (2026-11-30)

### 4.1 A figure lint for text lines that overprint

**Evidence.** In `figures/I165-and-two-slots-or-one-slot.svg` two `<text>` lines sat at `y="284"` and `y="288"` with the same `x`, so they overprinted; no lint caught it. Fixed by merging them into one line. **Request (site owner).** A figure lint that warns when two `<text>` elements with overlapping horizontal extent have baselines closer than the font size (11 px by default, 14 px for enlarged glyphs).

### 4.2 Goal trees at phone width

The round-2 review found `:::tree` for `AndSwap` and `OrSwap` clipped at 360 px, with no visible delta for `obtain` and `rcases`. The request (scale-to-fit or a scroll affordance under 760 px, and hypothesis deltas on nodes) is recorded in `open-05-tree-hypotheses.md` §Request 1-2 and still stands. In the chapter, the `:::state` for the step that changes the hypotheses (`AndSwap@s2`, `OrSwap@s2`) now sits directly above each tree.

### 4.3 Variant figure IDs are accepted by `split-check` but not by the site

**Evidence.** `scripts/ci/split-check.mjs` accepts register IDs `I\d+b?` (chapter 12 has `I19b`), but `site/lib/lint.mjs` and `site/lib/md.mjs` accept only `I\d+` in front matter and `:::figure`. Round 2 asked for a 05-01 variant of I10 with only the first two blocks filled. **What chapter 05 did.** Registered it as a new row, I168 ("State / prove / use grid, first two blocks"), placed in 05-01; I10 is now placed in 05-06 only. **Request.** Accept `I\d+b?` in the site as well, or say in AUTHORING §4.10 that variants take new numbers.

### 4.4 The length lint counts fold bodies

**Evidence.** AUTHORING §3.2 says core prose "excludes code, data blocks and folds", but `site/lib/lint.mjs` (`extractProse`) counts the body of `:::fold`, `:::deeper`, `:::from-code`, `:::from-math` and `:::preview` toward REASON and core prose (only the directive's title line is excluded). **What chapter 05 did.** To clear the REASON and core-prose warnings, round 2 moved material to `CONCEPTS.md` (as §3.4 allows) and tightened prose, rather than into folds. **Request.** Make the lint follow §3.2, or change §3.2.
