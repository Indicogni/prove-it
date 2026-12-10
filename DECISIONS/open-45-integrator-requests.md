<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45 Requests from the chapter 45 lead to the integrator

Status: open question (integrator). None is blocking: each section names what the chapter ships with now. Recorded 2026-12-08 by the chapter 45 lead.

## 1. Two `requires` entries that change the `mastery-math` path through math-express

**Evidence.** CURRICULUM §4.7 makes core `grind`, `try?` and `exact?` the baseline of 45-01 ("Lean-native, local, deterministic tools … as the baseline any assistant must beat"), and 45-02, 45-03 and Gate 45 grade evidence by mutants and kills (`./prove mutate`, a surviving mutant, a failed kill). `./prove path mastery-math --list` shows that the math-express variant skips 10-03 (`grind`), 10-04 (`try?`) and 12-04 (mutants and kills); `generated/schedule.tactics.json` introduces `grind` and `try?` only there. `chapters/45-proofs-in-an-ai-world/demos/LocalBaseline.lean` and `demos/GrindAlone.lean` pin what the lesson quotes.

**What the chapter does now.** `chapter.json` sets `requires: ["10-03", "10-04"]` on 45-01 and `requires: ["12-04"]` on 45-02 (BUILDER-NOTES, "Mastery pre-flight": list any other lesson a Mastery lesson builds on in its `requires`). `./prove path mastery-math --list` now inserts 10-03, 10-04 and 12-04 before 40-00 on the math-express variant only; `node scripts/ci/split-check.mjs` reports that all data files agree.

**Request.** Confirm the closure, and that the generated hours of `mastery-math` (Math lens) may grow by those three lessons. If another Mastery chapter already requires them, nothing changes.

## 2. Local misconception tags and chapter-local figure IDs

**What the chapter does now.** `chapter.json` lists twelve `local_tags` (`model-checks-itself`, `pass-at-k-is-accuracy`, `search-needs-cloud`, `contract-gap-is-agents-fault`, `ai-proof-untrustworthy`, `sounds-like-spec`, `theorem-line-is-the-meaning`, `clean-check-means-right`, `outside-edits-harmless`, `container-is-sandbox`, `formalized-means-ai-discovered`, `checked-means-statement-right`), and `figures/figures.json` registers I4501 to I4504 (chapter-local numbers, as chapter 26 did with I2601 to I2606), placed in `chapter.json`.

**Request.** Promote the tags wherever local tags are collected for the site, and confirm the I45xx numbering.

## 3. The bring-your-own-assistant exercise of 45-04 in the shared `ai/` folder

**Evidence.** AUTHORING §4.11 puts the contract at `ai/byo/<lesson>/CONTRACT.lean` and the prompt at `ai/prompts/<lesson>.txt`; `ai/README.md` says "(and 45-04 when it is built)".

**What the chapter does now.** The 45-04 builder adds `ai/byo/45-04/CONTRACT.lean` (with `CONTRACT.check.toml`) and `ai/prompts/45-04.txt`, new files only. `ai/README.md` is left as it is.

**Request.** Update the sentence in `ai/README.md` when 45-04 lands.

## 4. Math-lens items of a core Mastery chapter

**Evidence.** CURRICULUM §4.7: math-lens items that need Mathlib live in `math/chapters/4x-…/`. No such folder existed before this chapter. `./prove dev facts --only 45` already writes one shard from `chapters/45-proofs-in-an-ai-world/` and `math/chapters/45-proofs-in-an-ai-world/` (17 facts, including `math/chapters/45-proofs-in-an-ai-world/demos/FermatStatement.lean`).

**What the chapter does now.** `math/chapters/45-proofs-in-an-ai-world/` has no `chapter.json` (the lessons are listed once, in the core `chapter.json`); its demos and exercises use file stems that no core file of chapter 45 uses, so fact keys stay unique; solutions go to `math/solutions/chapters/45-proofs-in-an-ai-world/`.

**Request.** Confirm the layout for every Mastery chapter with math-lens extras (40 to 45).

## 5. Library names a math-lens item applies

**Evidence.** 45-05's math-lens Core applies Mathlib's `fermatLastTheoremFour` and the bridge `fermatLastTheoremFor_iff_int` (both on the pin: `demos/FermatStatement.lean` prints the first). No schedule row introduces them.

**What the chapter does now.** The item sets `search = true` (finding and reading the statement is its task, §3.7 rule 6) unless rows exist when it is built.

