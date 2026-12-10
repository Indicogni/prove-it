<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log: CP3-M · Checkpoint 3, Mathematics, after chapter 33

One entry per part, newest last (AUTHORING §12.13). Reviewers are named by role, never by name. Entry format as in `AUDIT-LOG/CP1.md` and `AUDIT-LOG/CP2.md`.

## Entries

### CP3-M build: every part · 2026-12-02 · not yet committed

- Reviewer role: builder agent (CP3-M builder).
- Brief: CURRICULUM §4.8, row CP3-M: chapters 30 to 33 interleaved with the spine; classify "Which Mathlib name? Which number system? Is this statement vacuous through a junk value? Which tactic: `ring`, `linarith` or `positivity`?"; states "where a cast appeared and why `linarith` failed"; spec "an ε–N or divisibility statement from prose, proved for a reference and killing two mutants (kills + witness)". Gradable with `./prove check --checkpoint 3M`.
- Scope, learner side (`math/checkpoints/CP3M-after-33/`): `README.md`; `transfer/PROBES.md`; `classify/QUESTIONS.md`; `states/1-the-cast-in-the-mean/` (`README.md`, `check.toml`, `ANSWERS.toml`, `MeanFix.lean`, `attempt/MeanAttempt.lean` and sidecar); `states/2-the-factor-that-had-to-be-even/` (the same shape, `EvenFix.lean`, `attempt/EvenAttempt.lean`); `review/` (`PR.md`, `REVIEW.md`, `Shortfall.lean`, `check.toml`); `spec/` (`README.md`, `Steps.lean`, `check.toml`); `spec/twin/` (`README.md`, `Batches.lean`, `check.toml`); `paper/README.md`.
- Scope, protected side (`math/solutions/checkpoints/CP3M-after-33/`): `classify/ANSWERS.md` and `ClassifyEvidence.lean`; `transfer/ANSWERS.md` and `TransferEvidence.lean`; `states/StatesEvidence.lean`; per states task `ANSWERS.toml` (with `lesson` keys), `EXPLAIN.md` and the fix's solution, plus `Hidden.lean` (witness) for task 1; `review/` (`Shortfall.lean`, `Hidden.lean`, `REVIEW-ANSWER.md`, `vacuity/extra/{ListsThePair,OneMore}.lean`); `spec/` and `spec/twin/` (reference, `Hidden.lean`, seven hand mutants each under `mutants/M1`–`M7` with `WHAT.md`, seven readings each under `vacuity/extra/`); `paper/RUBRIC.md` and `PaperEvidence.lean`. Each evidence file has a `.check.toml` with `expect = "pass"`.
- Also: `DECISIONS/open-CP3M-requests.md` (five requests, none blocking).

**Design, part by part.**

