<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10 Integrator requests from the chapter 10 lead

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); chapter requests §4 and §9 (rerun) resolved 2026-12-01 by the chapter 10 fixer (round 3, below); no open chapter or integrator request; one engine request filed in `open-10-engine-requests.md` §7. §1 blocks the chapter's graded items until the rows land (definition of done, §16.2: every reference solution passes its policy); the rest is not blocking. Recorded 2026-12-01 by the chapter 10 lead. Evidence: a policy spike on a scratch copy, one throwaway item per lesson graded with `./prove --root <scratch> check 10-0L-ex1 --reference` against the current registries and `site/paths.json`. Site requests resolved 2026-12-01 by the site owner (7; a note under each).

## 1. Library constants chapter 10 introduces (rows for `generated/schedule.constructs.json`)

`chapters/10-automation/chapter.json` lists them as proposals (`node scripts/ci/split-check.mjs` reports 10-01, 10-02 and 10-05 as disagreeing until the rows land). Each has a pinned `#check` card in the demo named.

| Lesson | Constants | `#check` cards |
|---|---|---|
| 10-01 | `List.length_cons`, `List.length_nil`, `List.length_singleton`, `Nat.gcd`, `Nat.gcd_zero_left`, `Nat.gcd_zero_right`, `Nat.gcd_mul_right_right`, `Nat.dvd_mul_right` | `demos/SimpCards.lean` |
| 10-02 | `DecidableEq`, `DecidablePred`, `Nat.decEq` | `demos/DeciderCards.lean` |
| 10-05 | `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap` | `demos/SumAndPermCards.lean` |

**Evidence.** In the spike, `simp only [List.length_append]` inside a GAP at 10-01 fails: "`List.length_append` is not introduced in the course yet, so it cannot be used here"; the `sumTo` step at 10-05 fails the same way for `Nat.mul_add` and `Nat.add_mul`, and the insertion-sort Stretch for `List.Perm.swap`, `List.Perm.cons` and `List.Perm.trans`.

Chapter 07's `chapter.json` already proposes `List.append_nil`, `Nat.mul_one`, `Nat.one_mul`, `Nat.mul_add` and `Nat.add_mul` at 07-02 and `List.length_append` at 07-05 (both on every path through chapter 10), so chapter 10 does not propose them again. Chapter 10 depends on those rows: if 07 drops any of them, add it to the 10-01 row (list lemmas) or the 10-05 row (distributive laws). `demos/SimpCards.lean` and `demos/SumAndPermCards.lean` keep their `#check` pins as reminders.

## 2. Rows earlier chapters owe that chapter 10 depends on

The same spike refuses, inside GAPs at 10-05: the constants `Nat.zero` and `Nat.succ` (the alternatives of `induction n with | zero => … | succ k ih => …`), `List.nil` and `List.cons` (the same for lists), and the constructs `«term_≤_»` and `«term_<_»` (`by_cases h : x ≤ y`, `if t < 3`); at 10-01 a helper with the term `rfl` and with `+` (`«term_+_»`). These belong to chapters 01, 07 and 08 (`DECISIONS/open-03-plus-construct.md`, `open-03-integrator-requests.md` §1). Chapter 10's reference solutions need them; until they land, chapter 10 cannot meet the policy part of §16.2.

## 3. Figure IDs I1000 to I1009 reserved for chapter 10

Following chapter 03's block (I300 to I309), chapter 10 registers new concept figures in I1000 to I1009 so parallel builders do not clash. Registered now in `figures/figures.json` and `chapter.json`: I1000 (10-01, the simp set and `simp only`) and I1001 (10-02, a `Decidable` instance as a `Bool` with its evidence). `node scripts/ci/split-check.mjs`: no chapter 10 figure inconsistency.

## 4. A Mathlib live-link file for 10-02's `:::from-math` (AUTHORING §2.7)

The math package has no `.lake` on this machine, so the chapter cannot elaborate a Mathlib file. **Proposal:** `math/chapters/10-automation/live/PrimeByNormNum.lean` (namespace `PrimeByNormNum`, `import Mathlib`) with `example : ¬ Nat.Prime 221 := by norm_num` and `example : Nat.Prime 173 := by norm_num`, the two claims at which core `decide` stops at the recursion limit (`chapters/10-automation/demos/DecideLimit.lean`). Lesson 10-02's `:::from-math` then carries `{{live 10-automation/live/PrimeByNormNum}}`. Until the file passes in the math package, the fold states in words that Mathlib's `norm_num` (lesson 31-03) settles such claims, with no link and no claim about its output.

