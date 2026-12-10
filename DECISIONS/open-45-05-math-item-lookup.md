<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-05 `./prove check <ID>` cannot find a math-lens item of a core Mastery chapter (engine owner)

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: **Blocking** for one item, `45-05-ex2m`: the learner's command in its README ("Done when: `./prove check 45-05-ex2m` …") does not run, and neither does `./prove check 45-05-ex2m --reference`, so CI cannot grade it. Every other item of 45-05 is unaffected. Recorded 2026-12-08 by the 45-05 lesson builder.

## Evidence

The item lives where CURRICULUM §4.7 and `DECISIONS/open-45-integrator-requests.md` §4 put math-lens items that need Mathlib: `math/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/` (starter, `check.toml`, README), with its solution in `math/solutions/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/`.

```text
$ ./prove check 45-05-ex2m
usage: no item, file or folder `45-05-ex2m`; did you mean 45-05-ex2? (`./prove next` names the next item on your path)
$ ./prove check math/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/FermatFourInt.lean
usage: no item, file or folder `45-05-ex2m`; did you mean 45-05-ex2? …
```

Cause: `Common.resolveItem` (`tools/Common/Paths.lean`) asks `findChapterDir l id.chapter`, which returns the chapter's default package folder first (`chapters/45-proofs-in-an-ai-world/` for chapter 45, core) and stops there; it never looks under `math/chapters/45-proofs-in-an-ai-world/exercises/`. No Mastery chapter had a math-lens exercise before, so nothing hit it (41 and 42 have math demos only, which `./prove check <folder>` grades as plain files). The same cause is recorded by the 45-04 builder (`DECISIONS/open-45-04-math-lens-items.md`, which moved its item to the core folder) and in `open-45-01-math-lens-and-lab.md` and `open-45-03-engine-requests.md`; one fix serves all four. 45-05's item cannot move to the core folder, because it imports Mathlib.

## What the chapter does now

The item ships complete: starter, protected solution, `check.toml` (`search = true` per open-45-integrator-requests §5, the search tactics in `tactics_deny`), README, `EXPLAIN.md` and four hints. It was verified with a one-function patch applied **only in a scratch copy of the engine** (`.prove-out/scratch/…`, deleted afterwards; `tools/` untouched):

- `./prove check 45-05-ex2m`: "starter state: as shipped, as expected (sorry fermat_four_int fermat_twelve_int fermat_four_int_witness fermat_twelve_int_witness)";
- `./prove check 45-05-ex2m --reference`: "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Classical.choice, Quot.sound; statement matches; definitions unchanged; witnesses proved; tactics within the 45-05 policy)";
- learner walk: solution passes, a left `-- GAP` marker is reported, `exact fermatLastTheoremFour` fails with "Type mismatch", the case 4 used for 12 fails with "Application type mismatch".

The patch, for reference (after the `let some (pkg0, chDir0) ← findChapterDir l id.chapter` binding, renamed from `pkg, chDir`):

```text
  let (sub, name, exact) := id.location
  let other := if pkg0 == .core then Package.math else .core
  let inFirst ← do
    let par := if sub.isEmpty then chDir0 else chDir0 / sub
    if !(← par.isDir) then pure false else
    pure ((← listDir par).any (·.startsWith name))
  let (pkg, chDir) ← if inFirst then pure (pkg0, chDir0) else
    match ← findChapterDirIn l other id.chapter with
    | some d => pure (other, d)
    | none => pure (pkg0, chDir0)
  let parent := if sub.isEmpty then chDir else chDir / sub
```

## Request

Make `resolveItem` (and whatever lists a lesson's items for `./prove check 45-05`, `dev facts` and the site's exercise cards) look in the other package's folder of the same chapter when the item is not under the first, so that math-lens items of chapters 40 to 45 resolve by ID. Then `./prove check 45-05-ex2m --reference` should print the "goal met" line above, `dev facts --only 45` should write its starter output, and the site should render its exercise card and require its hints (it does not list the item today, so the lint does not ask for `### 45-05-ex2m hint …`; the hints are written anyway).

