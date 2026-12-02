<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 Integrator requests for chapter 08: construct rows, dependencies, one Stretch, figure IDs

Status: resolved 2026-12-01. Integrator requests resolved by the integrator ("Integrator resolution", below); §5 and the §9 follow-up resolved by the chapter 08 fixer, round 3 ("Chapter fixer resolution", below). Not blocking. Recorded 2026-12-01 by the chapter 08 lead; §8 and §9 added by the chapter 08 fixer, round 1.

## 1. Rows chapter 08 depends on (already requested by earlier chapters)

**Evidence.** A policy spike on a scratch copy (`./prove --root <scratch> check 08-01-ex1 --reference`, a reference with `induction n with | zero => rfl | succ k ih => rw [double, ih]; omega` in its GAP) refused:

```text
policy: `Nat.zero` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 16, Spike.double_eq)
policy: `Nat.succ` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 17, Spike.double_eq)
policy: `rfl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 25, Spike.even_or_odd)
policy: `k + 1` is not part of the course yet, so it cannot be used here (construct `«term_+_»`) (line 29, Spike.even_or_odd)
```

The alternative names of `induction … with` resolve to the constructors, so `| zero` and `| succ` name `Nat.zero` and `Nat.succ`, and `| nil`, `| cons` name `List.nil` and `List.cons`. The engine registered all of them (`tools/registry/constructs.core.json`); they wait for schedule rows:

- `+`, `*`, `<`, `≤`, the term `rfl`: `DECISIONS/open-01-construct-rows.md` (01-01, 01-02, 01-05).
- `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` (02-02, 02-00): `DECISIONS/open-02-registry.md`.

**What the chapter does now.** Builders write references as they will be graded once the rows land (the induction alternatives, `⟨k + 1, …⟩` witnesses, `show … + …`) and record the refusals above as the only `--reference` findings in `AUDIT-LOG/08.md`, as chapter 01 did for `01-03-ex2`.

**Request.** Land those rows; then the chapter re-runs `./prove check chapters/08-induction` and every `--reference`.

## 2. New construct rows for chapter 08 (library constants; they do not count toward the six)

| Construct | Lesson | `#check` card | Used by |
|---|---|---|---|
| `Nat.strongRecOn` | 08-05 | `demos/ChapterCards.lean` | `induction n using Nat.strongRecOn` (08-05 Core math, examples) |
| `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm` | 08-02 | `demos/ChapterCards.lean` | `examples/SumToFormula.lean` (08-02 REASON) and the Stretch `08-02-ex3` (`sumOdd`) |

`Nat.add_comm` is already registered at 07-02. Each row needs a registry entry and demo region (engine owner) and the schedule row plus the `constructs` list of the lesson in `chapters/08-induction/chapter.json` (integrator, one change). Until then lessons write these names as code spans, not `{{name …}}`. Once they land, 08-02's `constructs` is non-empty, so it needs an S or F figure (§3.6 rule 2); the plan gives it I801.

## 3. One Stretch, not two

`CURRICULUM.md` §4.4 (chapter 08, Exercises) names two Stretches: `sumTo` and `sumOdd`, and "a property of the list-of-children tree". AUTHORING §7.10 says each chapter has exactly one Stretch. Chapter 08 ships one, `08-02-ex3` (`sumTo` and `sumOdd`, with the lemma names supplied, figure I47). The rose-tree property is a worked example in 08-03 (REASON, its example file and CONCEPTS): `induction` refuses the nested type, and a recursive theorem through the list proves it. **Request:** align the CURRICULUM sentence.

## 4. Figure IDs

Chapter 08 uses the block I801–I809 for new figures (chapter 01 used I191–I197, chapter 03 I301–I306). Planned: I801 (08-02, one case per constructor: `Nat` and `List` side by side), I802 (08-03, a node with a list of children: the proof follows the function through the list). Each builder adds its register row to `chapters/08-induction/figures/figures.json` and the placement to `chapter.json` in the same change as the SVG.

## 5. The chapter's Mathlib live link

AUTHORING §2.7 asks every spine chapter from 03 to 12 for a `:::from-math` live-link item that touches ℝ or Mathlib. The math package has no `.lake` on the build machine, as for chapters 03 to 07. **Proposal:** `math/chapters/08-induction/live/SumFormulasRing.lean` (namespace `SumFormulasRing`, `import Mathlib`), with the Stretch's two formulas closed by `induction` and `ring` in each step (not elaborated here: there is no Mathlib build on this machine, so whoever adds the file checks both statements and proofs on the pin first):

- `theorem gauss (n : ℕ) : 2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1)` (`induction n` with `Finset.sum_range_succ`, then `ring` or `linarith`);
- `theorem odd_squares (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2` (`induction n` with `Finset.sum_range_succ`, then `ring`).

