<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log: drills · reps, mastery drills D1 and D2

One entry per build or review round, newest last (AUTHORING §12.13). Reviewers are named by role, never by name. Entry format as in `AUDIT-LOG/CP3M.md`.

## Entries

### Drills build: reps, D1, D2 · 2026-12-09 · not yet committed (base 9f320889)

- Reviewer role: builder agent (drills builder).
- Brief: CURRICULUM §4.13: about fifteen ten-minute reps under `drills/reps/`, each one `./prove check`, on the listed skills; `drills/mastery/D1` and `D2`, each with software and math variants and twins, two hours, blank page, unseen domain, graded like gates with `./prove check --drill N [--twin]`; `drills/CARDS.md` generated. AUTHORING §5.3 item 4 (two drills passed under gate criteria), §6 (layout), §7.8 to §7.10.
- Scope, learner side: `drills/README.md`; `drills/reps/HINTS.md` and fifteen core reps `drills/reps/NN-slug/` (README, starter, `check.toml`; rep 12 also `teammate/Garage.lean` with its sidecar); `math/drills/reps/HINTS.md` and three math reps (13 to 15); `drills/mastery/D1/README.md`, `D2/README.md`; the software variants `drills/mastery/D<n>/software/` and `software/twin/`; the math variants `math/drills/mastery/D<n>/math/` and `math/twin/`.
- Scope, protected side: `solutions/drills/…` and `math/solutions/drills/…`: every reference; `Hidden.lean` for reps 9, 12 and 18 and for every drill variant; hand mutants, cheats and accepted variants (below); `vacuity/extra/` readings for the four math variants.
- Also: `DECISIONS/open-drills-engine-requests.md` (§1 and §2 blocking), `DECISIONS/open-drills-site-requests.md` (not blocking). `DECISIONS.md` is not regenerated (`node scripts/ci/decisions-index.mjs` is the integrator's run, as for the other open files of this round).

**Placement.** The math variants and math reps import Mathlib, so they sit at the same relative path under `math/` (`math/drills/…`, mirrors under `math/solutions/drills/…`), as math-lens items of core chapters do; AUTHORING §6 lists `drills/mastery/{D1,D2}/{software,math}/` under the root, which the package boundary (§12 rule 5) does not allow for the math side. Recorded in the engine request §2.

**Design of the mastery drills.**

| Variant | Domain (unseen: no chapter, checkpoint or capstone file names it) | Learner writes | Graded by |
|---|---|---|---|
| D1-software | Luhn check digit of a card number | `luhnSum` (definition from prose), `spec` (statement), `spec_checkDigit`, `single_error`, `swap_detected` (unless 0 and 9), `swap_missed` | hidden `#guard`s and witnesses; mutation of `checkDigit` against M1 to M6 |
| D1-software-twin | EAN-13 barcode check digit (weights 1 and 3) | the same, swap exception "digits 5 apart" | the same |
| D1-math | sum-free sets of naturals; Schur's case k = 2 | `SumFree`, twelve theorems (two references and a family; three non-members and a family; three consequences; `schur_four`, `schur_five`) | kills, five hidden witnesses, four `vacuity/extra` readings |
| D1-math-twin | product-free sets; the same split on powers of 2 | `ProductFree`, twelve theorems | the same |
| D2-software | latest backup snapshot in a time window | `Stamp.before` (lexicographic order from prose), six order laws, `spec`, `spec_latest` (induction through the order API) | hidden `#guard`s and witnesses; mutation of `latest` against M1 to M9 |
| D2-software-twin | last train in a span of a departure board | the same over (hour, minute, second) | the same |
| D2-math | Lipschitz functions on ℝ | `Lip`, ten theorems (affine family, `abs`, `line`; `line` with 2, `square` for every K; sign, monotonicity, sum, composition; uniform continuity, ε–δ) | kills, five hidden witnesses, four readings |
| D2-math-twin | integer sequences with bounded steps | `Steady`, ten theorems (the consequence is `steady_far`, by induction) | the same |

Each software `spec` needs every one of its parts: in D1, `f body < 10` alone kills only M1 and `valid (f body :: body)` alone kills all but M1 (cheats C2, C3); in D2, leaving out maximality, the window, membership or the `none` case lets M1/M5/M7, M2/M3/M4/M6, M9, or M4/M8 through (cheats C2 to C4). Domain novelty checked with a case-insensitive search of every chapter, checkpoint and capstone file: no hit for Luhn, barcode, sum-free, Schur, product-free, Lipschitz, snapshot (one unrelated use), backup, retention; "version" appears in 20-02-ex2, so a versions domain was dropped for D2.

**Design of the reps.** One skill each, ten minutes, graded at its README's `lesson:` (the engine request §1 asks for that policy point; the scratch engine uses it). Skills enforced by `check.toml`: `tactics_require` (`intro`/`apply`, `rcases`, `obtain`/`refine`, `calc`, `rw`, `induction`, `simp only`, `cases`), `tactics_deny` (for example `assumption` in rep 1, `omega` and `simp` in reps 4 and 5, bare `simp` in rep 7), `one_tactic` (rep 8), `term_only` and the search-tactic refusal (rep 11), `meta = "same-file"` with a hidden suite on unseen goals (rep 18), an error goal (rep 12), `search = true` where finding a library name is the skill (reps 7, 9, 11, 13 to 15, 17). Rep 9 was first a knockout-rounds recursion on `(n + 1) / 2`; the learner walk showed Lean proves its termination with no `termination_by`, and so does a bisection on two arguments and a count-up to a constant, so it became Euclid's square cuts (`squares h (w % h)`), where Lean finds no measure.

- [x] Semantics: every reference elaborates on the pin and passes `--reference`; every claim in a README about what Lean does was run first (the `bv_decide` counterexample of rep 16 on the pin is `b = 2007, a = 727`; Lean's automatic termination for the first rep 9 designs; the two-argument recursion's vocabulary, `PSigma.casesOn`). The Luhn test number and the EAN-13 test number are pinned by `#guard`s, as is every digit weight quoted in the D1 READMEs.
- [x] Framing: docstrings in learner voice; maintainer notes only in the protected `Hidden.lean` files; no answers in shipped `check.toml` comments.
- [x] Originality: all domains, objects and theorems are the course's own; the facts (Luhn, EAN-13, Schur's S(2) = 4, Lipschitz implies uniformly continuous) are standard mathematics.
- [x] Mixed audience: each mastery README has "Who finds this drill hard, and why" for programmers, proof writers and self-learners; each rep README says the skill in code terms and in paper-proof terms ("on paper: …").
- [x] Prose lint: `lintProse`, `lintHandTyped` and `lintCommandClaims` (`site/lib/lint.mjs`) over the 117 Markdown files of the drills (`.prove-out/scratch/drills/bin/lintdocs.mjs`): 0 errors, 0 warnings, after rewording (first run: 20 errors: "obviously" and "just" in three `WHAT.md` lines, "easy" in rep 4, lesson IDs at a sentence's end next to a count word, digit and sequence values next to "theorems" and "steps"; the last two and the rep titles carry `lint-allow: number` with a reason).
- [x] Privacy: no names, handles or absolute paths.
- [ ] Accessibility: no figures; the drills page was checked for its anchors, not in a browser.
- [ ] Graded by the repository's engine: only the four software variants (see "Verification"); the reps and the math variants wait for the engine requests §1 and §2.

**Verification.** Two engines: the repository's (unpatched), and a scratch copy (`.prove-out/scratch/drills/course`, an rsync of the repository with `tools/` patched as in `open-drills-engine-requests.md`, "The patch"). Math runs used `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time.

| Command | Engine | Verdict |
|---|---|---|
| `./prove check D1-software` (also `-twin`, `D2-software`, `D2-software-twin`) | repository | "starter state: as shipped, as expected (sorry); fill the GAP regions next" |
| `./prove check D1-software --reference` (also the three others) | repository | "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Classical.choice, Quot.sound; statement matches; definitions unchanged; every hypothesis used; witnesses proved; vocabulary respected; every wrong version rejected; hidden checks pass; tactics within the drills policy)" |
| `./prove check --drill 1` | repository | "D1: not passed yet: one of software must pass (software in its starter state)": the math variant is not seen (engine request §2) |
| `./prove check rep-04`, `./prove check D1-math` | repository | "usage: rep-04 is not an item ID …"; "usage: no item `D1-math`; chapter D1 has D1-software, D1-software-twin" (engine requests §1, §2) |
| `./prove check --drill 1`, `--drill 1 --twin`, `--drill 2`, `--drill 2 --twin` | scratch | "2 in starter state, 0 passed, 0 not met" and "D<n>: not passed yet: one of software, math must pass (software in its starter state; math in its starter state)" |
| `./prove check --drill 1 --reference`, `--drill 1 --twin --reference`, `--drill 2 --reference`, `--drill 2 --twin --reference` | scratch | "0 in starter state, 2 passed, 0 not met" and "D<n>: passed (software, math; …)" |
| `./prove check D1-math --reference` (and `D1-math-twin`, `D2-math`, `D2-math-twin`) | scratch | "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: …; statement matches; definitions unchanged; every hypothesis used; witnesses proved; vocabulary respected; hidden checks pass; tactics within the drills policy)", the axioms being `propext`, `Quot.sound` and `Classical.choice` in each |
| `./prove check rep-NN` for all eighteen | scratch | "starter state: as shipped, as expected (sorry); fill the GAP regions next" (rep 12: "(sorry free)") |
| `./prove check rep-NN --reference`, reps 1 to 17 | scratch | "goal met: pass, … tactics within the NN-LL policy" with the rep's lesson (rep 12: "goal met: error omega-failed free g"; rep 11: "constructs within the 11-03 policy") |
| `./prove check rep-18 --reference` | scratch | refused by check 12 on `macro` ("not part of the course yet"), as every graded item of chapter 43 is; with the 43-03 row of `open-43-construct-rows.md` added to the scratch copy and `./prove dev constructs` run there: "goal met: pass … hidden checks pass; tactics within the 43-03 policy" |
| `./prove check drills/reps/12-make-it-minimal/teammate/Garage.lean` | both | "as expected: error omega-failed free g" |
| `./prove hint rep-04 2` | scratch | "rep-04 hint 2 of 4" and the hint text |
| `./prove dev vacuity D1-software` (and `-twin`, `D2-software`, `-twin`) | scratch | `luhnSum`/`codeSum`/`Stamp.before`/`Time.earlier`: a constant caught by a hidden `#guard`; the identity not applicable; `spec`: always true, always false, mentions the implementation, inlines a copy: all caught |
| `./prove dev vacuity D1-math` (and `-twin`, `D2-math`, `-twin`) | scratch | always true and always false caught; every `extra` reading caught (`DistinctOnly`, `DoubleOnly`/`SquareOnly`, `OrderedPairs`, `SomeSum`/`SomeProduct`; `Reversed`, `NoAbsOnRight`/`NoAbs`, `Strict`, `SomePair`/`SomeStep`); "lists the reference objects": not applicable for D1 (objects defined after the definition) and D2-math (no object of type ℝ), caught for D2-math-twin |
| `./prove dev gen --check` | both | no problem in the drills (exit 0); `drills/CARDS.md` up to date |
| `node site/build.mjs` | repository | "lint: 0 errors, 53 warnings", none in the drills; `/learn/prove-it/drills/` lists fifteen reps and D1, D2 with their software variants and twins (site request §1 for the math side) |

**Attacks** (`.prove-out/scratch/drills/tools/attack.py`: each folder's files copied over the starter on the scratch copy, `./prove check <ID>`, restored; `gate-attacks.mjs` does not list drills, engine request §7). Every attack refused, every accepted variant passed:

- D1-software and twin, cheats C1 to C8: `spec := True` (every hand mutant survives, named by its `WHAT.md` line); `< 10` only (M2 to M6 survive); `valid` only (M1 and one systematic mutant survive); `f body = checkDigit body` (check 11, "the implementation it is meant to judge"); `sorry` without marker; `native_decide`; an `axiom` in `helpers`; `pre = []` added to `single_error` (overlay and statement lock). Accepted A1: `luhnSum` through a flag helper in region `s1`.
- D2-software and twin, cheats C1 to C7: `True`; no maximality; no `none` case; no membership; equality with `latest`; `sorry`; `before_total` for one day only. Accepted A1: the order as `decide` of a proposition.
- D1-math, D2-math and twins, hand mutants M1 to M6: `sorry` without marker; an `axiom` in `helpers`; a weakened locked statement; `exact?` left in a proof; `set_option maxHeartbeats 0`; a changed supplied object. Each refused for its stated reason (sorry, syntax lint and axiom check, overlay and statement lock, search tactic or its failure, syntax lint or overlay, overlay and definition-body check).

**Learner walks** (`tools/walk.py`, a plausible wrong answer per rep on the scratch copy): rep 1 `assumption` refused ("not allowed in this exercise"), a left marker reported; rep 2 a pattern without the `∨` leaves unsolved goals; rep 3 a wrong witness is a type mismatch; rep 4 `omega` refused ("must use `calc`"); rep 5 `rw [hp]` in the wrong direction fails ("did not find an occurrence"), while `rw [hp] at ht` passes, an honest route; rep 6 without `generalizing` the `rw [ih]` fails; rep 7 bare `simp` refused, `simp?` left refused; rep 8 `omega` on `n * n` fails, two tactics refused ("asks for one tactic"); rep 9 without `termination_by` fails to elaborate, a wrong recursion fails a hidden `#guard`; rep 10 `decide` cannot decide `¬ Paired 1`; rep 11 `exact?` left refused, `Nat.min_le_left` a type mismatch; rep 12 a reproduction that unfolds `free` no longer matches the goal; rep 13 the step without `ih` leaves goals; rep 14 `push_cast` without `[h]` leaves a goal `rfl` cannot close; rep 15 a threshold from `1 / ε` fails `linarith`; rep 16 a pair that does not break the claim is refuted by `decide`; rep 17 `cases` without `hl :` loses the equation (unknown identifier).

**Known gaps, recorded.**

- Rep 12: a reproduction with a different `free` passes, because hidden checks do not run when the goal is an error (engine request §6; `42-05-ex1` has the same gap).
- Rep 5: the skill is `←`, but rewriting the hypothesis forward is also accepted; the README asks for the backward rewrite of the goal and does not claim the grader checks the direction.
- Rep 18 waits for the 43-03 construct row (`open-43-construct-rows.md`).
- The drill verdict line ends "the README lists the parts you check yourself"; a mastery drill has none (wording, engine request §4 covers the hint message only).

**Deviations from the brief.** Eighteen reps, not "about fifteen": the curriculum's list has eighteen skills. The math variants and math reps sit under `math/` (above). The reps are graded at their own lesson's policy, not at the `drills` step, so rep 12 serves Essentials learners (owner ruling 0006 #13).

### Drills master fixer: review findings, engine requests landed · 2026-12-09 · not yet committed (base 9f320889)

- Reviewer role: master fixer for the drills (subagent). Each of the 37 review findings was checked on the repository itself before it was fixed or rejected; the verdicts below come from the repository's engine (`./prove`, rebuilt with `lake build prove prove-worker`), not from the builder's scratch copy. Math runs used `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time. Scratch files are under `.prove-out/scratch/drills-fix/`.
- Correction to the build entry above: its "Mixed audience" line said every rep README had an "on paper" sentence; ten did not (reps 1, 5, 7, 8, 11, 12, 13, 14, 16, 18). They have one now. Its unticked "Graded by the repository's engine" line is now met (below). The timed learner walk of the eight mastery variants, which AUTHORING §16.2 asks for, was **not** run in this round and stays open: the two-hour budget of each variant is an estimate, not a measurement.

**Engine (findings 1, 13, 14, 21; open-drills-engine-requests §1 to §4 and §7).** Reproduced first: `./prove check rep-01` printed "usage: rep-01 is not an item ID, a file or a folder", `./prove check D1-math` "usage: no item `D1-math`; chapter D1 has D1-software, D1-software-twin". Fixed in `tools/`: `Common/Id.lean` (`rep-NN` is `.part "rep" "NN"`, `ItemId.isRep`, `#guard`s); `Common/Paths.lean` (`setDir?`: a rep in `drills/reps/NN-*` of either package; a drill part in the package whose `drills/mastery/D<n>/<part>/check.toml` exists); `Prove/Check.lean` (`itemIdOfRel?` maps `[math/]drills/reps/<NN-slug>`; a rep is graded at its README's `lesson:`; at the `drills` step a part under `math/` is judged on `mastery-math`, one in core on `mastery-software`, all paths when the course has neither; `setFolders` lists `drills/reps` of both packages, so `check --all`, `dev gen --check`, `dev vacuity --all`, lints and "did you mean" reach the reps); `Prove/Sets.lean` (a drill grades its folder in both packages; a drill's pass reads "one variant passing is the drill's rule; nothing in a drill is self-checked", finding 7); `Prove/Cmd/Hint.lean` (rep hints from the reps folder's `HINTS.md`; "part of a mastery drill"); `Prove/Verdict.lean` (`hints: ./prove hint rep-NN` under a failed rep). About +45 engine lines; the engine was already above the 17,000-line ceiling (19,542 before this round), so the engine owner's consolidation note stands. Selftest rows 321 (a rep by ID, at its lesson's policy), 322 (`hint rep-01`), 323 (`--drill 2` with `software/` in core and `math/` under `math/`); `tools/ARCHITECTURE.md` and `tools/selftest/README.md` updated. CI: `scripts/ci/gate-attacks.mjs` runs `[math/]solutions/drills/mastery/D<n>/<variant>[/twin]` (cheats and accepts where `check.toml` has `mutation`, mutants too where it has not) and every rep's `cheats/` and `accepts/` (finding 15); `.github/workflows/proofs.yml` runs `./prove check math/drills/reps --reference` and `./prove check math/drills/mastery --reference` in the math job (the core job reaches the core drills through `check --all`).

**Site (open-drills-site-requests §1).** `buildDrills` merges `math/drills/reps/` and `math/drills/mastery/D<n>/`; `partsMinutes` treats a math variant under `math/` as the alternative of the core `software/` (test in `site/test/mastery.test.mjs`); `readmeOrder` finds a part written with its full path. The build lints each rep's four hint levels and fails on a hint that names a protected solution that does not exist (finding 22's "add a check"). The stale assertion of `site/test/dist.test.mjs` ("Drills … in preparation" on the mastery-math path page, false since the drills page is built) now accepts the link to the drills page.

**Findings fixed** (numbers in the order of the review's list):

| # | Finding | What changed |
|---|---|---|
| 2, 22 | rep-09 hints describe the dropped knockout design | four new hints for `SquareCuts`: the height drops; `termination_by h`, goal `w % h < h` with an unnamed `¬h = 0`; `decreasing_by exact Nat.mod_lt _ (by omega)`; `SquareCuts.lean`. Every hint-4 path checked to exist |
| 3, 32 | rep-05: GAP comment backwards; passes with no `←`; forward `at` accepted | comment fixed; `tag_from_cost` now concludes `fits (2 * (cost + margin))` from `ht : fits (2 * price)`, so no forward rewrite of the goal applies; `tactics_deny_by_name = { tag_from_cost = ["rw-at"], stock_left = ["rw"] }`. Cheats C1 (`rw [hp] at ht`) and C2 (`rw [hl, hs]`) refused ("is not allowed in this exercise"); A1 (`rw [hp.symm]`) passes; plain `rw [hp]` fails ("rewrite no occurrence") |
| 5 | rep-09 README: the hypothesis has no name | one sentence: prove `0 < h` with `by omega`; `if hz : h = 0` comes in 21-01 on the software branch |
| 6 | D1-math and twin: "three sets", "six supplied sets" | "two sets and a family", "four supplied sets", in both |
| 8 | D1-math-twin harder than the primary (products of unknowns) | the twin imports `Mathlib.Tactic.Linarith` too (starter, reference, mutants, `imports`); README says `nlinarith` handles the products; accepted variant A1 proves `productFree_upper` by `nlinarith` and passes |
| 9 | reps 9 and 15 do not fit ten minutes | both `minutes: 15`; rep 15's README names `exact_mod_cast`, `abs_of_pos`, `div_lt_iff₀` (on the goal and on `hN`) and `nlinarith`; `drills/README.md` says "ten minutes for most and fifteen for two" |
| 10 | rep-03 witness triggers the unused-variable linter | `next_desk_witness : ∃ m : Nat, 0 < m + 1`; no warning on the starter or the reference |
| 11 | cross-references | (a) hints are in `drills/reps/HINTS.md` (`math/drills/reps/HINTS.md` for 13 to 15); (b) rep 17 cites 40-02 only; (c) rep 16 marks 23-03 as the next lesson; (d) D1-software: `P` is decidable for each concrete body, the whole `∀` is not |
| 12 | software `spec` guarded by `length < 4` passes | `"List"` removed from the four vocabularies (D1: constructors only; D2: `List.nil`, `List.cons`, `List.Mem`, `List.instMembership`), so `List.length` is refused; inputs: D1 a 15- and a 19-digit body, D1 twin a 13-digit body, D2 and twin a list of six; hand mutants M7 (D1, twin: reads only the first ten digits) and M10 (D2, twin: compares only while at most three stamps follow); cheats C9 (D1, twin) and C8 (D2, twin) record the guarded statement |
| 16 | D1: `==` refused in `luhnSum` | `BEq.beq`, `instBEqOfDecidableEq`, `instBEqNat` in both D1 vocabularies; README lists `==`; accepted variant A2 (a position helper with `i % 2 == 1`) passes |
| 17 | D1: a statement excused at the empty body passes | hand mutant M8 (5 for `[]`) in D1 and twin; cheat C10 records it |
| 18 | rep-08: `exact rfl` passes | `tactics_deny` also lists `exact`, `apply`, `refine`, `trivial`, `assumption`, `contradiction`, `exact_mod_cast`, `norm_cast`, `nofun`, `rw`, `constructor`, `bv_decide`; README says so; cheat C1 (`exact rfl`) refused |
| 19 | D2-math: `hL : 0 ≤ L` in `lip_comp` follows from `hg` | dropped from the statement (starter, reference, mutants, README); the reference derives it with `nonneg_of_lip L g hg 0 1 (by norm_num)`; mutant M2 now adds `0 < L`, a statement change the lock refuses |
| 20 | D2-software maintainer note says M1 to M7 | "M1 to M10" in both notes, with M9 (membership) and M10 in the kill map |
| 23 | rep-17 does not drill dependent data | rebuilt as `SeatRows.lean`: a row is a `Fin (n + 1)`; `ahead_exists` and `behind_has_ahead` split on `r.val` and need `hr : r.val = k + 1` with `r.isLt` to bound `k`; plain `cases r.val` fails ("omega could not prove the goal", run on the pin); accepted variant A1 takes the row apart (`cases r with | mk v hv`, then `cases v`); hints rewritten |
| 24 | D2-math twin drops the ε–δ skill | new locked theorem `steady_uniform`: for every `ε ≥ 0` one window `δ` serves every starting term (δ = `(ε / (|K| + 1)).toNat + 1`), with hidden witness `steady_uniform_witness`; README "twelve theorems" |
| 25 | D2-math: two refuted objects | `not_lip_abs_half : ¬ Lip (1 / 2) (fun x => |x|)` and `not_steady_flip_one : ¬ Steady 1 flip`, in `locked` and `kills`, starters, references and mutants |
| 28 | lesson pointers in drill READMEs | removed from the persona notes and the variant READMEs (08-04, 11-04, 42-02, 10-02, 30-03, 31-02, 33-04); kept: "lesson 30-01" where it says how to install Mathlib |
| 29 | math variants write no statement | D1 README: "a definition (and, in the software variant, the statement a function must meet)" |
| 30 | retake and timing rules differ from §5.2 | primary first, twin as the retake after a day, the primary again after a week when both fail; "stop after two hours, record how far you got", as CP4 says |
| 31 | namespace vocabulary entries | software: `List` narrowed (above); each README now says that `Bool`, `Nat`, `Set`, `Real`, `Int` also let in the names under them |
| 33 | rep-12 README | quotes "goal met: error omega-failed free g"; names `chapters/11-stuck/CONCEPTS.md`, the section under 11-03 |
| 34 | reps declare no `banned` | `banned = "gate"` in all eighteen (the engine already judged reps as gate items through `ItemId.isGate`) |
| 36 | ten reps lack the paper framing | one "On paper" sentence each |
| 37 | math variants print no math remediation | hidden witnesses tagged with the lesson each exercises: 32-01, 32-02, 34-03 (D1-math and twin), 31-05, 35-02 (D2-math and twin) |

**Findings filed, not fixed here** (`DECISIONS/open-drills-integrator-requests.md`): 4 (rep 18 waits for the 43-03 construct row, `open-43-construct-rows.md`, an integrator change to chapter 43 that its own fixer owns; until then `drills/README.md` leaves rep 18 out of its table and says why, and its README opens "Not open yet"); 27 (no lesson links to a rep: request §1, a PRACTICE line or a generated link); 35 (AUTHORING §6 and §7.3 do not describe `math/drills/`, the tiers `rep` and `drill`, or the parts' `lesson:` key: request §2; the key is kept, as the CP4 variants carry it, and is documented there as informational).

**Findings rejected, with reasons.**

- 26 (D2-software's order "handed over" by gate 43's twin). The extended novelty search (case-insensitive, every chapter, checkpoint and capstone file in both packages, protected mirrors excluded) for `lexicograph`, `clock time`, `(hour, minute`, `day, hour`, `timestamp`, `Stamp`: the only lexicographic order on time tuples is `Before` in `chapters/43-macros/gate/twin/Before.lean`, a Prop on `Nat × Nat` (hour, minute) supplied to a learner who retakes gate 43; `capstones/essentials` has `toClock` (no order); chapter 09's CONCEPTS mentions the lexicographic order on `ℕ × ℕ` in one sentence. A learner on the primary gate 43 never sees `Before`. D2 asks for a Boolean three-level order written from prose, six laws, a statement graded by mutation and an induction through the order's API; a lexicographic order is a pattern the drill is meant to exercise on an unseen domain (CURRICULUM §4.13 asks for an unseen domain, which backup snapshots and departure boards are: no course file names them), not a shape no lesson has shown. Rebuilding D2-software and its twin on another order would discard a verified variant for a retake-path overlap.
- 33, last part (ship rep 12's starter without `Garage`). Kept: the hidden check pins the learner's `free` by `rfl` against the teammate's structure, the skill (what to keep) is exercised on `free`, the lemmas and the imports, and copying a structure by hand costs minutes of a ten-minute rep without practising the judgement.
- 28, library names. The D2-math and twin "Imports" paragraphs still name library lemmas (`abs_mul`, `abs_add_le`, `push_cast`, `Int.self_le_toNat`): the drill rules allow the library's documentation, and these name what a restricted import provides, not a chapter.

**Verification on the repository's engine** (after the last change):

| Command | Verdict |
|---|---|
| `./prove check rep-NN --reference`, all eighteen | reps 1 to 11 and 13 to 17: "goal met: pass, checked by the kernel against the locked statement (… tactics within the NN-LL policy)" with the rep's own lesson (rep 11: "constructs within the 11-03 policy"); rep 12: "goal met: error omega-failed free g"; rep 18: "goal not met: expected pass, got 1 failed check", `policy: \`macro "in_range" …\` is not part of the course yet` (filed, above) |
| `./prove check rep-NN`, all eighteen | all eighteen "starter state: as shipped, as expected (sorry); fill the GAP regions next" (rep 12: "(sorry free)") |
| `./prove check --drill 1 --reference`, `--twin`; `--drill 2 --reference`, `--twin` | each "0 in starter state, 2 passed, 0 not met" and "D<n>: passed (software, math; one variant passing is the drill's rule; nothing in a drill is self-checked)"; each variant on its own (`./prove check D1-math --reference` and the other seven) "goal met: pass … tactics within the drills policy" |
| `./prove check --drill 1`, `./prove check --drill 2` | "2 in starter state, 0 passed, 0 not met" and "D<n>: not passed yet: one of software, math must pass (software in its starter state; math in its starter state)", with and without `--twin` |
| `./prove check math/drills/mastery/D1` | "2 in starter state, 0 passed, 0 not met" and the D1 verdict (it printed "math is missing from math/drills/mastery/D1" before) |
| `./prove hint rep-04 2`; `./prove hint D1-software 1` | "rep-04 hint 2 of 4" and its text; "usage: D1-software is part of a mastery drill, which has no hints on purpose …" |
| `./prove dev vacuity D1-math` (and the other seven variants), after the theorem changes | 52 probes, each "caught" or "not applicable", as in the build entry (always true, always false, every `extra` reading; for the software variants, `spec` always true by check 17, mentions or inlines the implementation by check 11) |
| `node scripts/ci/gate-attacks.mjs --only D`, `--only rep` | "60 attacks run, 4 accepted variants run, 0 failed" (D1 and D2, both packages: the software cheats C1 to C10 and C1 to C8, the math mutants M1 to M6, accepts A1, A2) and "3 attacks run, 2 accepted variants run, 0 failed" (reps 5, 8, 17) |
| `./prove dev selftest` rows 214, 215, 216, 300, 301, 321, 322, 323 | "8 rows; 0 failing" |
| `./prove dev gen --check` | exit 0, every generated file "up to date" |
| `node site/build.mjs` | "lint: 0 errors, 53 warnings"; `/learn/prove-it/drills/` lists rep-01 to rep-18 and D1, D2 with software and math variants and their twins, each drill "2 h, one variant" |
| `node --test site/test/*.test.mjs` | 84 of 89 pass, 4 skipped; one failure outside the drills, "build: … old URLs go to built chapters" ("50 redirects to built pages, 0 to the map", from the Mastery chapters now being built) |
| prose lint of the 136 Markdown files of the drills (`.prove-out/scratch/drills-fix/bin/lintdocs.mjs`) | "0 errors, 0 warnings" |

### Drills fixer: mastery criteria in learner words, when to take the drills · 2026-12-09 · not yet committed (base 9f320889)

Accepted finding (merges the drills half of mastery-math's CP4/drills finding): the D1 README sent a learner to "item 4 of the course's mastery criteria (AUTHORING §5.3)", a maintainer document, and nothing said that the drills test fluency under the clock rather than chapters 40 to 45, or that they can be taken before the Mastery capstones although the drills step sits last on both Mastery paths.

| Where | Change |
|---|---|
| `drills/README.md`, "Mastery drills" | a drill tests fluency, not a chapter: spine and branch skills on an unseen problem under a two-hour clock; from the Mastery chapters only the 42-02 habit (a definition's laws as lemmas, used by name); take the drills any time after CP4, without waiting for the capstones; two drills passed are one of the four things the mastery page (`/learn/prove-it/mastery/`) asks for, beside every gate, the checkpoints and two capstones |
| `drills/mastery/D1/README.md` | the same in the opening paragraph; "What passing means" names the four items in learner words and points to the mastery page instead of AUTHORING §5.3 |
| `drills/mastery/D2/README.md` | opening: fluency under the clock, not the Mastery chapters, any time after CP4; "What passing means" points to D1's README and the mastery page |

Not changed: the variants' `lesson:` keys (42-02 software, 32-02 and 35-02 math) and the `covers` lists, which name the drills policy and remediation, and the position of the drills step in `site/paths.json` (the README now says it does not wait for the capstones). Making a drill require Mastery-chapter skills is rejected as a scope change (CURRICULUM §4.13 does not ask for it). The variant READMEs still name "the constructs of AUTHORING §7.9" for the banned-construct list, as CP4's README does; outside this finding.

**Verification** (after the change):

| Command | Verdict |
|---|---|
| `./prove check --drill 1`, `./prove check --drill 2` | each "2 in starter state, 0 passed, 0 not met" and "D<n>: not passed yet: one of software, math must pass (software in its starter state; math in its starter state)" |
| `./prove dev gen --check` | exit 0, every generated file "up to date" |
| `node site/build.mjs` | "built 248 pages", "lint: 0 errors, 67 warnings" (none in a drills file); `/learn/prove-it/drills/` shows the new paragraphs |
| `node --test site/test/mastery.test.mjs site/test/mastery-review.test.mjs` | 20 pass, 0 fail |
| prose lint of the 136 Markdown files of the drills (`.prove-out/scratch/drills-fix/bin/lintdocs.mjs`) | "0 errors, 0 warnings" |

### Drills content fixer: nested absolute values in D2-math · 2026-12-09 · not yet committed (base 627a1576)

- Finding (minor, accepted): nested absolute values do not parse as the Infoview prints them (`||x| - |y||`), because `||` is a token; `show | |x| - |y| | ≤ …` fails with unrelated errors.
- Change: `math/drills/mastery/D2/math/README.md`, after "Readings": a paragraph that explains, from first principles, why `||` stops the parser (two bars are one symbol, the `Bool` "or"), why spacing the bars fails too (the bar must touch what it encloses), and that `|(|x| - |y|)|` is the form to write.
- [x] Walked in the math package (`.prove-out/scratch/fix-drills-cp2-pe/Abs.lean`, one elaboration): `|(|x| - |y|)| ≤ 1 * |x - y|` proves with `abs_abs_sub_abs_le_abs_sub`; `show ||x| - |y|| ≤ …` gives "unexpected token '||'; expected term"; `show | |x| - |y| | ≤ …` gives "expected no space before" and then "failed to synthesize … AddGroup Prop". The README quotes those messages.
- Not done here: the same sentence in 35-02 (where `|x|` is introduced) belongs to the chapter 35 owner.
