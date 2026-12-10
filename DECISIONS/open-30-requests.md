<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-30 What chapter 30 needs from the integrator, the engine owner and the site owner

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1's `^` row is **blocking** for chapter 30 since fixer round 2 (§16.1): the workaround passes `./prove check`, but it tells learners not to write the natural answer. Every other item has a workaround that passes `./prove check`. §1 becomes the restore table once the rows land. Recorded 2026-12-01 by the chapter 30 lead.

## 1. Mathlib constants and the `Not` of `push Not` (integrator: rows; engine owner: registry demos)

**Evidence.** Policy spike on a scratch copy (`.prove-out/scratch/ch30/course`, rsync of the repository; one mock item per lesson, `exercises/LL-ex9-spike`, holding the planned reference proofs; deleted after the run). `./prove --root <copy> check 30-LL-ex9 --reference`, without `search = true`, refused only library constants:

| Lesson | Refused in the spike |
|---|---|
| 30-01 | `Not` (the argument of `push Not`, on both lines that use it), `lt_add_one` |
| 30-02 | `add_le_add_right`, `sub_nonneg`, `max_le`, `lt_of_le_of_lt` |
| 30-03 | `mul_assoc`, `mul_comm`, `two_mul_le_add_sq`, `abs_sub_comm` |
| 30-04 | `two_mul_le_add_sq`, `sub_nonneg` |
| 30-05 | `two_mul_le_add_sq`, `ge_iff_le`, `sub_nonneg`, `Finset.mem_range`, `Nat.prime_def`, `le_refl`, `le_trans` |

No tactic was refused (`use`, `by_contra`, `push Not`, `decide`, `rw`, `simp`, `induction`, `exact`), nor `(m : ℝ)`, `@two_mul_le_add_sq ℝ _ _ _ _ _ _ a b`, or `^`, `|…|`, `Finset.range` in supplied statement headers. With `search = true` every spike item reports "goal met: pass".

`Not` is the same refusal chapter 32 recorded (`DECISIONS/open-32-integrator-requests.md` §3): `push Not` is registered at 30-01, its argument resolves to the constant `Not`, and no row introduces it.

**What the chapter does now.** Every chapter 30 item sets `search = true` (§3.7 rule 6; 11-03 is on every math path). Finding the lemma is the exercise in most of them; where it is not, `tactics_deny` and `names_used` keep the skill honest. Lessons show a `#check` card for every Mathlib name they use (`demos/NameCards.lean` and the card sections of the other demos) and write those names in code spans, never `{{name …}}`.

**Request.**

- Register `Not` with the `push Not` row of 30-01, or exempt the argument of `push` from the constant walk (same request as open-32 §3).
- Optional, for the warm-ups only: rows at 30-02 for `mul_comm`, `mul_pos`, `sq_nonneg`, `lt_of_le_of_lt`, `le_of_lt`, `sub_nonneg`, `max_le`, `max_le_iff`, `add_le_add_left`, `add_le_add_right`, `le_refl`, `le_trans`, each with its card in `demos/NameCards.lean`.
- `^` at 30-01 on the math paths (open-engine-branches §2). **BLOCKING for chapter 30** (fixer round 2, 2026-12-02): the earlier note here, that chapter 30's learner regions do not write `^`, was wrong for natural answers. A rewrite argument that names a term (`rw [add_comm (b ^ 2) (a ^ 2)]`) and a `have` that restates a goal both write `^`, and check 12 refuses them; the walk is in §16.1. Every goal of the chapter is written with `^`. Until the row lands, the 03-ex2, 03-st, gate, twin and review READMEs and hints tell the learner to write `_` or the unnamed form.

**Restore step, once rows land.** Remove `search = true` from the warm-ups whose constants got rows; write `{{name …}}` for registered names in prose; rerun `./prove check math/chapters/30-meeting-mathlib --reference`; append "Chapter applied" here.

## 2. "unknown tactic" is not a parse error to the verdict (engine owner)