## Fixer round 1 (2026-12-08, chapter 45 fixer)

**Re-verified:** `./prove check 45-05-ex2m` still prints "usage: no item, file or folder `45-05-ex2m`; did you mean …". 

**What the chapter does now.** Lesson 45-05's PRACTICE and its two-handed math block, the chapter README and the item's README mark `45-05-ex2m` as ungraded pending this fix, and name `45-05-ex2` as the Core for every lens. The folder is kept. The item README now says how to find the lemma (Mathlib's documentation, Loogle with `FermatLastTheoremFor`, or editor completion after `FermatLastTheoremFor.`).

**Request to the integrator (not done by the chapter; the file is not ours).** Add a dated exception for this item to `scripts/ci/referenced-items.exceptions.json`, so that `node scripts/ci/referenced-items.mjs` does not fail on a lesson that names it while this request is open:

```json
{ "id": "45-05-ex2m", "check": "resolve", "until": "2027-01-31", "request": "DECISIONS/open-45-05-math-item-lookup.md", "reviewed": "<integrator>, <date>" }
```

(The file's schema lists `check: policy | axioms`; an item that does not resolve is a third case, so the script or the schema may need the `resolve` value.)

**To check once lookup works.** The route `not_fermat_42 (c := c ^ 2)`, which some learners will find for `fermat_four_int`, does not use the hypothesis `c ≠ 0` of the locked statement. Under `hypotheses = "all-used"` it would be refused although it is a correct proof. Either relax the rule for this item (`hypotheses = { off = ["fermat_four_int"], reason = "…" }`) or name the route in the README as one the check refuses and why. Decide after running it on the fixed engine.

## Fixer round 2 (2026-12-08, chapter 45 fixer)

Re-verified: `./prove check 45-05-ex2m` still prints "usage: no item, file or folder `45-05-ex2m`; did you mean 44-05-ex2m?". **Escalated: blocking for chapter 45's definition of done (AUTHORING §16.2)**, because an item that a lesson names cannot be graded by ID or by `--reference`, so CI cannot run it. The chapter keeps the "ungraded for now" label in lesson 45-05, the chapter README and the item README, and names `45-05-ex2` as the Core for every lens. Nothing else in the chapter depends on this fix.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Resolved. `Common.resolveItem` looks for an item in both packages' folders of its chapter and takes the one with a solution mirror; `./prove check 45-05` and `./prove check 45` read both folders (`Common.chapterDirs`). Selftest rows 302 (a math-package item of a core Mastery chapter passes on its reference by ID) and 303 (a lesson target lists it).

- `./prove check 45-05-ex2m`: "starter state: as shipped, as expected (sorry fermat_four_int fermat_twelve_int fermat_four_int_witness fermat_twelve_int_witness)"; `--reference`: "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Classical.choice, Quot.sound; statement matches; definitions unchanged; witnesses proved; tactics within the 45-05 policy)". The other four: `40-05-ex4m` and `42-04-ex4m` pass on their references; `43-03-ex3m` passes once judged on `mastery-math` (below); `41-03-ex4m` passes after the fixes recorded in `open-41-03-ex4m-reference.md`.
- Policy: a math-package item of a Mastery lesson (40 to 45) is judged on `mastery-math` only, as a drill's math variant is (open-43-engine-requests §4).
- `dev facts --only 45` writes the item's starter output; `check --all` reaches it (a folder `jobsUnder` found but `resolveItem` refused was dropped silently before).
- Chapter text applied: the "ungraded for now" lines of 45-05's PRACTICE, the chapter README and the item README are gone; the README's "Done when" line is restored. No CI exception is needed.
- Still the chapter's to decide (the round-1 note): whether `hypotheses = "all-used"` should exempt `fermat_four_int` for the `not_fermat_42` route.
