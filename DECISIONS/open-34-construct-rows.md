<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34 Construct rows chapter 34 needs

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. The `^` row is **BLOCKING FOR CHAPTER RELEASE**, alongside the `∑` binder of `open-34-02-requests.md` §1 (fixer round 2, 2026-12-02; see the last section); the other rows are not blocking (integrator: schedule rows in `generated/schedule.constructs.json` and the matching `constructs` lists in `math/chapters/34-combinatorics/chapter.json`, in one change; engine owner: registry demo regions in `tools/registry/math/Constructs.lean`). The chapter works around every row below: its items set `search = true` (§3.7 rule 6 allows it from 30-03 on the math paths), and no learner region needs to write any of the refused syntax kinds. Recorded 2026-12-01 by the chapter 34 lead.

## Evidence

A policy spike on a scratch copy of the course (`.prove-out/scratch/ch34/course`, deleted after the run), with mock items under `math/chapters/34-combinatorics/exercises/` and their references under `math/solutions/…`:

- `34-02-ex1` (two blank proofs: twice the sum `0 + 1 + … + n`, and the sum of the powers of 2, by `induction`, `rw [Finset.sum_range_succ, …]`, `ring`, `omega`), `search = true`: `./prove --root <copy> check 34-02-ex1 --reference` → "goal met: pass … tactics within the 34-02 policy".
- `34-03-ex2` (the pigeonhole lemma applied, `wlog hxy : x < y generalizing x y with H`, `Finset.card_le_card_of_injOn`), `search = true`: every theorem passes the 34-03 policy; one extra theorem using `fin_cases` is refused, correctly: "`fin_cases hk` is not available yet at lesson 34-03: it is introduced in 34-05".
- `34-01-ex2` (a kills item whose learner definition is `Finset.range n ⊆ s`), `search = true`, with learner lines that write each syntax kind below. Check 12 refused each of them:
  - "`#(range n).powerset` is not part of the course yet, so it cannot be used here (construct `«term#_»`)";
  - "`{1, 2}` is not part of the course yet, so it cannot be used here (construct `{_}`)";
  - "`2 ^ (range n).card` is not part of the course yet, so it cannot be used here (construct `^`)";
  - "`∅` is not part of the course yet, so it cannot be used here (construct `∅`)";
  - "`range n ∪ range n` is not part of the course yet, so it cannot be used here (construct `unionStx'`)".
  `⊆` on a `Finset` was accepted (the 32-01 row). The same item also showed that a vocabulary list for `range n ⊆ s` must name the instances it elaborates to (`PartialOrder.toPreorder` was refused by check 11); the 34-01 lesson builder sets that list.

Without `search = true`, every Mathlib lemma a learner names (`Finset.sum_range_succ`, `Finset.card_range`, …) is refused as "not introduced in the course yet" (the same finding as `open-35-construct-rows.md`).

## What the chapter does now

- Every chapter 34 item whose learner part names a Mathlib constant sets `search = true`. Each lesson shows a `#check` card for every constant its examples use: `demos/SizeLemmas.lean` (34-01), `demos/SumLemmas.lean` (34-02), `demos/PigeonholeLemmas.lean` and `demos/PigeonholeHook.lean` (34-03), `demos/CountingLemmas.lean` (34-04), `demos/ChooseLemmas.lean` (34-05). Prose names those constants in code spans, not `{{name …}}`, until the rows land.
- Statements that need `^`, a literal `{a, b, c}`, `∅`, `∪`, `∩` or Mathlib's filter notation are supplied text (locked headers, supplied definitions), which check 12 does not police. Learner definitions and learner helper statements are designed not to need them. Reference solutions write `Finset.card` as `s.card`, never `#s`.
- The chapter's files never write `open Finset`, so Lean prints `s.card` and `Finset.range n` back to the learner exactly as they are written; `demos/OpenFinsetPrint.lean` shows the `#s` form that Mathlib's own files and search results use.

## Request

### Syntax rows (math paths)