**Evidence.** `math/chapters/30-meeting-mathlib/demos/NoMathlibNoUse.lean` (no imports) writes `use 4` and `by_contra h`. The worker reports `{"text": "unknown tactic", "tag": "", "range": [12, 3, 12, 3]}`. `Prove.primaryError` counts an untagged single-position message as a parse error (its comment names "unknown tactic"), so the "elaborated:" line shows it; `Prove.Verdict.observe` counts only the `parse-error` kind (text prefix "unexpected"), so `expect = "parse-error"` gave "goal not met: expected parse-error, got an error in your file".

**What the chapter does now.** The sidecar says `expect = "error unclassified unknown tactic"`, which is met.

**Request.** Make `observe` use the same test as `primaryError`, or add a kind `unknown-tactic` (text prefix "unknown tactic") to `tools/registry/core/Kinds.lean`. Then the demo's sidecar becomes `expect = "parse-error"` or `expect = "error unknown-tactic"`.

## 3. Name Forge in 30-03 (site owner)

CURRICULUM puts Name Forge in 30-03. The engine writes its data (`./prove dev names`); the site lab is phase 3 (`site/site.json`), and `:::lab name-forge` fails the build ("not built yet"). The request is already open as `DECISIONS/open-engine-branches.md` §4.

**What the chapter does now.** 30-03's front matter names `lab: tactic-predictor`. The lesson builder still writes `labs/models/name-forge/30-03.json` and runs `./prove dev names 30-03`, so the data exists when the lab lands. **Restore step:** switch 30-03 to `lab: name-forge` with that model.

## 4. `{{name …}}` for Mathlib-branch constants (site owner)

AUTHORING §3.7 rule 6 lets a Mathlib-branch lesson cite a constant through `{{name …}}` "with its `#check` card in the same lesson without a separate registry slot". The site resolves `{{name …}}` only for registered constants ("unknown constant in {{name …}}"). **What the chapter does now:** code spans plus a pinned `#check` card; the dotted-identifier prose warning is accepted for names such as `Nat.prime_def`. **Request:** resolve `{{name X}}` in a math-branch lesson when a demo of that chapter pins `#check X` under `#guard_msgs`, linking to the card.

## 5. Wording in global files (integrator)

- `site/misconceptions/M82.json` `truth`: "They come from Mathlib". On this pin `by_contra` is the syntax kind `Batteries.Tactic.byContra` (`generated/tactics.math.json`): it comes from Batteries, a library Mathlib builds on. Suggested: "They come with Mathlib (`by_contra` from Batteries, a library Mathlib builds on); core Lean says \"unknown tactic\" (`math/chapters/30-meeting-mathlib/demos/NoMathlibNoUse.lean`)."
- AUTHORING §12.12's "`use 4` on `∃ n : ℕ, 3 < n` leaves `⊢ 3 < 4`" is now a generated fact: `30-meeting-mathlib/demos/UseLeavesAGoal#u1` (`goals_after` 1; the goal shows the case tag `h`).

## 6. I95, the hierarchy slice, has no generator (site owner; not blocking)

§3.6 rule 5 lists hierarchy slices among pictures that must be generated. No generator exists. **What the chapter does now:** I95 is drawn as a concept figure in words (a field, a commutative ring, an ordered ring; arrows read "every … is a …") with no Lean names, and the Lean-side picture is the generated instance tree `:::instances 30-meeting-mathlib/demos/RealInstances` (the pinned `Semifield ℝ` trace), as 02-05 does for I34. **Request (optional):** a hierarchy-slice renderer from pinned `#synth` or projection data, for 30-04 and 36-02.

## 7. Records

- Chapter 30 has no first-time lesson (CURRICULUM lists 35-00 and 36-00 only).
- New concept figures registered by the lead: I3001 (30-01, where a tactic comes from) and I3002 (30-04, instance arguments as questions). Both are in `figures/figures.json` and `chapter.json`.
- `hint`'s report contains a celebration glyph before the tactic that closed the goal (`demos/HintOnTheHook.lean`). It is Lean's output; lessons quote it only inside the pinned fence and describe it in words.

## 8. 30-02: `names_used` reads `sub_nonneg.mpr` as one word, and a one-line answer with its marker left is "unanswered" (engine owner; not blocking)

