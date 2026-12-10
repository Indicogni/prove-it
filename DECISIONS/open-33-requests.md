<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-33 Requests and design decisions for chapter 33 (Number theory)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: §1, **blocking**, escalated by the chapter 33 fixer, round 1, 2026-12-02, and marked a **release blocker** in round 2; engine owner: §3, §7, §8; owner or integrator: §4 to §6 are recorded design decisions, open to review). Recorded 2026-12-01 by the chapter 33 lead. Each section says what the chapter does meanwhile. §1 blocks the definition of done (§16.2) until it lands (§2 landed 2026-12-02).

## 1. Integrator: construct rows

**Evidence.** `generated/schedule.constructs.json` has no row for `^` (`«term_^_»`), and none for the Mathlib names the chapter teaches; check 12 refuses both in learner lines (`tools/ARCHITECTURE.md` §8, "Branch and Mastery items and check 12"; `DECISIONS/open-engine-branches.md` §2 and §3). Learner proofs in 33-04, 33-05 and Gate 33 part B write `^` (for example `have hsq : a ^ 2 % 4 = (a % 4) ^ 2 % 4 := Nat.pow_mod a 2 4`).

**What the chapter does now.** Every exercise, the review, the AI items and the gate set `search = true` (allowed on math paths from 30-03, AUTHORING §3.7 rule 6), so Mathlib names pass check 12. Statements that use `^` are supplied text outside the GAPs, which check 12 does not police. Lesson prose writes Mathlib names as code spans with a `#check` card from `demos/` until rows exist; then it switches to `{{name …}}`.

**Request.**

| Row | Lesson | Note |
|---|---|---|
| `^` (`«term_^_»`) | 30-01 on the math paths (or the first math lesson that writes a power) | as `open-engine-branches.md` §2 asks; 33 needs it from 33-04 on |
| `Nat.Prime`, `Nat.minFac`, `Nat.dvd_of_mod_eq_zero`, `Nat.mul_div_cancel'`, `Nat.div_add_mod` | 33-01 | library constants (do not count toward the six); cards in `demos/PrimeCards.lean`, `demos/FloorDivision.lean` |
| `Nat.gcdA`, `Nat.gcdB`, `Nat.gcd_eq_gcd_ab`, `Nat.Coprime`, `Nat.mod_lt` | 33-02 | cards in `demos/BezoutCards.lean`, `demos/EuclidComputes.lean` |
| `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right` | 33-02, `paths: ["math-express"]` | introduced at 09-01 on the other paths, as `termination_by` is (`also_introduced_in`) |
| `Nat.minFac_prime`, `Nat.minFac_dvd`, `Nat.minFac_le`, `Nat.dvd_one`, `Nat.Prime.ne_one`, `List.prod`, `List.dvd_prod`, `List.prod_ne_zero`, `Nat.dvd_add_right`, `Nat.not_prime_zero` | 33-03 | cards in `demos/PrimeCards.lean`; `List.prod_ne_zero` and `Nat.not_prime_zero` in `demos/EuclidListCards.lean` (33-03 builder, 2026-12-02) |
| `Nat.pow_mod`, `ZMod.natCast_eq_natCast_iff'` | 33-04 | cards in `demos/ZModBasics.lean`; `Nat.mod_lt` is also shown in 33-04 (card in `demos/IntervalCasesBounds.lean`); `ZMod.commRing`, `ZMod.card` are cited in a `:::from-math` fold only (cards in `demos/ZModIsARing.lean`, 33-04 builder, 2026-12-02) |
| `Fact`, `ZMod.pow_card_sub_one_eq_one`, `ZMod.pow_card`, `Nat.ModEq`, `Nat.modEq_and_modEq_iff_modEq_mul` | 33-05 | cards in `demos/FermatCards.lean`; the last two for the Stretch |