| Part | Graded | What it interleaves |
|---|---|---|
| transfer, 2 probes | not recorded | 31-03 COMMIT b (`ring` reads no hypothesis) on a field goal with a junk value at `y = 0` (31-04); 30-01 COMMIT a (`use` and what it leaves) on `3 ∣ 12`, where the quick moves close the goal (33-01) |
| classify, 10 questions | self-checked | first move on a set equality (32-01 to 32-03); a Mathlib name (30-02); which number system for `/` (31-01, 12-03) and for a cast of `-` (31-02); vacuity through a junk value (31-04, 12-02); true only through a junk value (31-04, 12-03); `ring`/`linarith`/`positivity` territories (31-03); `∀∃` versus `∃∀` on Euclid (06-05, 33-03); `omega` versus `norm_num` on divisibility and primality (10-02, 33-01); a bounded `decide` sold as the general claim (12-05, 12-01, 33-04) |
| states 1 (`CP3M-st1`) | answers and proof | the cast appears at `unfold mean`; `linarith` cannot use the ℕ fact `h` about `↑count` and `↑total` (31-02, 31-03, 30-05); fixed with `exact_mod_cast` |
| states 2 (`CP3M-st2`) | answers and proof | `apply Dvd.dvd.mul_right` is a CHOICE that turns `2 ∣ n * (n + 1)` into the false `2 ∣ n` (05-02, 33-01); the failing tactic is not the wrong step (the CP2 idea, new surface) |
| review (`CP3M-review`) | fix | one flaw: `Overdrawn b w := b - w < 0` on ℕ never holds (a junk value of truncated subtraction, 12-03, 31-01), so `shortfall_bounds` is vacuous and `hw` is unused (12-02); fixes `b < w` or `(b : ℤ) - w < 0` (31-02) |
| spec (`CP3M-spec`) | kills and witnesses | a divisibility definition from prose, "the step of a sequence" (`StepOf`): three references (one starts at 0; corrected by the master fixer: two of them, `cubic` and `naturals`, start at 0), a family, three wrong steps, a family of wrong steps, three consequences (uniqueness, a sufficient condition, a closure property); the cube needs the 33-04 remainder split; five hidden witnesses (`witness_applies`) |
| spec twin (`CP3M-spec-twin`) | the same | the batch size of an order stream (`BatchSize`), isomorphic, with a mod-6 cube |
| paper | self-graded | `x + 1/x ≥ 2` for `x > 0` in prose; what the statement does not say: two kinds of counterexample without the hypothesis (one only through `1 / 0 = 0`), the ℕ reading true for the wrong reason, the `x ≠ 0` gap in the key identity (31-03 to 31-05, 31-04, 12-03) |

The curriculum asks for "killing two mutants"; AUTHORING §5.1 kind 5 asks for at least two reference objects, three mutants and a family on each side, so the spec has three references plus a family and three mutants plus a family (the stronger rule wins).

- [x] Semantics: every claim about what Lean or Mathlib does is a declaration in an evidence file that builds, or a state read with `./prove goals` on the attempts (lines 20 to 23 of `MeanAttempt.lean`, lines 14 and 15 of `EvenAttempt.lean`). Every lemma name in prose was `#check`ed on the pin first (`Nat.pow_mod`, `Nat.mod_lt`, `Nat.le_of_dvd`, `Nat.dvd_iff_mod_eq_zero`, `Nat.mul_mod`, `Dvd.dvd.mul_right`, `dvd_mul_of_dvd_left`, `dvd_mul_left`, `mul_nonneg`, `le_div_iff₀`, `Nat.cast_pos`, `Nat.cast_sub`, `Set.image_union`, `Nat.exists_infinite_primes`, `ZMod.natCast_eq_natCast_iff'`); `mul_dvd_of_dvd`, `dvd_of_mul_dvd`, `nonneg_mul` and `mul_nonneg_of_nonneg` are unknown names, pinned with `#check_failure`. Claims dropped or reworded after a spike: (1) "`ring` fails" is wrong as a tactic outcome, because `ring` falls back to `ring_nf` and leaves the goal; the evidence uses `ring1`, and the prose says "does not close". (2) `linarith` proves ring identities such as `(a + b) * (a - b) = a ^ 2 - b ^ 2` (it multiplies out, the 31-03 `:::deeper` box), so classify 7(b) answers "`ring`, and `linarith` as well". (3) `decide` on `¬ Nat.Prime 30031` raises a maximum-recursion error that neither `fail_if_success` nor `#guard_msgs` captures on this pin, so question 9 asks about `omega` and `norm_num` only. (4) The spec first offered the `ZMod` route of 33-04, but stating `∀ x : ZMod 3, x ^ 3 + 2 * x = 0` needs a typed `^`, which check 12 refuses; the import was removed and the README names the remainder route only. (5) `ring` is not available under `Mathlib.Tactic.IntervalCases` alone; the spec README says so.
- [x] Framing: docstrings in learner voice, no answers; maintainer notes only in the protected mirror (`Hidden.lean`, protected `ANSWERS.toml`); `node scripts/ci/answer-leak-lint.mjs`: 0 errors. Each spec theorem kills a named misreading (below).
- [x] Originality: the sequences, the order streams, the team mean, the account shortfall and the paper item are the course's own.
- [ ] Accessibility: no figures. A checkpoint is unlabelled and figure-free by design in CP1 and CP2; the parts are text and Lean. The built page (`dist/learn/prove-it/checkpoints/CP3-M/`) was checked for its anchors and redirects, not in a browser.
- [x] Privacy: no names, handles or absolute paths.
- [x] Facts sourced: no goal, message, axiom list or count is typed by hand in rendered prose. A prose lint over all 30 new Markdown files (`lintProse`, `lintHandTyped` and `lintCommandClaims` from `site/lib/lint.mjs`, run by `.prove-out/scratch/cp3m/bin/lintdocs.mjs`): 0 errors, 0 warnings after rewording (first run: 23 errors, of which banned words in two `WHAT.md` lines, an overclaim "guarantee" in `PR.md`, `⊢` goals in the `EXPLAIN.md` files, and numbers next to count words, among them the word "step", which the lint counts).
- [x] Tactic and construct budget: every reference passes the CP3-M policy ("tactics within the CP3-M policy"). Learner lines need no `^` (`DECISIONS/open-CP3M-requests.md` §3). The CP3-M policy stops at chapter 33 although the paths place the checkpoint after chapter 36: `wlog` (34-03) in the review is refused with "not available yet at CP3-M: it is introduced in 34-03", and `grind` (10-03) with "which the mastery-math and math-express paths through CP3-M do not include".
- [x] Lens pairs: the spec is a sequence (math) with an order-stream twin (code); the review is an account (code) and the paper item a real inequality (math); states task 1 is a mean of natural numbers, task 2 a parity claim.