## 5. Names shared with chapters 08 and 09

Chapter 10 copies, never imports, these definitions (AUTHORING §4.1), and spells them as follows so the three chapters read as one story. If chapter 08 or 09 settles on other names or shapes, the chapter 10 fixer renames to match.

- `sumTo : Nat → Nat` with `| 0 => 0` and `| n + 1 => (n + 1) + sumTo n`, and the claim `2 * sumTo n = n * (n + 1)` (CURRICULUM §4.4, chapter 08 hook); `sumOdd` with `| n + 1 => (2 * n + 1) + sumOdd n` and `sumOdd n = n * n`.
- `insert (x : Nat) : List Nat → List Nat`, `insertionSort : List Nat → List Nat`, and the inductive `Sorted : List Nat → Prop` with constructors `nil`, `single` and `cons` (09-02, 09-05).

## 6. Chapter integrator pass, 2026-12-01 (appended by the chapter 10 integrator)

Status of §1 and §2: **still open, blocking the policy part of §16.2** for 10-05-ex2, 10-05-ex2m, 10-05-ex3, 10-mx, 10-review, Gate 10 and its twin. `generated/schedule.constructs.json` and `generated/constructs.core.json` still have no row for any constant in §1 or §2, and none for `«term_≤_»` or `«term_<_»`.