**Request.** Add rows for these names at 45-05 (math package) if the integrator prefers rows to `search = true`.

## 6. Chapter integrator pass (2026-12-08)

- §2: `contract-gap-is-agents-fault` was referenced by no lesson, commit or callout, so `chapter.json` no longer lists it; the chapter now has thirteen `local_tags`, each used by a `misc=` or covered in its lesson's prose (`search-needs-cloud`, 45-01 "The same loop on your machine").
- `chapter.json` `ai` was empty; it now lists 45-ai1, 45-ai2 and 45-ai3 with the kind, verdict, tags and `revealed_by` of each README (`node scripts/ci/split-check.mjs` reports nothing for chapter 45).
- **Request (integrator, global data).** 45-05 has a `:::misconception M13` callout (`demos/StaleName.lean`, the toolchain-version point) but `site/misconceptions/M13.json` places M13 at 00-05, 30-01, 42-04 and 45-01 only. Either add a `45-05` placement to M13.json together with `{"id": "M13"}` in 45-05's `misconceptions` in `chapter.json` (split-check requires both), or leave it as a repeat callout. The chapter leaves `chapter.json` unchanged so the two files keep agreeing.

## 7. Fixer round 1 (2026-12-08, chapter 45 fixer)

- **M13 at 45-05.** Lesson 45-05 places the `:::misconception M13` callout as a revisit after its commit a; `chapter.json` now lists `{ "id": "M13" }` for 45-05. Please add `{ "lesson": "45-05", "note": "revisit" }` to `site/misconceptions/M13.json` (global data, not the chapter's).
- **New figure I4505** (every magma or one table, 45-05) and local tags `automation-sees-structure`, `library-has-it` (45-01), `look-in-the-proofs` (45-03), `sorry-only-where-written` (45-04), `one-example-settles-nothing` (45-05) were added to `chapter.json` and `figures/figures.json`. The tags `pass-at-k-is-accuracy`, `container-is-sandbox` and `fermat-fails-at-two` lost their commits (the commits were re-aimed at the labs) and are kept for CONCEPTS and cards; remove them if the integrator's lint wants every local tag tested.
- **A lint for `\"` in a figure's `misread=`.** I131's `misread="\"0 sorries\" means correct"` rendered with backslashes (fixed with single-quote delimiters). Request to the site owner: a lint that refuses `\"` inside a double-quoted directive attribute.
- **45-05-ex2m in CI.** See `open-45-05-math-item-lookup.md`, fixer section: a dated exception for `scripts/ci/referenced-items.exceptions.json`.

## 8. Fixer round 2 (2026-12-08, chapter 45 fixer)

- **M13 at 45-05, still open.** `node scripts/ci/split-check.mjs` reports "misconception placement 45-05|M13 is in chapter.json but missing from site/misconceptions". The request of §7 stands: add `{ "lesson": "45-05", "note": "revisit" }` to `site/misconceptions/M13.json`. The chapter does not edit `site/`.
- **New local tags** in `chapter.json`: `unused-means-incomplete` and `decide-is-not-proof` (45-03 commits a and b), `implication-vs-refutation-swapped` (45-05 commit b, which used to share `one-example-settles-nothing`).
- **`^` at 45-04.** Declaring `"^"` in 45-04's `constructs` (front matter and `chapter.json`) was tried on a scratch copy: `./prove dev constructs` writes no 45-04 row and `./prove check 45-04-ex2m` still refuses `b ^ 2` in a proof ("introduced in 23-00, 23-01, a lesson that not every path through lesson 45-04 takes"). The chapter therefore does not declare it; `45-04-ex2m`'s README asks for `a * a` in proofs. `open-45-engine-requests.md` §9 (a row for `^` and `subst` on every Mastery path) stays open.
- **Blocking: `45-05-ex2m`.** See `open-45-05-math-item-lookup.md`, fixer round 2: escalated as blocking for §16.2.

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1:** confirmed; the closure adds 10-03, 10-04, 12-04 on the math-express variant only.
- **§2:** the local tags are read by the site as they are; the I45xx numbering is confirmed (AUTHORING §4.10 now states the per-chapter block rule).
- **§3:** `ai/README.md` now names 45-04 with 26-05 and 36-05.
- **§5:** no rows; the item keeps `search = true` (finding the statement is its task).
- M13 at 45-05 placed (`revisit`, in `M13.json` and `chapter.json`).