| Row (syntax kind) | Schedule at | Note |
|---|---|---|
| `^` (`«term_^_»`) | 30-01 or 31-01 (and a core lesson for the core paths) | the same request as `open-engine-branches.md` §2; 34-01 (`2 ^ n` subsets) and 34-05 (`2 ^ n` row sums) are the first lessons where a learner would naturally write it |
| finite set literal `{a, b, c}` (construct `{_}`) | 32-01 (it is also the `Set` literal) or 34-01 | |
| `∅`, `∪`, `∩` | 32-02 | already proposed by the chapter 32 lead in `math/chapters/32-sets-and-functions/chapter.json`; the same kinds serve `Finset` |
| `#s`, the `Finset.card` notation (`Finset.«term#_»`) | 34-01, reading-only | the course reads it (Mathlib's files print it after `open Finset`), and never asks a learner to write it |
| `{x ∈ s \| p x}`, Mathlib's `Finset.filter` notation | 34-04 | only if a later chapter or the gate asks a learner to write a filtered set |

### Library constants (each with its `#check` card in the demo named)

| Lesson | Items | Card file |
|---|---|---|
| 34-01 | `Finset.range`, `Finset.powerset`, `Finset.mem_range`, `Finset.card_range`, `Finset.card_le_card`, `Finset.card_powerset`, `Set.ncard` | `demos/SizeLemmas.lean`, `demos/SetNotData.lean` |
| 34-02 | `Finset.sum`, `Finset.prod`, `Finset.sum_range_succ`, `Finset.prod_range_succ`, `Finset.sum_range_zero`, `Finset.sum_range_reflect`, `Finset.sum_range_sub`, `Finset.prod_range_add_one_eq_factorial`, `Nat.factorial` | `demos/SumLemmas.lean` |
| 34-03 | `Finset.exists_ne_map_eq_of_card_lt_of_maps_to`, `Finset.card_le_card_of_injOn`, `Set.MapsTo`, `Set.InjOn`, `Finset.mem_coe`, `Finset.coe_range` | `demos/PigeonholeHook.lean`, `demos/PigeonholeLemmas.lean` |
| 34-04 | `Finset.sum_comm`, `Finset.card_eq_sum_ones`, `Finset.sum_const`, `smul_eq_mul`, `Finset.univ`, `Finset.card_univ`, `Fintype.card`, `SimpleGraph`, `SimpleGraph.degree`, `SimpleGraph.edgeFinset`, `SimpleGraph.sum_degrees_eq_twice_card_edges` | `demos/CountingLemmas.lean` |
| 34-05 | `Nat.choose`, `Nat.choose_succ_succ'`, `Nat.choose_zero_right`, `Nat.choose_self`, `Nat.choose_one_right`, `Nat.choose_symm`, `Nat.sum_Icc_choose` | `demos/ChooseLemmas.lean` |

`Nat.sum_range_choose` has a card in `demos/ChooseLemmas.lean` but should get no row: Gate 34 asks the learner to prove that statement from Pascal's rule, under imports where the lemma does not exist.

## Restore step, once the rows land

1. Remove `search = true` from the items where finding a lemma is not the exercise (every Warm-up and read-the-state item); keep it on Core items, the Stretch, the Mixed item and the gate.
2. Replace the code spans of registered constants in lesson prose by `{{name …}}`.
3. Rerun `./prove check math/chapters/34-combinatorics --reference`; append "Chapter applied" here and a line to `AUDIT-LOG/34.md`.

## Escalation, fixer round 2 (2026-12-02): `^` blocks the chapter's release

Evidence: `generated/schedule.constructs.json` still has no row for `^` (a search of the file for the token finds none), so check 12 refuses `^` in any line a learner writes, as the spike above recorded ("`2 ^ (range n).card` is not part of the course yet … (construct `^`)"). Chapter 34 is a Stage IV chapter about sums of powers and rows of Pascal's triangle: 34-02-ex1, 34-02-ex3, the gate and the twin all state powers in their locked text, and a learner who restates one in a `have` is refused with a message about the course, not about mathematics.

What the chapter does now: 34-02-ex1, 34-02-ex3, the gate README and the twin README each say that the checker does not yet accept `^` in lines the learner writes, and to rewrite with `pow_succ` rather than state a power in a `have`; 34-02-ex1's README and hint 2 suggest only `rw [pow_succ]`. Every reference solution writes no `^` in a learner region.

Request (integrator and engine owner): schedule the `^` row at 30-01 or 31-01 on the math paths (and at a core lesson for the core paths), with its registry entry. Restore step when it lands: delete the `^` sentence from the four READMEs and from 34-02-ex1 hint 2, rerun `./prove check math/chapters/34-combinatorics --reference`, and append "Chapter applied" here.

## Integrator, branch fixes (2026-12-02)

Resolved. `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). Syntax rows: the finite set literal `{a, b, c}` and `#s` (reading only) at 34-01; `∅`, `∪`, `∩` at 32-02; `∉` at 06-01 (core) and 32-01 (math). Constant rows at 34-01 to 34-05 as listed (`Nat.sum_range_choose` stays unregistered for Gate 34). `search = true` is gone from every warm-up and read-the-state item that passes without it; 34-03-ex1 and 34-03-st keep it (they name `Finset.Icc`, `Nat.card_Icc`, `Finset.mem_Icc`, `Set.mem_Iio`, which have no rows). The `^` sentences are gone from 02-ex1, 02-ex3, the gate and twin READMEs and 34-02-ex1 hint 2; the `¬ (x ∈ s)` advice is gone from 34-01-ex2 and HINTS. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Engine part done (`^` registered on the math paths). No engine item open.