**Verification (real tree, `PROVE_MATH_JOBS=1`; never more than one Mathlib elaboration at a time).**

| Command | Verdict |
|---|---|
| `./prove check --checkpoint 3M` | "CP3-M: not passed yet: review in its starter state; spec in its starter state; st1 in its starter state; st2 in its starter state" |
| `./prove check --checkpoint 3M --twin` | the same line |
| `./prove check --checkpoint 3M --reference` | "0 in starter state, 6 passed, 0 not met" and "CP3-M: passed (review, spec, st1, st2; …)" |
| `./prove check --checkpoint 3M --twin --reference` | "CP3-M: passed (review, spec, st1, st2; …)" |
| `./prove check CP3M-spec --reference` (and `-twin`) | "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Classical.choice, Quot.sound; statement matches; definitions unchanged; every hypothesis used; witnesses proved; vocabulary respected; hidden checks pass; tactics within the CP3-M policy)" |
| `./prove check CP3M-review` / `--reference` | "starter state: as shipped, as expected (sorry overdrawn_examples)", with the `hw` linter warning and the advice line / "goal met: pass … every hypothesis used; witnesses proved; vocabulary respected; hidden checks pass; …" |
| `./prove check CP3M-st1` / `--reference` | starter "(sorry one_le_mean)" and "starter state: no answer yet" / "goal met: pass … witnesses proved; hidden checks pass; …" and "goal met: every answer matches the protected answers (3 questions)" |
| `./prove check CP3M-st2` / `--reference` | starter "(sorry two_dvd_mul_succ)" and "no answer yet" / "goal met: pass (no sorry; axioms: propext, Quot.sound; …)" and "every answer matches" |
| `./prove check …/attempt/MeanAttempt.lean`, `…/EvenAttempt.lean` | "as expected: error unclassified linarith failed", "as expected: sorry two_dvd_mul_succ" |
| `./prove check` on the four `*Evidence.lean` files | "goal met: pass" each |
| `./prove dev vacuity CP3M-spec` (and `-twin`) | always true and always false caught; seven `extra` readings caught (`OnlyMultiples`, `Reversed`, `SomeTerm`, `FirstTermOnly`, `Smallest`, `Strict`, `SecondTerm`); "lists the reference objects: not applicable (the objects are defined after `StepOf`, so its body cannot name them)" |
| `./prove dev vacuity CP3M-review` | always true and always false caught; `ListsThePair` and `OneMore` caught; the built-in "lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)", covered by `ListsThePair` |
| `node scripts/ci/answer-leak-lint.mjs`, `fixture-lint.mjs` | 0 errors each |
| `./prove dev gen --check` | no problem in CP3-M (one problem in `chapters/23-bits`, another builder's) |
| `node site/build.mjs` | "lint: 5 errors": all five in `chapters/23-bits` and `chapters/26-state-machines` lessons, none in CP3-M; the CP3-M page and its anchors `CP3M-review`, `CP3M-spec`, `CP3M-spec-twin`, `CP3M-st1`, `CP3M-st2` are built, with redirects `/CP3-M` and `/x/CP3M-…` |

**Hand mutants** (`.prove-out/scratch/cp3m/bin/attacks.sh`, copy over the starter on a scratch copy, `./prove --root <copy> check`, restore; `gate-attacks.mjs` does not scan `math/solutions/`, request §1). Every one refused; primary and twin alike:

| Mutant | Refused by |
|---|---|
| M1 `sorry` with its marker deleted | "got a proof that still has `sorry` (not_step_cubic_six)" / "(not_batch_cubeOrders_twelve)" |
| M2 declared `axiom` in helpers | syntax lint "`axiom` is not allowed in the helpers region", axioms, kills |
| M3 `max d d` inside the definition | "vocabulary: `StepOf` uses `Max.max`, not in this exercise's vocabulary" (the only failure: the proofs were adapted) |
| M4 `grind` | "policy: `grind` is introduced in 10-03, which the mastery-math and math-express paths through CP3-M do not include" |
| M5 hypothesis `m = n` added | "statement-lock: statement was changed …", plus the unused-hypothesis advice and the witness |
| M6 `native_decide` | "axioms: the proof uses native code evaluation …" |
| M7 `set_option maxRecDepth` in helpers | "syntax-lints: `set_option` is not allowed in the helpers region" |

**Learner walks** (scratch copy): the spec solution with a `-- GAP` marker left in g7 prints "goal not met: your answers are in, but GAP markers are left" and "markers: g7 still has its GAP marker"; the spec with the common-divisor reading (`∀ e, (∀ n, e ∣ a n) → e ∣ d`) and adapted proofs passes, with two advice lines (the hypotheses `hc`, `hd` become unnecessary), which is why the README says that more than one way of writing the prose passes; states task 1 with `cast_at = "21"` and `why = "h"` prints "`cast_at`: `21` is not the answer; … revisit 31-02" and the same for `why` with 31-03; states task 2 with `exact Nat.two_dvd_mul_add_one n` is refused ("a real library name, but it is not introduced in the course yet"), and the 33-04 remainder route fails there because `interval_cases` is not imported (the README says to build each witness); the review fixed with `b < w` passes with either proof of `overdrawn_examples` (`refine … <;> omega`, or `omega`, `decide`, `decide`), with `b ≤ w` fails `¬ Overdrawn 4 4`, and with only the markers deleted fails `overdrawn_examples` and keeps the `hw` advice.

**Deviations.**

- States task 2 refuses library names (`search = false`) instead of forbidding the library's parity lemmas by absence (AUTHORING §4.6): `Nat.two_dvd_mul_add_one` and `Nat.even_mul_succ_self` exist under every import that brings `ring` or `interval_cases` (a `forbid_constants` spike with `Mathlib.Tactic.IntervalCases` was refused as "present under this item's imports"). The task forbids no result: its proof is part of a states task, and the README says why names are refused.
- `review/REVIEW.md` has front matter, unlike CP1 and CP2, so that its anchor and short URL match the engine ID `CP3M-review` (request §2).
- No figure: as CP1 and CP2.
- `README.md` `minutes: 185` is the hand sum of the parts plus reading, as CP2's; the page shows the generated sum of the parts that have front matter.

**Still open.** `DECISIONS/open-CP3M-requests.md` §1 (CI attacks under `math/solutions/`), §2 (site part IDs), §3 (`^` row, restore table), §4 and §5 (existing engine requests). Reader passes by a programmer, a mathematician and a student, and a master fixer round, as for CP1 and CP2.

### CP3-M master fixer · 2026-12-02 · not yet committed

- Reviewer role: master fixer agent, on the findings of the checkpoint's review round (22 findings from several reviewers, some overlapping: 20 accepted, 6 of them in part; 2 rejected). Each finding was reproduced on the real tree or on a scratch copy (`.prove-out/scratch/cp3m-fix/course`; variants in `.prove-out/scratch/cp3m-fix/v/`, runner `.prove-out/scratch/cp3m-fix/bin/attacks.sh`) before it was accepted.
- Scope, learner side: `README.md`; `transfer/PROBES.md`, `classify/QUESTIONS.md`, `paper/README.md` (front matter); `classify/QUESTIONS.md` (questions 4, 5, 9); `states/1-…/README.md`, `states/2-…/README.md`; `review/REVIEW.md`, `review/Shortfall.lean`; `spec/README.md`, `spec/Steps.lean`, `spec/check.toml`; the same three under `spec/twin/`. Protected side: `classify/ANSWERS.md`, `ClassifyEvidence.lean`; `review/Shortfall.lean`, `Hidden.lean`, `REVIEW-ANSWER.md`, `vacuity/extra/{ListsThePair,OneMore}.lean`, new `vacuity/extra/Above500.lean`; `spec/Steps.lean`, `Hidden.lean`, `mutants/M1`–`M7` (regenerated on the new reference, `M4/WHAT.md` lesson), new `vacuity/extra/{FirstTwoTerms,CommonDivisor}.lean`; the same under `spec/twin/`. `DECISIONS/open-CP3M-requests.md` (§2 note, new §6 to §9).

**Accepted.**

- (Spec: "largest" checked on the first two terms; two reports.) Reproduced: `StepOf a d := (∀ n, d ∣ a n) ∧ ∀ e, e ∣ a 0 → e ∣ a 1 → e ≤ d` with adapted proofs (`v/TwoTerm-old.lean`) printed "goal met: pass … witnesses proved; vocabulary respected; hidden checks pass" on the old item. Every old reference had the true step as the gcd of its first two terms. New locked reference `pairs n = 4 * (n / 2) + 6` (6, 6, 10, 10, …; step 2) with `step_pairs`; twin `twoDay n = 4 * (n / 2) + 8` (batch 4) with `batch_twoDay`. The sequences use `/` by a numeral (12-03) and need no `^`, no `ring` and no parity lemma; the references prove them like `step_evens`. Not the reviewer's `n * (n - 1)`: it adds truncated subtraction, a second idea, to the same kill. `vacuity/extra/FirstTwoTerms.lean` (both): "caught (a locked theorem is false for it: `¬Steps.StepOf Steps.pairs 2`)", twin `¬Batches.BatchSize Batches.twoDay 4`. A "first k terms" reading for k of 3 or more still passes; `Hidden.lean` says so.
- (Spec: the common-divisor reading accepted on purpose.) The prose gives the zero sequence no step; `∀ e, (∀ n, e ∣ a n) → e ∣ d` makes 0 its step. New locked kill `not_step_zeros (d : ℕ) : ¬ StepOf zeros d` (`zeros` is 0 everywhere), twin `not_batch_idle`. `vacuity/extra/CommonDivisor.lean` (both): caught by those theorems. Both READMEs now say "each misreading of the prose the course tried", not "we know of". The item now has thirteen theorems (`g1`–`g13`, renumbered); interface tables, counts, the six refused sequence names and `minutes: 55` (from 50) updated in both READMEs; the `/` reading added. `./prove dev vacuity CP3M-spec` and `-twin`: always true, always false and all nine extra readings caught.
- (Spec READMEs: "one of them starts at 0".) Two do (`cubic`, `naturals`; `cubeOrders`, `counted`): fixed in both READMEs, the `Hidden.lean` notes and the build entry's design table above.
- (Spec notes stale.) `Hidden.lean` no longer offers the `ZMod 3` route, and names 12-02 and 12-06 (12-04 on the paths that include it) instead of 12-04 alone; `mutants/M4/WHAT.md` (both) `lesson: 10-03`, as the grader's message says.
- (Review: the negative half pinned at two small pairs.) Reproduced: `b < w ∨ 500 < w` passed. `overdrawn_examples` is now `(∀ b k : ℕ, Overdrawn b (b + k + 1)) ∧ (∀ b k : ℕ, ¬ Overdrawn (b + k) b)`; its docstring, `REVIEW-ANSWER.md`, `Hidden.lean` and the two extra readings follow. New `vacuity/extra/Above500.lean`: caught. Walked: the `b < w` fix with `exact ⟨fun b k => by omega, fun b k => by omega⟩` passes; the reference (`(b : ℤ) - w < 0`) passes; the starter is "as shipped, as expected (sorry overdrawn_examples)" with the `hw` advice.
- (Classify 7(b) required a `:::deeper` fact.) Confirmed: 31-03's table puts "products and powers of unknowns" outside `linarith`, and only the "Where territories overlap" box says otherwise (AUTHORING: later material may mention a deeper box, never require it). The key is now "(b) `ring`", and an answer that adds `linarith` is right too, with the box named as the reason. The question is unchanged; `ClassifyEvidence.lean` still proves (b) by `linarith`.
- (Classify 9 was 33-01's worked example.) Now `4087 = 61 * 67`, `61 ∣ 4087`, `¬ Nat.Prime 4087`; `grep` finds 4087 nowhere else in the course.
- (Classify 5 gave half the answer.) "a teammate states".
- (Classify 4 repeated the 10-02 math Core exercise.) Now a cast to ℝ, asking for which pairs the two sides differ (exactly when `a < b`) and which hypothesis repairs it; the answer names 10-02. Evidence: the inequality for every `a < b`, the pair 2, 5, `Nat.cast_sub` to ℝ and to ℤ.
- (README gave away answers.) The "Who finds this checkpoint hard" bullets now name the part and the general difficulty only; the misconception bullet's examples (`7 / 2`, `(3 : ℕ) - 5`) appear in no part, and `ClassifyEvidence.lean` now checks them. Removed: `b - w < 0`, "`↑count` is not `count`", "two unknowns to `linarith`", `x / 2 * 2 = x`, and the warning clue.
- (Policy sentence.) "Every tactic of chapters 00 to 12 and 30 to 33 on your path" is now "the tactics introduced by chapter 33 on every path that includes CP3-M (so not `grind` or `simpa`)", in the README, `REVIEW.md`, both states READMEs and both spec READMEs.
- (Time: two estimates 90 minutes apart; README figure typed.) `transfer/PROBES.md` (10), `classify/QUESTIONS.md` (30) and `paper/README.md` (30) have front matter (`id` `CP3M-transfer`, `CP3M-classify`, `CP3M-paper`, as CP3-S's parts); the page now shows "2 h 49 min, the sum of the parts' own estimates; the README estimates 3 h 10 min in all", and the README's Time section says the difference is reading. The anchors are `CP3M-…` for every part. A generated README figure needs a site macro: requests §9.
- (Coverage, in part.) `covers` gains 33-02 (`Nat.dvd_add` in the references). Chapter 32 is assessed only by classify question 1, which is self-checked, and 30-04 by no part; recorded here. Not done: a graded chapter-32 or gcd angle; the curriculum row's graded parts are a cast state, a divisibility spec and a review, and adding a part or theorems beyond them is a design change for the owner.
- (States task 2: the refusal message names the schedule; two reports.) Reproduced: `dvd_mul_of_dvd_left` and `Dvd.dvd.mul_left` each get "is a real library name, but it is not introduced in the course yet". `constructs_deny_reason` attaches only to "is not allowed in this exercise" lines (`tools/Grade/Policy.lean` line 394), so no item key can reword it. The task README now says the refusal covers names the lessons taught, with `dvd_mul_of_dvd_left` (30-02), and what the message means here. Engine request §8(a).
- (`show … by ring` refused with a misleading message.) Reproduced (the reviewer asked for no CP3-M change; one sentence of guidance was added anyway until the message changes): "`by ring` is not part of the course yet … (construct `byTactic'`)". The states task 2 README now says to state such an equation with `have … := by ring`; engine request §8(b).
- (Placement after chapter 36, in part.) Confirmed: CURRICULUM §4.8 and the AUTHORING diagram say after 33; `site/paths.json` (integrator-owned, BUILDER-NOTES rule 5) puts CP3-M after 36 and CP3-S after 26, with no ruling. Request §6; the README keeps describing what the paths do.
- (Process gaps, in part.) The `search = false` deviation is now request §7 (ruling requested). The hand-read states stay under the existing request §5.

**Rejected.**

- (Review: vary the flaw kind.) The curriculum row for CP3-M asks "Is this statement vacuous through a junk value?", and the flaw is exactly that, through truncated subtraction, with a cast-placement fix (31-02) that CP2's review does not have. The front matter of `REVIEW.md` stays: it is the recorded workaround for request §2 (site-owned `partId`), and the task-text sentence is its first line after the front matter.
- (`^` in learner lines.) A cross-course construct row, owned by the integrator and the engine owner and already tracked (request §3, `DECISIONS/open-31-construct-rows.md` §1). The README paragraphs are the workaround, with a restore note. Not a CP3-M fix.

**Verification (real tree, `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time).**

| Command | Verdict |
|---|---|
| `./prove check --checkpoint 3M` and `--twin` | "6 in starter state, 0 passed, 0 not met"; "CP3-M: not passed yet: review in its starter state; spec in its starter state; st1 in its starter state; st2 in its starter state" |
| `./prove check --checkpoint 3M --reference` and `--twin --reference` | "0 in starter state, 6 passed, 0 not met"; "CP3-M: passed (review, spec, st1, st2; …)" |
| `./prove check CP3M-spec --reference`, `CP3M-spec-twin --reference`, `CP3M-review --reference` | "goal met: pass, checked by the kernel against the locked statement (… every hypothesis used; witnesses proved; vocabulary respected; hidden checks pass; tactics within the CP3-M policy)" |
| `./prove dev vacuity CP3M-spec`, `-twin` | every variant caught, including `FirstTwoTerms` and `CommonDivisor` |
| `./prove dev vacuity CP3M-review` | always true, always false, `Above500`, `ListsThePair`, `OneMore` caught; built-in "lists the reference objects" not caught, as before (covered by `ListsThePair`) |
| the 14 spec mutants (`bin/attacks.sh`) | M1 `sorry`, M2 `axiom` (syntax lint, axioms, kills), M3 vocabulary `Max.max` only, M4 policy `grind` "introduced in 10-03", M5 statement lock, M6 native code, M7 `set_option`: each refused for its stated reason, primary and twin |
| `./prove check` on the four `*Evidence.lean` files | "goal met: pass" each |
| prose lint (`.prove-out/scratch/cp3m/bin/lintdocs.mjs`), `answer-leak-lint.mjs`, `fixture-lint.mjs` | "30 files, 0 errors, 0 warnings"; 0 errors; 0 errors |
| `./prove dev gen --check` | up to date |
| `node site/build.mjs` | "lint: 1 errors": `chapters/26-state-machines/lessons/00-…` (another builder's), none in CP3-M; the page builds with the anchors above and `/x/CP3M-…` redirects for every part |

### CP3-M fixer: placement and generated time · 2026-12-02 · not yet committed

- Reviewer role: fixer agent, on one merged minor finding (site QA "README says the paths place CP3-M after chapter 36", with `DECISIONS/open-CP3M-requests.md` §6 and §9).
- Scope: `site/paths.json` (the `software`, `math` and `math-express` branch steps); `site/lib/md.mjs`, `site/build.mjs` (`{{time CPn}}`, `checkpointTime`, the typed-total check), `site/test/lib.test.mjs`; `math/checkpoints/CP3M-after-33/README.md`, `checkpoints/CP3S-after-23/README.md`, `checkpoints/CP2-after-12/README.md` with the front matter of its `transfer/`, `classify/`, `review/` and `paper/` parts, `checkpoints/CP1-after-07/README.md` and `review/REVIEW.md`; AUTHORING §3.2 and §4.2, `site/README.md`; `DECISIONS/open-CP3M-requests.md` (resolution of §6 and §9).

**Accepted.**

- (Placement.) Reproduced: `paths.json` listed CP3-M after the step of chapters 30 to 36 and CP3-S after 20 to 26, while the engine (`addSteps`) and the site (`lib/paths.mjs`) insert a checkpoint after the last lesson of its `after` chapter, so `./prove path math --list` and the pager already put CP3-M between 33-05 and 34-01. Fixed at the root: the chapter steps are split at the checkpoint (20 to 23, CP3-S, 24 to 26; 30 to 33, CP3-M, 34 to 36), with `exclude` and `lens_lessons` going with their chapters. Every path's expanded step list (`lib/paths.mjs`, scratch `cp3m-fix/expand.mjs`) compared equal before and after. CURRICULUM §4.8 and the AUTHORING diagram already said 23 and 33; no ruling needed. README: "The paths place it after chapter 33, before chapter 34."
- (Two times on the page.) `{{time CPn}}` quotes the page's generated figure; the README front matter loses `minutes: 190`, and the Time section no longer types per-part figures or a reading allowance. The page now shows one time, "2 h 49 min, the sum of the parts' own estimates". The workaround sentence ("the page shows both figures") is gone. The same for CP2 (was 170 typed, four parts untimed; now 2 h 30 min), CP3-S (185; now 3 h 5 min) and CP1 (130 and "About two hours"; now 2 h 10 min, the review's 15 minutes moved from the table into its front matter), because the build now refuses a checkpoint README with `minutes`.

**Verification.**

| Command | Verdict |
|---|---|
| `node .prove-out/scratch/cp3m-fix/expand.mjs`, before and after | identical step lists on all six paths |
| `./prove path math --list`, `software --list` | `… 33-05 CP3-M 34-01 …`, `… 23-05 CP3-S 24-01 …` |
| `node site/build.mjs` | "lint: 0 errors"; CP3-M page "Time: 2 h 49 min, the sum of the parts' own estimates" and the README's `{{time CP3-M}}` renders "2 h 49 min" |
| `node --test site/test/*.test.mjs` | 0 failed (new test: `{{time CPn}}` and its malformed forms) |
| `./prove dev facts` (full run), `./prove dev gen`, `gen --check` | facts rewritten; gen up to date (one rerun after another builder's change made `drills/CARDS.md` stale) |
| `./prove check --checkpoint 3M` | "6 in starter state, 0 passed, 0 not met" |
| `./prove check --checkpoint 3M --reference`, `--twin --reference` (`PROVE_MATH_JOBS=1`) | "0 in starter state, 6 passed, 0 not met"; "CP3-M: passed (review, spec, st1, st2; …)" |
| `./prove check --checkpoint 1`, `2`, `3S` with `--reference` (front matter added to CP1 and CP2 parts) | "CP1: passed", "CP2: passed", "CP3-S: passed" |

## Content fix (2026-12-09)

- [x] Finding (minor): the `g2` GAP comment of `review/Shortfall.lean` said "prove the three facts", but `overdrawn_examples` is a conjunction of two. Now "prove the two facts", in the starter and the solution mirror.