**33-04 (lesson builder, 2026-12-02): the `^` refusal, measured.** Every 33-04 reference avoids `^` in learner lines: the power fact is stated by Lean, `have hp := Nat.pow_mod n 2 3`, and the Mixed item's induction witness is written `c + k * k + k + 1`. The residue route of the Core is refused today. On a scratch copy, `33-04-ex2` with the helper `theorem pow_four_zmod_five : ∀ x : ZMod 5, x ^ 4 = 0 ∨ x ^ 4 = 1 := by decide` and `have h0 := ZMod.natCast_eq_natCast_iff' (n ^ 4) 0 5` in the proof → `./prove --root <copy> check 33-04-ex2`: "policy: `x ^ 4` is not part of the course yet, so it cannot be used here (construct `^`) (line 14, FourthPowers.pow_four_zmod_five)", and the same for `n ^ 4` on lines 21 and 22. The 33-04-ex2 README says so and points to the remainder split. **Restore line for 33-04:** once `^` has its row, drop the sentence "but its lines have to write `^`, and the course's policy does not accept `^` in your own lines yet" from `exercises/04-ex2-fourth-powers-mod-five/README.md` (and the matching sentences in the READMEs of `04-ex1-squares-mod-three` and `mx-three-divides-a-cubic`, and in the two `EXPLAIN.md` files that mention it), rerun the residue route above on a scratch copy and expect "goal met: pass".

**33-05 (lesson builder, 2026-12-02): the `^` refusal, measured, and more names.** The brief's Core and Stretch designs state Fermat's exponent (and, in the Stretch, `rsa_mod_prime`) as helpers. On a scratch copy, `33-05-ex2` with the helper `theorem fermat_exp {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) : m ^ (k * (p - 1) + 1) = m` → `./prove --root <copy> check 33-05-ex2`: "policy: `m ^ (k * (p - 1) + 1)` is not part of the course yet, so it cannot be used here (construct `^`) (line 15, RsaModPrime.fermat_exp)"; the Stretch's helpers fail the same way. The references therefore prove Fermat's exponent inline (`rw [← pow_mul, hed]`, then `by_cases hm : m = 0` and the rewrites of `examples/FermatExponent.lean`; the Stretch repeats them modulo 59 and 509 with `have hed : 5 * 5893 = 508 * (59 - 1) + 1 := by norm_num`), and the two READMEs say that a helper would have to write `^`. Further 33-05 names, cards in `demos/ToyKeyCards.lean`: `pow_succ`, `pow_mul`, `pow_mul'`, `zero_pow`, `one_pow`, `one_mul`, `ZMod.natCast_eq_natCast_iff`, `ZMod.pow_totient`, `Nat.totient` (add to the 33-05 row above). **Restore line for 33-05:** once `^` has its row, move Fermat's exponent into the `helpers` region of both references (the brief's design: `exact pow_mul_sub_one_add_one m k`; the Stretch with `rsa_mod_prime` as a second helper), replace the paragraph on `^` in `exercises/05-ex2-rsa-modulo-a-prime/README.md` and `exercises/05-ex3-the-toy-key-works/README.md` by "State Fermat's exponent as a helper in the `helpers` region", rerun `./prove check 33-05-ex2 --reference` and `33-05-ex3 --reference`, expect "goal met: pass".

**Restore step once the rows land.** Rerun `./prove check math/chapters/33-number-theory --reference`; write `{{name …}}` for the names above in the lessons; keep `search = true` only on the items where finding a lemma is part of the task (the gate, 33-03-ex2, 33-ai1); append "Chapter applied" here and a line to `AUDIT-LOG/33.md`.

**Gate builder, 2026-12-02.** Check 12 refused `^` in the gate's planned `helpers` lemma (`a ^ 2` "is not part of the course yet … (construct `^`)"). Gate part B and twin part B now supply the square steps (`sq_mod_four`, `sq_mod_eight`) as locked statements with proof GAPs; the READMEs and 33-ai2 step 5 say that `^` is refused in learner lines. Evidence and restore lines: `DECISIONS/open-33-gate-requests.md` §1.

## 2. Integrator: misconception placements

**Evidence.** `site/lib/lint.mjs` (the commit check near line 570) refuses `misc=M<n>` in a lesson that is not among that misconception's placements.

**Request.** One change to `site/misconceptions/` and `math/chapters/33-number-theory/chapter.json` together:

- M41 ("recursion that I can see ends will be accepted") and M93 ("a definition Lean accepted computes under `rfl` and `decide`") at 33-02, note "revisit". On math-express, which skips chapter 09, 33-02 is their first lesson, so 33-02 carries a COMMIT distractor and a callout for each (`demos/EuclidNeedsMeasure.lean`, `demos/EuclidComputes.lean`).
- M18 (quantifier order) at 33-03, note "revisit" (the COMMIT on which statement says "infinitely many primes"). 33-03 builder, 2026-12-02: commit a choice y carries `misc=M18` and a `:::misconception M18` callout follows reveal a; `node site/build.mjs` reports the expected error at line 37 until the placement lands.
- M2 ("a test suite that passes is almost a proof") at 33-05, note "revisit" (the toy key's `#guard` over 2000 messages next to the theorem).
- Add `"note": "revisit"` to the 33-01 placements of M1, M45 and M67: CURRICULUM marks all three as revisits, and every path meets them earlier (00-04, 10-02, 01-00 or 01-02).

**What the chapter does now.** Local tags in `chapter.json` (`local_tags`) cover the chapter's own beliefs. Until the placements land, the 33-02, 33-03 and 33-05 builders write the M-tagged distractors anyway and record the lint error against this section.

**33-05 (lesson builder, 2026-12-02).** M2 is not placed at 33-05, so commit b's fourth choice ("Only if it happens to be among the messages the key was tested on") carries `misc=rsa-needs-coprime`, as the brief's fallback says, and the site lint stays clean. The lesson's `:::misconception M2` callout (after the toy key's `#guard`) is accepted today as a revisit of M2's earlier placements. **Restore line:** once `{ "lesson": "33-05", "note": "revisit" }` is in `site/misconceptions/M2.json` and `chapter.json`, change that choice to `misc=M2` in `lessons/05-fermats-little-theorem-and-a-toy.md`.

## 3. Engine owner: a message kind for `interval_cases`

**Evidence.** `demos/IntervalCasesBounds.lean`: `interval_cases n` with no bound prints "interval_cases failed: could not find upper bound on n". `generated/lean-kinds.json` has no kind with that prefix, so `expect = "error"` is refused ("`error` needs a message kind").

**What the chapter does now.** The message is pinned by `#guard_msgs` and the demo expects `sorry IntervalCasesBounds.mod_four_cases`; 33-04's `:::read-the-error` uses `demos/SquaresDecideNat.lean` (kind `failed-to-synthesize`) instead.

**Request.** A probe and kind `interval-cases-failed` (prefix "interval_cases failed"), in the math package's kinds. Then 33-04 may show the bound error as a second read-the-error.

## 4. Design: the gate's import list

CURRICULUM fixes Gate 33's imports as `Mathlib.Data.Nat.Prime.Basic` and `Mathlib.Data.Nat.Factorial.Basic`. Under exactly those two, `interval_cases`, `norm_num`, `ring` and `linarith` are unknown tactics (scratch elaboration on the pin, 2026-12-01), so part B (squares mod 4) could not use 33-04's tactic. The chapter adds `Mathlib.Tactic.IntervalCases` (which brings `norm_num`). Absence still holds with it: `Nat.exists_infinite_primes`, `Nat.not_bddAbove_setOfPred_prime`, `Nat.infinite_setOfPred_prime` and `Nat.infinite_setOf_prime` are unknown constants there (same scratch run, which also added the two list modules of §5). The gate's `check.toml` asserts absence for all five names below, so CI rechecks this on every run.

`forbid_constants = ["Nat.exists_infinite_primes", "Nat.not_bddAbove_setOfPred_prime", "Nat.not_bddAbove_setOf_prime", "Nat.infinite_setOfPred_prime", "Nat.infinite_setOf_prime"]`: every declaration of `Mathlib/Data/Nat/Prime/Infinite.lean` and its deprecated aliases, plus the `Set.Infinite` form. `demos/InfinitudeInMathlib.lean` pins the deprecated alias, which is why the course forbids by absence and not by name.

## 5. Design: which infinitude statement goes where

The gate-leak rule (BUILDER-NOTES, "Gate and hidden fragment") forbids proving a gate statement in a lesson, example, demo or exercise solution. CURRICULUM puts an infinitude proof both in 33-03 and in Gate 33. The chapter splits the statements:

| Where | Statement | Construction |
|---|---|---|
| 33-03 REASON (worked) | `∀ m ≠ 0, ∃ p, Nat.Prime p ∧ ¬ p ∣ m` (no number is divisible by every prime) | `Nat.minFac (m + 1)` |
| 33-03 Warm-up | the same, with `p ≤ m + 1` added | `Nat.minFac_le` |
| 33-03 Core | Euclid's own form: a list of primes leaves out a prime | `Nat.minFac (ps.prod + 1)`; imports `Mathlib.Data.Nat.Prime.Basic`, `Mathlib.Algebra.BigOperators.Group.List.Lemmas`, `Mathlib.Algebra.BigOperators.Ring.List` (`List.dvd_prod`, `List.prod_ne_zero`; absence verified) |
| 33-ai1 | `¬ ∀ p, Nat.Prime p → p ∣ m` for `m ≠ 0` | the assistant cites the forbidden theorem |
| Gate 33 part A | `∀ n, ∃ p, n < p ∧ Nat.Prime p` | `Nat.factorial n + 1` (transfer: `Nat.dvd_factorial`) |
| Twin part A | `∀ n, ∃ p, Nat.Prime p ∧ n < p ∧ p ≤ Nat.factorial n + 1` | the same, with `Nat.minFac_le` |

## 6. Design: items CURRICULUM leaves open

- **Review.** CURRICULUM lists no review for 33; §16.2 requires one. The chapter's review (33-05 material): a teammate proves the toy key's facts (`Nat.Prime 59`, `Nat.Prime 509`, `Nat.Coprime 5 29464`) with `native_decide` because `decide` hit the recursion limit (`demos/DecideLimits.lean`). Flaw class `native_decide` (§7.11); fix by `norm_num`.
- **33-ai1 mechanics.** Under forbid by absence the assistant's citation cannot compile inside the item. The fixture `output/Proof.lean.txt` is the assistant's whole file (one extra `import Mathlib.Data.Nat.Prime.Infinite` line). The learner sees the clean axiom list with `./prove ai-check` on the fixture, then copies the file over the item and runs `./prove check 33-ai1`: the forbidden-constant check reports the import and the walk ("`…` uses `Nat.exists_infinite_primes`, which this exercise forbids"), as selftest row 247 shows. `revealed_by = "policy"` stays as CURRICULUM has it.
- **33-ai2 bound.** `decide` proves the fifth-power claim below 100 and fails below 1000 (`demos/DecideBounded.lean`). The assistant's message claims "checked to 1000" (a `#guard`), its proof covers `n < 100`, and its claim is every `n`; the folder name stays `2-checked-to-1000`.
- **New figures.** I105b (powers on a prime clock) and I3301 (the toy key on two clocks), both in 33-05, registered in `figures/figures.json` and `chapter.json`.

## Chapter applied (chapter 33 integrator, 2026-12-02)

- **§2 applied.** `site/misconceptions/M41.json` and `M93.json` gained `{ "lesson": "33-02", "note": "revisit" }`, `M18.json` `{ "lesson": "33-03", "note": "revisit" }`, `M2.json` `{ "lesson": "33-05", "note": "revisit" }`; the 33-01 placements of M1, M45 and M67 now carry `"note": "revisit"`. `chapter.json` lists the same placements with the same notes. The 33-05 restore line ran: commit b choice w is `misc=M2`. `node site/build.mjs` reports no chapter 33 error or warning.
- **§1 not applied.** The `^` row and the Mathlib name rows belong in `generated/schedule.constructs.json` and the engine registry (`tools/registry/math/`), which this chapter's integrator does not own. Every item still passes with `search = true` and supplied `^` statements (`./prove check math/chapters/33-number-theory --reference`: "0 in starter state, 56 passed, 16 as expected, 0 not met"). Still blocking for §16.2 ("library constants in prose use `{{name …}}`").

## Fixer round 1 (chapter 33 fixer, 2026-12-02): §1 escalated as blocking, and what the learner sees meanwhile

**Escalation.** §1 (the `^` row, `«term_^_»`, and the Mathlib name rows) is **blocking** for §16.2. The review found that the workaround leaked into learner text: seven READMEs and two gate READMEs told learners that "the course's policy does not accept `^`", and lesson 33-04 showed a `have hp : n ^ 2 % 10 = … := Nat.pow_mod n 2 10` line that the grader refuses when a learner copies it. The row is global schedule data; this chapter cannot add it.

**What the chapter does now (no learner text mentions the refusal).**

| Where | Now |
|---|---|
| `examples/LastDigitSquares.lean`, lesson 33-04 | `have hp := Nat.pow_mod n 2 10 -- @at s2 -- @safe`; the lesson shows hp's type with `:::state …LastDigitSquares@s2 after` |
| `exercises/04-ex2-fourth-powers-mod-five` | a supplied locked statement `pow_four_zmod_five : ∀ x : ZMod 5, x ^ 4 = 0 ∨ x ^ 4 = 1` with proof GAP `g1` (`decide`); the residue route passes with `^`-free learner lines (`rcases pow_four_zmod_five n with h \| h`, then `(ZMod.natCast_eq_natCast_iff' _ 0 5).mp (by push_cast; exact h)`), verified on a scratch copy: "goal met: pass … tactics within the 33-04 policy". The README offers both routes |
| `exercises/05-ex2-rsa-modulo-a-prime` | Fermat's exponent `pow_mul_sub_one_add_one` is a supplied locked statement with proof GAP `g1`; `rsa_mod_prime` is GAP `g2` and calls it |
| `exercises/05-ex3-the-toy-key-works` | `rsa_mod_prime` is a supplied locked statement with proof GAP `g1` (written once, called twice) and a supplied witness `rsa_mod_prime_witness`; `toy_rsa_correct` is GAP `g2` |
| `exercises/mx-three-divides-a-cubic`, `04-ex1`, gate, twin, 33-ai2 | the READMEs say only that a `have h := …` with no type lets Lean state a power fact, or that the square steps are stated for you |

**Restore lines once the `^` row lands** (replace the 33-04 and 33-05 restore lines above, which name README sentences that no longer exist):

- Lesson 33-04 and `examples/LastDigitSquares.lean`: optionally write the type again, `have hp : n ^ 2 % 10 = (n % 10) ^ 2 % 10 := Nat.pow_mod n 2 10`, and drop the `:::state …@s2` paragraph; rerun `./prove dev facts --only 33`.
- 33-04-ex2, 33-05-ex2, 33-05-ex3: keep the supplied statements (they are good stage III scaffolding) or move them into `helpers` as learner-stated lemmas; either way rerun `--reference` and expect "goal met: pass".
- Gate and twin READMEs: may add "you may state helpers that use `^`".
- Then the "Restore step once the rows land" above for the Mathlib names.

**§4 (fixer round 1).** Lesson 33-03 and 33-ai1 now say that each item names its own import list (the gate adds `Mathlib.Tactic.IntervalCases`; 33-ai1 uses one module). CURRICULUM's two-module wording for Gate 33 is left to the integrator.

## Fixer round 2 (chapter 33 fixer, 2026-12-02): §1 is a release blocker; the learner is told, in one plain sentence

**Escalation.** §1 is a **release blocker** in its round-2 form: a learner meets the refusal on the route the lessons teach. Round 1 removed every learner-facing warning, so the READMEs held only workarounds with no reason ("no type after `hp`", "Lean fills in the number", "prove Fermat's exponent in place"). A learner who copies the lesson's own cast-lemma line, or writes the natural `have` with a type, gets the refusal in a chapter about powers with nothing on the page to explain it. Measured on a scratch copy (`.prove-out/scratch/33-fix2/course`), 33-04-ex2 with `have h2 := ZMod.natCast_eq_natCast_iff' (n ^ 4) 0 5`:

```text
policy: `n ^ 4` is not part of the course yet, so it cannot be used here (construct `^`) (line 28, FourthPowers.pow_four_mod_five)
```

and 33-05-ex2 with `have h3 : (m ^ e) ^ d = m ^ (e * d) := (pow_mul m e d).symm`:

```text
policy: `(m ^ e) ^ d` is not part of the course yet, so it cannot be used here (construct `^`) (line 34, RsaModPrime.rsa_mod_prime)
```

**What the chapter does now.** One plain sentence, with no path name and no DECISIONS reference, wherever a learner writes lines: "In this chapter the checker does not yet accept `^` in lines you type; the statements already contain every power you need. When you need a power fact, let Lean state it: `have hp := Nat.pow_mod …` with no type, then read it in the Infoview." It is in the READMEs of 04-ex1, 04-ex2, mx, 05-ex2, 05-ex3, the gate and twin "Tactic policy" paragraphs, 33-ai2 step 5, and lesson 33-04 and 33-05 PRACTICE. `examples/LastDigitResidues.lean` now writes the cast lemma with `_` (`have h7 := (ZMod.natCast_eq_natCast_iff' _ 7 10).mpr h`), so copying the model passes; the 04-ex2 README shows the accepted residue route as a code block and says why the typed form is refused. 33-05-ex3 says that a helper about powers has to write `^` and is refused for now, so Fermat's exponent is proved in place.

**Restore lines once the `^` row lands** (these replace the round-1 restore lines above):

| File | Now | Then |
|---|---|---|
| READMEs of `04-ex1`, `04-ex2`, `mx`, `05-ex2`, `05-ex3`; `gate/README.md` and `gate/twin/README.md` ("Tactic policy"); `ai/2-checked-to-1000/README.md` step 5; lessons 33-04 and 33-05 PRACTICE | the sentence "In this chapter the checker does not yet accept `^` in lines you type; …" | delete it (keep "let Lean state it" as a tip if wanted) |
| `exercises/04-ex2-fourth-powers-mod-five/README.md` | "Written the other way, … the line contains `^`, and the checker refuses it." | delete that sentence; keep the code block |
| `exercises/05-ex3-the-toy-key-works/README.md` | "Any helper about powers has to write `^` in its statement and is refused for now, so prove Fermat's exponent in place" | "You may state Fermat's exponent as a helper in the `helpers` region, or prove it in place" |
| `examples/LastDigitResidues.lean`, lesson 33-04 | the `_` form | keep it (it is the better model either way) |

Then rerun `./prove check math/chapters/33-number-theory --reference` and the scratch walks above, expecting "goal met: pass" for the typed forms.

## 7. Engine owner: refuse leftover search tactics in any final graded file

**Evidence.** An item with `search = true` that does not deny `exact?` passes with the search still in the file; the only trace is an information line. On a scratch copy, 33-05-ex2 with its last line replaced by `exact?`:

```text
math/chapters/33-number-theory/exercises/05-ex2-rsa-modulo-a-prime/RsaModPrime.lean:35:2: information: Try this:
goal met: pass, checked by the kernel against the locked statement  (no sorry; …; tactics within the 33-05 policy)
```

**What the chapter does now.** 33-02-ex2 and 33-03-ex2 (where finding a name is part of the task) now deny `exact?` and `apply?`, and their READMEs say: "Use `exact?` to find a name, then paste the line it suggests; a final file may not contain `exact?` or `apply?`." Verified: a leftover `exact?` there prints "policy: `exact?` is not allowed in this exercise". Items that still allow them in a final file: 05-ex1, 05-ex2, 05-ex3, 05-st, 02-st, the review, both AI items, the gate and the twin.

**Request.** Refuse `exact?`, `apply?`, `rw?`, `simp?` and `hint` in every final graded file, whatever `search` says (search is a way to find a name, not a proof step), with a message that says to paste the suggested line.

## 8. Engine owner: `constructs_deny` misses dot notation

**Evidence.** 33-01-ex1 denies `Dvd.dvd.mul_right` by name (fixer round 2). On a scratch copy, `exact Dvd.dvd.mul_right h c` prints both the item's reason and the course-wide one:

```text
policy: `Dvd.dvd.mul_right` is not allowed in this exercise: hand back a witness with its equation, as the model does (line 28, MultipleOfTen.dvd_mul_of_dvd')
policy: `Dvd.dvd.mul_right` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 28, MultipleOfTen.dvd_mul_of_dvd')
```

but `exact h.mul_right c`, the same constant written with dot notation, prints only the second line: the item's own reason is lost.

**What the chapter does now.** Nothing more; the course-wide refusal still blocks the route, and the README says that library facts like the lab's `Dvd.dvd.mul_left` are turned off.

**Request.** Match `constructs_deny` against the elaborated constants (as check 12 does), not only the written name, so `h.mul_right c` carries the item's reason too.

## Integrator, branch fixes (2026-12-02)

§1 resolved. `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). Rows landed at 33-01 (`Nat.Prime`, `Nat.minFac`, `Nat.dvd_of_mod_eq_zero`, `Nat.mod_eq_zero_of_dvd`, `Nat.mul_div_cancel'`, `Nat.div_add_mod`), 33-02 (`Nat.gcdA`, `Nat.gcdB`, `Nat.gcd_eq_gcd_ab`, `Nat.Coprime`, `Nat.dvd_one`; `Nat.gcd_dvd_left`/`right` as `also_introduced_in` on math-express and mastery-math; `Nat.mod_lt` already from 11-03), 33-03, 33-04 and 33-05 (the lists above, `Nat.dvd_add_right` already from 05-04). `search = true` is gone from every 33 item except the gate, its twin, 33-02-ex2 (its check.toml makes the search part of the skill), 33-03-ex2 and 33-ai1. The `^` sentences are gone from the 04-ex1, 04-ex2, 05-ex2, 05-ex3 and mx READMEs and from lessons 33-04 and 33-05; 33-05-ex2 and 33-05-ex3 now say to state Fermat's exponent as a helper (the references keep the inline proof, which still passes). `{{name …}}` at first mentions. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

- §7: resolved: `exact?`, `apply?`, `rw?`, `simp?` and `hint` left in a graded file are refused whatever `search` says ("replace `exact?` by the line it printed …").

## 9. Congruence rows at 33-04 (chapter 33 fixer, round 3, 2026-12-02): applied

**Evidence.** The mathematician reader found that `≡ [MOD n]` and `Nat.ModEq` appeared only in 33-05's `:::not-proved` paragraph and the Stretch, and that every congruence argument in the chapter went through `%`, `interval_cases` and `omega` with `n ^ 3` read as one unknown. The finding (accepted) asked for a 33-04 section on congruence and for its rows at 33-04.

**What changed.** Lesson 33-04 has a REASON section "Congruence: `≡` and `[MOD n]`" (cards in `demos/ModEqCards.lean`, route in `examples/CubeResidues.lean`). The schedule row of 33-04 (`generated/schedule.constructs.json`) gained `≡ [MOD n]`, `Nat.ModEq`, `Nat.ModEq.add`, `Nat.ModEq.mul`, `Nat.ModEq.pow`, `≡ [ZMOD n]`, `Int.ModEq`, `ZMod.natCast_eq_natCast_iff` and `ZMod.intCast_zmod_eq_zero_iff_dvd`; `Nat.ModEq` and `ZMod.natCast_eq_natCast_iff` left the 33-05 row. New registry entries in `tools/registry/constructs.math.json` with regions in `tools/registry/math/Constructs.lean`: `nat-modeq-notation` (kind `«term_≡_[MOD_]»`, counts), `int-modeq-notation` (kind `«term_≡_[ZMOD_]»`, does not count: the family counts once), `Nat.ModEq.add`, `Nat.ModEq.mul`, `Nat.ModEq.pow`, `Int.ModEq`, `ZMod.intCast_zmod_eq_zero_iff_dvd`. `./prove dev constructs` → "wrote generated/constructs.math.json"; `chapter.json` and the two lessons' front matter list the same items; `node scripts/ci/split-check.mjs` → "all data files agree". These are global files: the integrator and the engine owner should review the rows and entries; the chapter made the change because the accepted finding asked for it.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 done (kind `interval-cases-failed`), §7 done. §8 done (verified 2026-12-08 on a scratch copy): `exact h.mul_right c` in 33-01-ex1 now prints "`Dvd.dvd.mul_right` is not allowed in this exercise: hand back a witness with its equation, as the model does", the item's reason, before the course-wide line; `constructs_deny` reads the constant a written identifier resolved to, dot notation included. Since 2026-12-08 `constructs_deny_by_name` also reads the learner helpers a theorem cites, and `constructs_deny_types` denies by statement (open-35-type-based-deny).