Recorded 2026-12-02 by the 30-02 lesson builder.

**Evidence (a).** `math/chapters/30-meeting-mathlib/exercises/02-ex2-left-right-and-iff/check.toml` first set `names_used = { diff_nonneg = ["sub_nonneg"], both_below = ["max_le_iff"] }`. `./prove check 30-02-ex2 --reference`, whose solution writes `exact sub_nonneg.mpr h` and `exact max_le_iff.mp h`, gave "`diff_nonneg` must use `sub_nonneg` in your part of its proof". `Grade.lineWords` (tools/Grade/Policy.lean) keeps `.` inside a word, so the word is `sub_nonneg.mpr`.

**What the chapter does now (a).** `names_used` names only `add_le_add_left` and `add_le_add_right` (in `add_both_sides`); the two iff theorems rely on `one_tactic` and the denied search tactics. A learner may then close them with another lemma they find (`sub_nonneg_of_le`), which is still the search skill.

**Request (a).** In `names_used`, count a name also when it is the head of a dotted word (`sub_nonneg.mpr`, `h.trans`), or match the constants the identifiers resolved to. Restore step: put the two entries back.

**Evidence (b).** Learner walk for 30-02-ex1 on a scratch copy: the solution with its answer line kept as `exact mul_pos ha hb -- GAP` (the learner replaced `sorry` and kept the marker) prints "starter state not as expected: expected sorry pos_product … , got pass", not "g1 still has its GAP marker". `Prove.Refine` treats a region whose every line ends in `-- GAP` as unanswered (the rule for a `meta` item's `-- GAP` comment line). 33-01-ex1, whose answers take two lines, reports the marker as expected. Every chapter 30 item with `one_tactic` has one-line answers.

**What the chapter does now (b).** Nothing beyond the READMEs, which say to replace the `sorry` line; the message is confusing, not wrong.

**Request (b).** Treat a region as unanswered only when its placeholder lines equal the starter's (`sorry -- GAP`, or the bare `-- GAP` of a `meta` item), so that a changed one-line answer with the marker left gets "g1 still has its GAP marker".

## 9. Records from 30-01 (lesson builder)

- `push Not` in a file without Mathlib is also "unknown tactic" (checked by hand on a scratch core file), but no demo pins it; 30-01 claims "unknown tactic" only for `use` and `by_contra` (pinned by `demos/NoMathlibNoUse.lean`) and says of `push Not` only that Mathlib defines it (registry kind `Mathlib.Tactic.Push.pushStx`). Optional: a third example in `NoMathlibNoUse` (lead's file) would let the M82 callout name all three.
- Slug warning: `setting-up-the-math-package-and` ends in "and" (site warning). The slug comes from `chapter.json`; renaming before URLs freeze is the integrator's call (suggested: `setting-up-the-math-package`).
- `by_contra` picks `Decidable.byContradiction` when Lean finds a `Decidable` instance (Batteries docstring on the pin), so `Classical.choice` comes from `by_contra` only on undecidable goals; `demos/ByContraFootprint.lean` pins both axiom lists, and the lesson words the classical claim accordingly.

## 10. 30-03: the Tactic Predictor reports a `hint` that found nothing as "closed" (engine owner; not blocking) · 30-03 builder

**Evidence.** `labs/models/tactic-predictor/30-meeting-mathlib/demos/SearchLadder.json` first listed `hint` at anchor `r1` (the reordered inequality, `a * b * 2 ≤ a ^ 2 + b ^ 2`). `PROVE_MATH_JOBS=1 ./prove dev labs 30-meeting-mathlib/demos/SearchLadder` recorded `hint` as `closed`, with a report that has no marked line. When no tactic in its list closes the goal, `hint` closes the goal with `sorry` (`math/chapters/30-meeting-mathlib/demos/HintFindsNothing.lean` pins the report followed by "declaration uses `sorry`"). The lab would have shown "closed" for a move that proves nothing. A second finding on the same model: while the three-step proof in `demos/SearchLadder.lean` was a `theorem`, `exact?` at `r1` "closed" the goal with that theorem itself (open-11-03-predictor-environment); the proof is now an `example` (sidecar comment), which changes no anchor, state or fact key.

**What the chapter does now.** `hint` is left out of the model (its candidates: `exact?`, `exact two_mul_le_add_sq a b`, `rw [← mul_assoc]`, `rw [mul_comm]`, `rw [mul_comm, ← mul_assoc]`); the lesson shows `hint`'s two reports from pinned demos instead.

**Request.** Record a candidate whose proof term contains `sorryAx` as its own result (for example `closed-with-sorry`, with the "declaration uses `sorry`" message), and let the site show it as "closed with `sorry`: not a proof". **Restore step:** add `hint` back to the model's candidates.

**Name Forge (§3), chapter applied in part.** `labs/models/name-forge/30-03.json` exists and `./prove dev names 30-03` wrote `generated/names/30-03.json` ("58 names", 14 KB, 2.4 KB gzipped). The lesson still names `lab: tactic-predictor`; switch when the site lab lands.

## 11. 30-04: an `example` that holds `sorry` grades as `pass`; I95 serves 30-04, not yet 36-02 (engine owner; 36 builder; not blocking) · 30-04 builder

**Evidence.** A first draft of `math/chapters/30-meeting-mathlib/examples/WhichNumbers.lean` left the byte and `Fin 5` goals as `example … := by sorry` with `expect = "sorry"`. `./prove check math/chapters/30-meeting-mathlib/examples/WhichNumbers.lean` printed both "declaration uses `sorry`" warnings and then "goal not met: expected sorry, got pass". As named theorems (`expect = "sorry WhichNumbers.on_bytes WhichNumbers.on_fin_five"`) the sidecar was met, but `./prove dev labs` then recorded `exact?` at those anchors as "closed" with "Try this: [apply] exact _root_.WhichNumbers.on_bytes a b": the predictor's environment holds the sorried theorem itself (the open-11-03-predictor-environment effect).

**What the chapter does now.** Every anchor of `WhichNumbers.lean` is an `example` whose own step is `exact two_mul_le_add_sq a b`; the byte and `Fin 5` lines fail on purpose, and the sidecar says `expect = "error failed-to-synthesize"`. The lab then records the honest outcomes: the lemma fails with the missing instance, `exact?` could not close the goal, `decide` refuses free variables.

**Request (engine owner).** Count `sorry` in an `example` toward the verdict (`sorry` with no names, or a name such as `_example` at its line), so a file whose only open goals are examples can declare `expect = "sorry"`; or make a Tactic Predictor candidate run in the environment before its own declaration.

**Note for the 36 builder.** I95 (home 30) is drawn for 30-04 as a ring-side slice in words: field, semifield, commutative ring, commutative semiring, semiring, with ℚ ℝ, ℤ and ℕ placed and the field-to-semifield arrow accented. `DECISIONS/open-36-requests.md` §5 asks for a caption about Monoid, DivInvMonoid, Group and CommGroup, which this drawing does not show. 36-02 can place I95 with a caption that matches it, or draw a group-side variant as `I95b` (home 36) with its own register row. Every arrow of the drawn slice has a pinned card in `math/chapters/30-meeting-mathlib/demos/InstanceCards.lean`.

## 12. Gate 30 attacks are not run by CI (integrator, CI; not blocking) · gate builder

Recorded 2026-12-02 by the chapter 30 gate builder.

**Evidence.** `scripts/ci/gate-attacks.mjs` walks `solutions/chapters/*/gate[/twin]/{mutants,cheats}` at the repository root only (same as `DECISIONS/open-32-integrator-requests.md` §11 and `open-35-gate-vacuity.md`). Gate 30's twelve mutants live under `math/solutions/chapters/30-meeting-mathlib/gate[/twin]/mutants/M1`–`M6`.

**What the chapter does now.** The mutants were run by hand with the script's recipe: rsync of the repository to `.prove-out/scratch/30-gate/course`, each mutant's `.lean` copied over the starter, `PROVE_MATH_JOBS=1 ./prove --root <copy> check 30-gate[-twin]`; all twelve "goal not met" for their stated reasons (AUDIT-LOG/30.md, 30-gate and 30-gate-twin).

**Request.** Add `math/solutions/chapters/*/gate[/twin]` to `attacks()`, targeting `math/chapters/*/gate[/twin]`, with `PROVE_MATH_JOBS=1`.

## 13. Records from the gate builder

- One-line answers with the marker left report "got pass" in every gate-builder item (`30-gate`, `30-gate-twin`, `30-review`, `30-ai1`, `30-ai2`); `30-mx` (a multi-line answer) reports "g1 still has its GAP marker". Same cause and request as §8 (b).
- `30-ai2` compares the fixture with `contract/CONTRACT.lean` (as 34-ai2), not with `ThirdLe.lean`: `ai-check --against` locks every theorem of the contract, so the learner file's witness `third_le_witness` was reported missing from the fixture.
- `30-ai1`: Lean reports only the first unknown name of the assistant's line (`div_le_div_of_le`); the second is never elaborated. The README and ANSWER teach that an error at one name says nothing about the rest of the line. (Fixer round 2: the second name is now `Real.add_pow_two_ge_two_mul`, which no lesson prints; its "Unknown identifier" is pinned in the protected `residue/NameEvidence.lean`.)
- Gate 30 has no `helpers` region on purpose: a multi-tactic helper applied by one `exact` would bypass the one-lemma rule.

## 14. 30-01 exceeds the six-construct cap as scheduled (integrator: schedule or registry `counts`) · 30-01 builder

Status: open, **blocking** for a clean `node site/build.mjs` on chapter 30 (one error), not for grading.

**Evidence.** `node site/build.mjs` (2026-12-02): `math/chapters/30-meeting-mathlib/lessons/01-setting-up-the-math-package-and.md:1 at most six new constructs per lesson, aside from items the construct registry does not count (found 8: ℕ, ℤ, ℚ, ℝ, #check, Type*, Sort*, variable {G : Type*} [Group G]; §3.7)`. The front matter copies `chapter.json` and the schedule exactly, as the lesson brief requires; `generated/constructs.math.json` marks each of `nat-notation`, `int-notation`, `rat-notation`, `real-notation`, `check-math`, `type-star`, `sort-star` and `variable-math` with `counts: true`.

**What the chapter does now.** Nothing: builders may not edit `introduces`/`constructs`, and the lint has no allow marker for the cap.

**Request (either).** (a) Count the four number-system notations as one family on its first member, `ℕ`, as the comparisons count once on `<` (BUILDER-NOTES, "What counts toward the six"); that gives five. (b) Set `counts: false` on `check-math`: `#check` is already introduced on every core path before 30, so the math row restates it rather than teaching it. Either brings 30-01 to six or fewer.

**Resolution (chapter 30 fixer, round 1, 2026-12-02).** Applied in the chapter, as the round-1 review asked: the duplicate `ℕ` and `#check` (introduced on every core path before 30-01) left the 30-01 row, and `Type*`, `Sort*` and `variable {G : Type*} [Group G]` moved to a new 30-04 row, where square-bracket arguments are the topic. `generated/schedule.constructs.json`, `chapter.json` and both lessons' front matter agree; 30-01 now lists four counted constructs. The registry entry `check-math` has no 30-01 row any more; `#check` stays available on every math path through the core registry's entry, as check 12 merges both. No request remains here.

## 15. Fixer round 1 (2026-12-02): requests that are not in the chapter's lane

Recorded by the chapter 30 fixer. None blocks §16.2.

### 15.1 Engine policy messages (engine owner)

**Evidence.** On a scratch copy (`.prove-out/scratch/fix30/course`), `./prove --root <copy> check 30-01-ex2` with the reference's `push Not at hx` replaced by `push_neg at hx`:

```text
  policy: `nonpos_of_le_all_pos` must use `push-not` in your part of its proof; this exercise practises that move (line 23, nonpos_of_le_all_pos)
  policy: `push_neg at hx` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 26, PushedNegations.nonpos_of_le_all_pos)
```

and `./prove --root <copy> check 30-02-ex2` with `exact sub_nonneg.mpr h` replaced by `simpa using sub_nonneg.mpr h` (an item whose `tactics_deny` lists every `simp` form):

```text
  policy: `simpa using sub_nonneg.mpr h` is introduced in 10-05, which the mastery-math and math-express paths through lesson 30-02 do not include, so it cannot be used here; simplify first with `simp [...] at h ⊢`, then close the goal with `exact h` (line 23, LeftRightIff.diff_nonneg)
```

**Request.** (a) Name a required tactic by its spelling (`push Not`), not its registry id (`push-not`). (b) For a deprecated tactic the registry knows by its replacement (`push_neg`, and `nlinarith`-style tactics a reviewer met in another item), say "deprecated on this pin; write `push Not`", not "not a tactic this course teaches". (c) Print the tactic's head and a short excerpt, not the whole tactic text with its arguments. (d) Never suggest a route the item denies: `Grade.tacticAlternative` should drop `simp` when the item's `tactics_deny` lists it, and say only that `simpa` is not on every path.

### 15.2 Environment facts for 30-01 (engine owner, §9.6)

30-01 asks the learner to download Mathlib's cache and open a first Mathlib file. `generated/env.json` does not exist yet, so the lesson points to `START.md` for disk and memory and says in one sentence what the editor shows while Mathlib loads and which folder to open, without numbers. **Request:** generate the disk size of `math/.lake`, the peak memory of one `import Mathlib` file and the first-load time into `generated/env.json` (§9.6), so 30-01 can quote them with `{{fact}}`.

### 15.3 Lesson slugs (site owner)

The two slug warnings of §9 are fixed in the chapter: 30-01 is `setting-up-the-math-package` and 30-04 `lean-knows-r-is-a-field` (the title's kebab-case, `how-lean-knows-r-is-a-field`, has seven words, one over the limit of AUTHORING §7.1). The v2 lesson URLs have not been published, so no redirect was added; `site/redirects.old.json` is the site owner's file. **Request:** if the old v2 slugs were ever deployed, map `/learn/prove-it/30-meeting-mathlib/01-setting-up-the-math-package-and/` and `/learn/prove-it/30-meeting-mathlib/04-how-lean-knows-real-is-a/` to the new pages there.

### 15.4 Figure placements owned by chapters 09 and 11 (integrator)

Round 1 drew two variants for chapter 30: I158b (a Mathlib project) beside I158 in 30-01, and I28b (the ladder at Mathlib scale, with the restate-and-search-again branch) in 30-03. The register rows of I158 (`chapters/09-recursion-and-specs/figures/figures.json`) and I28 (`chapters/11-stuck/figures/figures.json`) still place them in 30-01 and 30-03, so both lessons show the original too, each with a caption that describes only what it draws. **Request:** decide whether chapter 30 keeps the originals; if not, drop the 30-01 placement of I158 and the 30-03 placement of I28 from those rows, and the chapter will remove the two `:::figure` lines and the `chapter.json` entries in the same change.

### 15.5 Misconception wording (integrator; adds to §5)

- `site/misconceptions/M10.json` `truth`: "implicit arguments are not optional defaults" needs one qualification for numerals: when nothing fixes a type, Lean does pick a default for a numeral (ℕ), which changes the statement (`math/chapters/30-meeting-mathlib/demos/RealInstances.lean`, the two `#check` lines of `two_mul_le_add_sq 3 4`). Suggested addition: "A bare numeral with nothing else to fix its type is a natural number; that default changes the statement, so write the type."
- The placements of M49 (30-03), M10 and M55 (30-04) now carry `"note": "revisit"` in the misconception files and in `chapter.json`, as CURRICULUM marks them; only the chapter-30 rows were touched.

### 15.6 A two-step limit for gate answers (engine owner; not blocking)

Gate 30 and its twin now have three goals each whose answer is a restating `rw` and then an `exact`. `one_tactic` cannot express "at most two steps", so those goals use `tactics_require = ["rw", "exact"]` and have no upper bound: a learner may write more steps and pass. **Request (optional):** a key such as `max_tactics = { thm = 2 }`.

## 16. Fixer round 2 (2026-12-02): requests that are not in the chapter's lane

Recorded by the chapter 30 fixer, round 2.

### 16.1 `^` in a learner's tactic line (integrator: schedule row; engine owner: registry) · **blocking for chapter 30**

Cross-reference: §1 (third bullet) and `DECISIONS/open-engine-branches.md` §2, where the same row is requested for every path.

**Evidence.** Learner walks on a scratch copy (`.prove-out/scratch/fix30r2/course`, rsync of the repository, deleted afterwards), `PROVE_MATH_JOBS=1 ./prove --root <copy> check <ID>`, with named rewrite arguments on every item that requires `rw`:

| Item | Answer written | Verdict |
|---|---|---|
| 30-03-ex2 | `rw [add_comm (b ^ 2) (a ^ 2)]` then the lemma | "policy: `b ^ 2` is not part of the course yet, so it cannot be used here (construct `^`)" |
| 30-03-ex2 | `rw [add_comm _ _]` then the lemma | goal met: pass |
| 30-03-st | `rw [mul_comm b a, mul_comm (a * b) 2, ← mul_assoc]` then the lemma | goal met: pass |
| 30-03-st | `rw [mul_comm, ← mul_assoc, add_comm (a ^ 2) (b ^ 2)]` then the lemma | "policy: `a ^ 2` is not part of the course yet … (construct `^`)" |
| 30-gate | `rw [Nat.cast_pow (m + n) 2, Nat.cast_add m n]` then `exact add_sq_le`; `rw [mul_comm c a]` | goal met: pass (no `^` in the arguments) |
| 30-gate-twin | `rw [Nat.cast_pow m 2]` then `exact abs_add_le x _` | goal met: pass |
| 30-review | `have h : ((m : ℝ) - n) ^ 2 = … := by rw [sub_sq, sub_add_eq_add_sub]`, then `rw [h]` and the closing `exact` | "policy: `((m : ℝ) - n) ^ 2` is not part of the course yet … (construct `^`)" on the `have` line; the theorem's own header, which also writes `^`, is not reported |
| 30-05-ex1 | `rw [ge_iff_le]` (no term arguments) | unchanged, passes (reference) |

**What the chapter does now.** The 03-ex2, 03-st, gate and twin READMEs, hints 30-03-ex2 hint 2, 30-gate hint 2, 30-gate-twin hint 2 and 30-review hint 3 say that a rewrite argument that names a term cannot contain `^` yet and that `_` or the unnamed form works. The review supplies `two_mul_counts_nonneg` above its region, so the fix needs no `have`.

**Request.** A schedule row introducing `^` (`«term_^_»`) at 30-01 on the math paths (and at the core lesson that first uses powers), with its registry entry. **Restore step:** remove the `^` sentences from those READMEs and hints, rerun the walk above, and append "Chapter applied" here.

### 16.2 A display filter for emoji in pinned Lean output (site owner)

**Evidence.** Two pinned outputs that the lessons quote by `src=` fence carry emoji that Lean prints: the `hint` report in 30-03 reveal b (`demos/HintOnTheHook.lean`, the marked line starts with a party-popper mark) and the `Meta.synthInstance` trace in the 30-04 fold "Lean's record of the search" (`demos/RealInstances.lean`, a check mark on every step), which also appears in `demos/RationalInstances.lean` for 30-04-st. The owner's direction is no emoji on the pages. `#guard_msgs` must match Lean's text, so the demos cannot change.

**What the chapter does now.** The prose refers to the marks by role ("the line with a celebration mark before it", "a mark on every step that ran") and never asks the learner to type them.

**Request.** In the renderer of `lean` fences and `:::instances` (in `site/lib`, not the chapter's lane), map Lean's U+1F389 (party popper) and U+2705 (check mark), each followed by the variation selector U+FE0F, to `[closed]` and `[ok]` for display only, leaving the copied text and the pinned files as Lean prints them. If the renderer can show an excerpt of a pinned fence (a line range), 30-04 would also show a shorter trace in its fold.

### 16.3 Requiring an explicit application with `@` (engine owner; not blocking)

**Evidence.** 30-04-ex1's `on_reals_spelled_out` asks for `exact @two_mul_le_add_sq ℝ _ _ _ _ _ _ a b`. `names_used` checks only the lemma's name, so the plain `exact two_mul_le_add_sq a b` passes (round-1 walk).

**What the chapter does now.** The README says what the check enforces (one tactic that names the lemma), that it cannot yet tell the `@` form from the plain line, and points to the solution for comparison once the learner passes.

**Request.** A construct requirement for explicit application, for example `constructs_require = { on_reals_spelled_out = ["explicit-app"] }` matching the `@` term syntax (`Lean.Parser.Term.explicit`).

## Site owner, 2026-12-02 (branch round): resolution

§3: 30-03 uses Name Forge (see `open-engine-branches.md` §4). §4: `{{name X}}` now resolves in a Mathlib-branch lesson when a demo or example of the chapter pins `#check X` under `#guard_msgs`; it links to that pinned card, with the pinned type as its title (tried on 30-02's `le_antisymm` row). The chapter may switch its code spans back. §16.2: emoji in pinned output render as `[closed]`, `[ok]` and `[failed]` (copy text unchanged), and ` ```lean src=<path> lines=<a>-<b> ` with an empty body shows an excerpt of the file, for the shorter trace in 30-04. §6 (hierarchy-slice renderer, optional) is not built.

## Integrator, branch fixes (2026-12-02)

§1 and §16.1 resolved. `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). The optional warm-up rows of §1 landed at 30-02 (`mul_comm`, `mul_pos`, `sq_nonneg`, `lt_of_le_of_lt`, `le_of_lt`, `sub_nonneg`, `max_le`, `max_le_iff`, `add_le_add_left`, `add_le_add_right`, `le_refl`, `le_trans`); chapter 30 items keep `search = true` (finding the name is their task; the warm-ups without it were refused on `two_mul_le_add_sq`, `mul_add`, `Nat.prime_def` and similar). Restore applied: the `^` sentences are gone from the 03-ex2, 03-st, gate, twin and review READMEs and from hints 30-gate 2, 30-gate-twin 2, 30-03-ex2 and 30-review; 30-01 says that `^` is read "to the power" and typed `^`, and that learners may write it. §15.3: no v2 lesson URL was ever deployed (`main` carries v1 only), so no redirect is needed for the old 30-01 and 30-04 slugs. §15.4: 30-01 and 30-03 keep I158 and I28 beside I158b and I28b (the lessons use the originals as the core-path recall before the variant); no placement changed. §15.5 and §5: M10 and M82 truths reworded as proposed; AUTHORING §12.12 now points at `30-meeting-mathlib/demos/UseLeavesAGoal#u1`. §12: the CI `math` job runs Gate 30 attacks (`node scripts/ci/gate-attacks.mjs --math`). Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1 (`Not`): the argument of `push` is exempt from the constant walk (`Grade.headArgumentTactics`), so `push Not` needs no row for `Not` (selftest row 274). Items that set `search = true` only for `Not` may drop it.
- §2: an untagged single-position error ("unknown tactic") is a parse error for the verdict as for the "elaborated:" line, and kind `unknown-tactic` exists. Applied: `demos/NoMathlibNoUse.check.toml` is `expect = "parse-error unknown tactic"` and passes.
- §10: see open-23-05-lab-max-recursion.md and open-20-requests.md §7 (`closed-with-sorry`).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done: §1 (`Not` of `push Not`), §2 (`unknown tactic` kind), §8 (a) **resolved 2026-12-08** (`names_used` reads the elaborated proof, so `sub_nonneg.mpr` is a use of `sub_nonneg`; restore step: put the two `names_used` entries of 30-02-ex2 back), §8 (b), §10, §11 (an `example`'s `sorry` counts), §15.1 (a)-(c), §15.6 (`max_tactics`), §16.1 (`^` row).
- Deferred, later: §15.2 (`generated/env.json`, with open-site-fixer-requests §13; reason: CI-runner facts, the lesson gives no numbers meanwhile); §16.3 (an explicit-application requirement; reason: one item, its README states the limit, with open-CP3S-requests §4's form checks).