**Evidence (simulation, scratch copy, rows added by hand to the copy's `generated/constructs.core.json`).** With `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ` (08-01), `Nat.mul_add`, `Nat.add_mul` (07-02), `List.length_cons`, `List.length_nil` (10-01), the four `List.Perm.*` constants (10-05), and the two comparisons, every blocked item passes: `./prove --root <scratch> check 10-05-ex2 --reference` (likewise `10-05-ex2m`, `10-05-ex3`, `10-mx`, `10-review`, `--gate 10 --reference`, `--gate 10 --twin --reference`) prints "goal met: pass".

**New finding for the comparison rows.** When `«term_≤_»` and `«term_<_»` are registered only at 01-02, 10-05-ex3 and 10-review still fail: "`x ≤ y` (`le`) is introduced in 01-02, which the essentials, mastery-math and math paths through lesson 10-05 do not include". Register both at 01-02 **and** 01-00 (the fast-lane lesson), as `-` and `/` are registered today. With both lessons named, both items pass.

## 7. Site: an inline goal does not wrap at phone width (site owner; worked around)

**Evidence.** At 390 px, `{{goals 10-automation/examples/DoubledSchedule@d1}}` rendered as `code.goal-inline` with `white-space: nowrap` and pushed the page to 596 px (sideways scroll). `{{goals 10-automation/demos/SimpResidue@r1}}` did the same in 10-05 reveal a (481 px).

**What the chapter does now.** 10-05 shows the DoubledSchedule state as a `:::state … after` block after the two-handed pair. Reveal a describes the residue in words and points to the `:::state` next to I65. No inline goal longer than about 40 characters is left in the chapter.

**Request.** Let `code.goal-inline` wrap (for example `white-space: normal; overflow-wrap: anywhere`), or render a long inline goal as a block.

**Site owner, 2026-12-01: resolved.** As `open-09-06-front-matter-constructs.md` §2.

## 8. Fixer round 1 (2026-12-01, chapter 10 fixer)

**§1, §2 and §6 are still open and still block the policy part of §16.2.** Today, on the real registry, `./prove check <ID> --reference` fails for 10-05-ex2, 10-05-ex2m, 10-05-ex3, 10-mx, 10-review, `--gate 10` and `--gate 10 --twin`; the failing names are `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`, `Nat.mul_add`, `Nat.add_mul`, `List.length_cons`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap`, `«term_≤_»` and `«term_<_»` (the verdict lines are in `AUDIT-LOG/10.md`, fixer round 1). With the rows added to a scratch copy's `generated/constructs.core.json`, and `«term_≤_»`/`«term_<_»` registered at **both 01-02 and 01-00**, every reference, every gate and twin mutant (M1–M8) and every hint-3 recipe walked behaves as intended. 10-05-ex2m changed (now `sumByFour_eq`, same rows). 10-04-ex1 no longer needs `List.length_append` (its g1 is now arithmetic with registered names), but lesson 10-04 still recommends `simp only [List.length_append]` then `omega` for its worked lengths goal, so 07-05's `List.length_append` row is still wanted.

**Respell two schedule rows.** `generated/schedule.constructs.json` has `{"lesson": "10-01", "items": ["@[simp]"]}` and `{"lesson": "10-03", "items": ["@[grind]"]}`. Front matter cannot hold brackets (`open-10-01-simp-lesson.md` §1), so the chapter now writes the registry ids `attr-simp` and `attr-grind` in both front matter and `chapter.json`; the build and `dev gen` accept them. Please respell the two schedule items as `attr-simp` and `attr-grind` (and add the 10-01 constants of §1), so that `split-check` agrees.

**Figures.** I66 is now registered with form `F` (it has always been three stepped frames) and a new I66b (the e-matching cascade, form `F`, 10-03) is added. Please mirror both in the global register (AUTHORING §4.10) if it keeps its own copy.

**Mathlib claim removed.** 10-05's `:::from-math` no longer says `ring` closes the `sumTo` step "in one call"; it makes no claim about Mathlib behaviour until §4's live file compiles.

## 9. Arbiter round 2 (2026-12-01, chapter 10 fixer, round 2)

**§1, §2 and §6 are still open and still block the policy part of §16.2.** Re-run today on the repository, `./prove check <ID> --reference` prints "goal not met" with `policy:` findings and nothing else:

| Item | Refused names (line) |
|---|---|
| 10-05-ex2 | `List.nil` (41), `List.cons` (42), `Nat.mul_add` (43), `List.length_cons` (43) |
| 10-05-ex2m | `Nat.zero` (35), `Nat.succ` (36), `Nat.add_mul` (37), `Nat.mul_add` (37) |
| 10-05-ex3 | `List.nil`, `List.cons`, `«term_≤_»`, `List.Perm.swap`, `List.Perm.cons`, `List.Perm.trans` |
| 10-mx | `List.nil` (21), `List.cons` (22) |
| 10-review | `t < 3`, construct `«term_<_»` (20) |
| `--gate 10`, `--gate 10 --twin` | `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`, `Nat.add_mul`, `Nat.mul_add` (6 checks each) |

**Same rows as chapter 08.** These are the rows of `DECISIONS/open-08-integrator-requests.md` §1 and §9, not a chapter 10 request of their own: `Nat.zero`, `Nat.succ`, `List.nil` and `List.cons` at 02-02 **and** 02-00 (the alternatives `| zero`, `| succ`, `| nil`, `| cons` of `induction … with` resolve to these constructors); `+` (`«term_+_»`), `<` (`«term_<_»`) and `≤` (`«term_≤_»`) at their full-path lesson **and** at 01-00, the math fast lane (`site/paths.json`, `math_fast_lane`). The full-path lesson for the comparisons is 01-02 in `DECISIONS/open-01-construct-rows.md` and 01-05 in open-08 §9; either works for chapter 10, provided 01-00 is listed too.

**`«term_+_»` explicitly.** It is not in today's failure lists only because chapter 10's references avoid writing `+` in a learner region. It refuses hand instantiations such as `hf (k + 1)` (open-08 §1 shows "`k + 1` is not part of the course yet (construct `«term_+_»`)"), and fixer round 1 recorded the same refusal for an `unfold nextBackoffMs` + `fun_cases` route in 10-04-ex2 ("`prevMs * 2 + 10` is not part of the course yet"). A learner who follows hint routes that name `k + 1` is refused until the row lands.

**Gate B2 has no legal route today.** `sumEven_eq` (Gate 10, Part B) needs the distributive laws: without `Nat.mul_add` and `Nat.add_mul`, `omega` sees `↑k * ↑(k + 1)` and `↑(k + 1) * ↑(k + 1 + 1)` as unrelated atoms (gate builder's walk), and `grind`/`simp_all` are refused in the gate (mutants M1, M2). So B2 cannot pass until the 07-02 rows (`Nat.mul_add`, `Nat.add_mul`, proposed in `chapters/07-equality/chapter.json`) land, on top of the constructor rows above.

**Add to §6: 10-05-ex1's list lemmas.** Before this round, 10-05-ex1's second goal was about the length of a log, and its only accepted reference was a bare non-terminal `simp`, which lesson 10-05 calls fragile: the `simp only` form, `simp only [List.length_append, List.length_cons, List.length_nil]` then `omega`, is refused for `List.length_append` (07-05), `List.length_cons` and `List.length_nil` (10-01, §1). Fixer round 2 moved that goal onto the file's own `totalWait` (`simp only [totalWait]`, then `omega`), which passes today with registered names only, and the item now denies bare `simp`. Once the three list rows land, a length goal can come back if a reviewer wants one. Lesson 10-04's worked lengths proof (`simp only [List.length_append]`, then `omega`) needs `List.length_append` as well.

**Form of the references.** Every blocked reference keeps the `induction … with | nil => … | cons d ds ih => …` (and `| zero`/`| succ k ih`) form that chapter 08 teaches; none is rewritten to dodge a row.

**Not done until rerun.** Chapter 10 is not done until, after the rows land and `./prove dev constructs` has run, each of these prints "goal met: pass" on the repository: `./prove check 10-05-ex1 --reference`, `10-05-ex2`, `10-05-ex2m`, `10-05-ex3`, `10-mx`, `10-review`, `./prove check --gate 10 --reference` and `./prove check --gate 10 --twin --reference`; and both gate mutant sets (M1–M8 of the gate and of the twin, `solutions/chapters/10-automation/gate/mutants/` and `…/gate/twin/mutants/`) are rerun over a scratch copy of the real repository, each failing for the reason in its `WHAT.md`. The results go into `AUDIT-LOG/10.md`.

## Integrator resolution (2026-12-01)

- **§1 (schedule): resolved** as chapter 10 proposed: 10-01 `List.length_cons`, `List.length_nil`, `List.length_singleton`, `Nat.gcd`, `Nat.gcd_zero_left`, `Nat.gcd_zero_right`, `Nat.gcd_mul_right_right`, `Nat.dvd_mul_right`; 10-02 `DecidableEq`, `DecidablePred`, `Nat.decEq`; 10-05 `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap`.
- **§2, §6, §9: resolved.** Constructors at 02-02 (02-00), `≤`, `<` at 01-02, `+` at 01-01 (01-00); `Nat.mul_add` and `Nat.add_mul` at 07-02 and 07-05. Gate 10 Part B has its legal route: both gate references pass.
- **§8: resolved.** Keys `attr-simp` and `attr-grind` (registry and schedule). There is no global figure register to mirror: each chapter's `figures/figures.json` is the register, and `split-check` reads I66 and I66b there.
- Remaining chapter 10 failures (10-01-ex1, 10-05-ex1, 10-ai1: `simp only …` "not allowed in this exercise") come from the engine's deny-by-kind change, not from rows.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1 (registry):** **Resolved (engine half).** Registered with `#check` demo regions: `List.length_cons`, `List.length_nil`, `List.length_singleton`, `Nat.gcd`, `Nat.gcd_zero_left`, `Nat.gcd_zero_right`, `Nat.gcd_mul_right_right`, `Nat.dvd_mul_right`, `DecidableEq`, `DecidablePred`, `Nat.decEq`, `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap`.

## Chapter fixer round 3 (2026-12-01): §4 and §9 rerun resolved

- **§4: resolved.** `math/chapters/10-automation/live/PrimeByNormNum.lean` is in the math package and elaborates (`lake env lean`, exit 0, no message); 10-02's `:::from-math` carries the live link (`open-10-02-deciders.md`, round 3).
- **§9 rerun: done, chapter 10 is done.** On the repository, after the rows: `./prove check <ID> --reference` prints "goal met: pass" for 10-05-ex1, 10-05-ex2, 10-05-ex2m, 10-05-ex3, 10-mx and 10-review; `--gate 10 --reference` and `--gate 10 --twin --reference` print "goal met: pass … tactics within the 10-05 policy" and "goal met: every answer matches the protected answers (1 question)". Both mutant sets, M1–M8 of the gate and of the twin, rerun over a scratch copy of the real repository (`.prove-out/scratch/fix10r3/root`), each with the protected Part C letter: each prints "goal not met" for the reason in its `WHAT.md` and for nothing else (no row finding is left). `node scripts/ci/gate-attacks.mjs --only 10`: 16 attacks run, 16 refused. Verdict lines in `AUDIT-LOG/10.md`, fixer round 3.
- **New, engine owner:** adding a math folder for chapter 10 exposed a collision in `./prove dev facts` between the core and math chapters of one number (`open-10-engine-requests.md` §7).