Lesson 08-02's `:::from-math` fold then carries `{{live 08-induction/live/SumFormulasRing#gauss}}`. Until the file exists and passes in the math package, the fold says in words that Mathlib's `ring` closes each step in one move (31-03, 34-02), with no link and no claim about its output.

## 6. `rw … at`, `rwa` and `funext` (07's request §5)

Chapter 08's Essentials items (08-01, 08-02, 08-04, 08-06, the gate, the review, the Mixed item and the AI item) are designed without `rw … at`, `rwa` and `funext`; nothing in chapter 08 needs them on the Essentials path.

## 7. Integrator round, 2026-12-01: still blocking, and the rows must reach the math fast lane

**Evidence.** On the repository (`./prove check <ID> --reference`, after `./prove dev facts --only 08`): 16 of the 30 graded items pass (08-01-ex1, 08-01-st, 08-02-ex1, 08-02-st, 08-03-ex1, 08-03-ex2, 08-03-ex2m, 08-03-st, 08-04-ex1, 08-05-ex1, 08-05-ex2, 08-05-st, 08-06-ex1, 08-06-ex2, 08-06-ex2m, 08-06-st). The other 14 (08-01-ex2, 08-01-ex2m, 08-02-ex2, 08-02-ex2m, 08-02-ex3, 08-04-ex2, 08-04-ex2m, 08-04-st, 08-05-ex2m, 08-ai1, 08-gate, 08-gate-twin, 08-mx, 08-review) fail with `policy:` findings and nothing else, on exactly the names in §1 and §2. `generated/constructs.core.json` has no entry for `+`, `*`, `≤`, `<`, the term `rfl`, `Nat.zero`, `Nat.succ`, `List.nil` or `List.cons` yet.

Simulation on a scratch copy (`.prove-out/scratch/i08`, deleted afterwards), with entries added to its `generated/constructs.core.json` only:

1. With `+` and `*` at 01-01, `≤`, `<` and `rfl` at 01-05, the constructors at 02-02 (path `*`): still refused, for example "`(m + 1 + k) + 1` (`plus`) is introduced in 01-01, which the essentials, mastery-math, math and math-express paths through lesson 08-01 do not include" and "`Nat.zero` is not available yet at lesson 08-01; it is introduced later". The math fast lane (`site/paths.json`, `math_fast_lane`) replaces 01-01 to 02-04 by 01-00 and 02-00.
2. With each of those rows also introduced at the fast-lane lesson (`+`, `*`, `≤`, `<`, `rfl` at 01-00; `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 02-00), and the §2 rows at 08-02 and 08-05: all 14 items print "goal met: pass"; `--gate 08` and `--gate 08 --twin` print "hidden checks pass … tactics within the 08-06 policy".
3. Gate mutants M1 to M6 (`solutions/chapters/08-induction/gate/mutants/`), copied over the starter on that copy, each fail for the reason in their `WHAT.md`: `sorry`; declared `axiom` (syntax lint and axiom check); `fun_induction` not on the Essentials path through 08-06; `simp` introduced in 10-01; `Nat.add_assoc`/`Nat.add_left_comm` not introduced; `set_option` in the helpers region.

**Request (integrator of the schedule, engine owner).** Land the §1 rows with `introducedBy` at both the full-path lesson and the fast-lane lesson (01-00, 02-00), as `→` already is (01-03 and 01-00); otherwise the Essentials and math paths keep refusing every `| zero`/`| succ` alternative in chapter 08. Then land §2 and add `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm`, `Nat.mul_assoc` to the 08-02 `constructs` and `Nat.strongRecOn` to the 08-05 `constructs` in `chapters/08-induction/chapter.json` (with the lesson front matter) in the same change as the schedule rows, so `scripts/ci/split-check.mjs` stays clean.

## 8. Fixer round 1: figure I9 leaves lesson 08-01 (chapter 03's register)

**Evidence.** The round-1 review found that I9's caption in 08-01 claimed an induction row the figure does not show; the accepted fix drops I9 from 08-01 and refers to it in prose (frame 4 of I20 makes the point). `node scripts/ci/split-check.mjs` now prints `split-check: figure placement 08-01|I9 is in figures.json but missing from the lesson's chapter.json`.

**What the chapter does now.** Lesson 08-01's front matter and `chapter.json` list I20 only; the prose names "figure I9 ({{lesson 03-02}})".

**Request (chapter 03 owner or integrator).** Remove the placement `{"lesson": "08-01"}` from row I9 in `chapters/03-statements-are-types/figures/figures.json`.

## 9. Fixer round 1: the rows chapter 08 still waits on, restated

Nothing in §1 or §2 has landed: on the repository, `./prove check 08-01-ex2 --reference` still prints "goal not met" with `policy:` findings on `Nat.zero` and `Nat.succ` only. The exact rows:

| Construct (registry id) | Kind or constant | Full-path lesson | Fast-lane lesson (`site/paths.json`, `math_fast_lane`) | Chapter 08 users |
|---|---|---|---|---|
| `+` | `«term_+_»` | 01-01 | 01-00 | every `k + 1` in a learner region (`show`, witnesses, `key` of the review) |
| `*` | `«term_*_»` | 01-01 | 01-00 | 08-02-ex3 |
| `≤` | `«term_≤_»` | 01-05 | 01-00 | 08-05-ex2m (`n ≤ 15`) |
| `<` | `«term_<_»` | 01-05 | 01-00 | 08-ai1 step 3 (so that only the statement lock fails) |
| the term `rfl` | `rfl` | 01-05 | 01-00 | `exact ⟨0, by rfl⟩`-style lines |
| `Nat.zero`, `Nat.succ` | constants (the `| zero`, `| succ` alternatives) | 02-02 | 02-00 | 08-01-ex2, 08-01-ex2m, 08-02-ex2m, 08-02-ex3, 08-04-ex2m, 08-04-st, 08-mx, 08-ai1, gate twin |
| `List.nil`, `List.cons` | constants (the `| nil`, `| cons` alternatives) | 02-02 | 02-00 | 08-02-ex2, 08-04-ex2, 08-review, Gate 08 |
| `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm` | library constants (§2) | 08-02 | 08-02 | `examples/SumToFormula.lean`, 08-02-ex3 |
| `Nat.strongRecOn` | library constant (§2) | 08-05 | 08-05 | 08-05-ex2m |

`Nat.mul_assoc` is no longer requested: Gate 08's twin is now a linear repeated-addition loop (`timesAcc`), and its card left `demos/ChapterCards.lean`.

**Simulation, fixer round 1.** On a scratch copy (`.prove-out/scratch/f08/root`, deleted afterwards) whose `generated/constructs.core.json` carried exactly the rows above, all 14 blocked items printed "goal met: pass" (08-01-ex2, 08-01-ex2m, 08-02-ex2, 08-02-ex2m, 08-02-ex3, 08-04-ex2, 08-04-ex2m, 08-04-st, 08-05-ex2m, 08-mx, 08-review, 08-ai1), and `--gate 08` and `--gate 08 --twin` printed "goal met: pass … hidden checks pass; tactics within the 08-06 policy". The gate mutants M1 to M6 of both gates each failed for the reason in their `WHAT.md` (recorded in `AUDIT-LOG/08.md`).

**What the chapter does once the rows land, in one change.**

1. Add `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm` to the `constructs` of 08-02 and `Nat.strongRecOn` to those of 08-05, in the lesson front matter and in `chapters/08-induction/chapter.json` together; write those names as `{{name …}}` in the lessons.
2. Re-run on the repository: every `./prove check <ID> --reference` of the chapter, `./prove check --gate 08 --reference`, `./prove check --gate 08 --twin --reference`.
3. Re-run the hand mutants M1 to M6 of both gates on a scratch copy of the real repository (each copied over the starter), and record every verdict line in `AUDIT-LOG/08.md`.
4. Only then tick the tactic-and-construct box of §16.2 for the chapter.

### 9a. Fixer round 2, 2026-12-01: still not landed, still blocking

**Evidence.** On the repository, `./prove check 08-01-ex2 --reference` prints "goal not met: expected pass, got 2 failed checks" with two `policy:` findings and nothing else: "`Nat.zero` is not introduced in the course yet, so it cannot be used here" and the same for `Nat.succ`. `generated/constructs.core.json` (175 entries) still has no entry for `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons`, `+`, `*`, `≤`, `<`, the term `rfl`, `Nat.strongRecOn`, `Nat.mul_add`, `Nat.add_mul` or `Nat.mul_comm`. A learner who copies a lesson's model proof (`induction n with | zero => … | succ k ih => …`) is told that the course has not introduced it. This blocks release of the chapter.

**The rows, restated exactly** (registry id or kind; `introducedBy` on the full path and on the math fast lane of `site/paths.json`, which replaces 01-01 to 02-04 by 01-00 and 02-00):

| Construct | Registry id or kind | Full path (`*`) | Fast lane |
|---|---|---|---|
| `Nat.zero`, `Nat.succ` (the `\| zero`, `\| succ` alternatives) | constants | 02-02 | 02-00 |
| `List.nil`, `List.cons` (the `\| nil`, `\| cons` alternatives) | constants | 02-02 | 02-00 |
| `+` | `«term_+_»` | 01-01 | 01-00 |
| `≤` | `«term_≤_»` | 01-05 | 01-00 |
| `*`, `<`, the term `rfl` (unchanged from the §9 table) | `«term_*_»`, `«term_<_»`, `rfl` | 01-01, 01-05, 01-05 | 01-00 |
| `Nat.strongRecOn` | library constant | 08-05 | 08-05 |
| `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm` | library constants | 08-02 | 08-02 |
| `Nat.add_comm` | library constant | 07-02 (landed, path `*`) | 07-02 (the fast lane does not replace 07-02, so `*` covers it) |

**The 14 graded items that fail today with `policy:` findings only:** 08-01-ex2, 08-01-ex2m, 08-02-ex2, 08-02-ex2m, 08-02-ex3, 08-04-ex2, 08-04-ex2m, 08-04-st, 08-05-ex2m, 08-mx, 08-review, 08-ai1, `--gate 08`, `--gate 08 --twin`. (08-01-ex2 is now "Room in a growing buffer", folder `exercises/01-ex2-buffer-room`; it needs the same `Nat.zero`/`Nat.succ` rows and `≤`. 08-05-ex2m now also requires the name `Nat.strongRecOn` in the learner's part, `names_used`.)

**What the chapter does once the rows land, in one change** (unchanged from §9, steps 1 to 4): add `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm` to the `constructs` of 08-02 and `Nat.strongRecOn` to those of 08-05 (lesson front matter and `chapters/08-induction/chapter.json` together) and write them as `{{name …}}`; re-run every `--reference` of the chapter and both gates on the real repository; copy the gate mutants M1 to M6 of both gates over the starters on a scratch copy of the real repository and record each verdict line in `AUDIT-LOG/08.md`; only then tick the tactic-and-construct box of §16.2. Until then chapter 08 is not done.

## Integrator resolution (2026-12-01)

- **§1, §7, §9a: resolved.** `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 02-02 (and 02-00 through the union row and `introsOf`); `+`, `*` at 01-01, `≤`, `<` at 01-02, term `rfl` at 01-05, all with 01-00.
- **§2: resolved.** `Nat.strongRecOn` is at 08-05 (registered by the engine). `Nat.mul_add`, `Nat.mul_comm` (07-02) and `Nat.add_mul` (07-05) are introduced before 08-02 on every path through it (Essentials takes 07-02 and 07-05; math-express takes chapter 07), so 08-02 gets no row and needs no new concept figure; the `{{name …}}` links work now.
- **§3: resolved.** CURRICULUM's chapter 08 Exercises line names one Stretch (`sumTo` and `sumOdd`), and 08-03's entry calls the list-of-children tree proof a worked example in REASON.
- **§8: resolved.** The 08-01 placement is gone from row I9.
- Verified: `./prove check chapters/08-induction --reference` reports 0 not met.

## Chapter fixer resolution (2026-12-01, round 3)

- **§5: resolved.** `math/chapters/08-induction/live/SumFormulasRing.lean` (namespace `SumFormulasRing`, `import Mathlib`) holds `gauss` and `odd_squares` as proposed. Each is proved by `induction n`; the zero case by `simp`, the step by `rw [Finset.sum_range_succ, …]` with the hypothesis, then `ring`. `lake env lean chapters/08-induction/live/SumFormulasRing.lean` in `math/` (Mathlib `v4.36.0`, oleans from the cache) prints nothing, and `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for both. Lesson 08-02's `:::from-math` fold now carries `{{live 08-induction/live/SumFormulasRing#gauss}}` and describes the proof as the file has it: one `rw` splits off the last term, multiplies the `2` in and uses the hypothesis, then `ring` closes the rest.
- **§9 (after the rows): resolved.** `Nat.strongRecOn` was already in the 08-05 `constructs` (front matter and `chapter.json`). It is now written `{{name Nat.strongRecOn}}` in 08-05's reveal b. Per the integrator's §2 resolution, `Nat.mul_add`, `Nat.mul_comm` (07-02) and `Nat.add_mul` (07-05) need no 08-02 row, so 08-02's `constructs` stays empty. Its prose now writes all three as `{{name …}}`. Reruns on the repository: `./prove check chapters/08-induction --reference` → "0 in starter state, 62 passed, 26 as expected, 0 not met". `--gate 08 --reference` and `--gate 08 --twin --reference` → "goal met: pass … hidden checks pass; tactics within the 08-06 policy". The hand mutants M1 to M6 of both gates were rerun on a scratch copy (`.prove-out/scratch/fix08/root`), and the verdict lines are in `AUDIT-LOG/08.md`. Eleven of the twelve fail for the reason in their `WHAT.md`. Twin M4 (`Nat.add_assoc`, `Nat.add_comm`) now passes: both facts are introduced at 07-02, so the mutant had become an honest proof. It is replaced by a step that uses `Nat.add_right_comm`, which the course does not introduce, and is refused by the policy.
