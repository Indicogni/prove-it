<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20-05 Constructs for lesson 20-05 (Proving loops by equivalence)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator). Not blocking: every 20-05 item sets `search = true` with the comment of `DECISIONS/open-20-requests.md` §3, and the prose writes these names as code spans. Recorded 2026-12-01 by the 20-05 lesson builder.

## Evidence

`./prove check 20-05-ex1 --reference`, `20-05-ex2`, `20-05-ex2m`, `20-05-st` and `20-mx --reference` each print "goal met: pass … tactics within the 20-05 policy" with `search = true` (AUDIT-LOG/20.md, 20-05 entries). The `#check` cards are pinned in `chapters/20-programs-that-do-things/demos/FoldCards.lean` (`List.foldl`, `List.foldl_cons`, `List.foldl_append`, `List.range_succ`, `Array.forIn_toList`), `demos/SumArrFold.lean` (`Array.forIn_pure_yield_eq_foldl`) and `demos/LoopShapeFixed.lean` (`apply_ite`).

## What the chapter does now

Items set `search = true`; the lesson names constants in code spans; `ite_eq_left` and `ite_eq_right` (registered at 11-01) use `{{name …}}`.

## Request

Construct rows for 20-05 (core), replacing the 20-05 row of `open-20-requests.md` §3:

| Constant | Card | Used by |
|---|---|---|
| `List.foldl` | `demos/FoldCards.lean` | lesson, every item |
| `List.foldl_cons` | `demos/FoldCards.lean` | lesson, ex1, ex2, st, mx |
| `List.foldl_nil` | none yet (its `#check` prints `α✝` names; card to add if wanted) | ex2m, OddNumbers |
| `List.foldl_append` | `demos/FoldCards.lean` | ex2m, OddNumbers |
| `List.range`, `List.range_succ` | `demos/FoldCards.lean` (`range_succ`) | ex2m, OddNumbers |
| `List.sum`, `List.sum_cons` | none (exercise constants, found by search) | ex1 |
| `apply_ite` | `demos/LoopShapeFixed.lean` | lesson, ex2 |
| `Array.forIn_pure_yield_eq_foldl` | `demos/SumArrFold.lean` | lesson (applied by `simp`, never written) |
| `Array.forIn_toList`, `List.forIn_cons`, `List.forIn_nil` | `demos/FoldCards.lean` (`forIn_toList`) | lesson `:::deeper` only |
| `List.mem_cons`, `List.exists_mem_of_ne_nil`, `List.mem_cons_self`, `List.mem_cons_of_mem` | none (found by search) | 20-mx |

Removed from the lead's first list: `Array.foldl` (appears only in Lean's output, never written).

## Integrator, branch fixes (2026-12-02)

Resolved with the chapter's rows (see `open-20-requests.md`, integrator section): the names of this file have rows at their lesson, reading-only where this file says so, and the items dropped `search = true` (except 20-03-ex1). Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries for the landed rows exist. No engine item open.
