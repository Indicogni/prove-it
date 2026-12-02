<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 `+` (and `*`) written in a learner's answer is refused as "not part of the course yet"

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open (integrator, construct registry). Recorded 2026-12-01 by the chapter 03 fixer (round 1). Not blocking.

## Evidence

On a scratch copy (`.prove-out/scratch/fix03/repo`), the Stretch `03-02-ex3` with GAP g3 written with explicit numbers, `fun h => ⟨even_add_two n h, even_add_two (n + 2) (even_add_two n h), h⟩`:

```text
elaborated: no errors
goal not met: expected pass, got 1 failed check
  policy: `n + 2` is not part of the course yet, so it cannot be used here (construct `«term_+_»`) (line 37, ComposeRules.even_ladder)
```

The same answer with `_` for each number, `fun h => ⟨even_add_two _ h, even_add_two _ (even_add_two _ h), h⟩`, passes. Gate 03 mutant M6 (a statement line inside the GAP region) draws the same refusal for `n + 6`. Addition on `Nat` is used from chapter 00 on (`n * n + n + 41`, `double n = n + n`).

## What the chapter does now

HINTS `03-02-ex3 hint 3` says (round 2 wording, a plain course rule): "If you apply `even_add_two`, write `_` for its number, and let Lean work it out from the goal (lesson 03-03 explains `_`). In GAPs at this point of the course, do not write the sum `n + 2` out." No reference solution needs `+` in a GAP. Gate 03's statement lines are now outside the GAP regions (round 2), so the gate no longer draws this refusal for `n + 6`. Listed in `open-03-integrator-requests.md` §1 (blocking table).

## Request

Construct rows for `«term_+_»` and `«term_*_»` (binary `+` and `*` on numbers) at chapter 01 (01-01, where `#eval 2 + 3` first appears), so learners may write arithmetic in answers from then on.

## Integrator resolution (2026-12-01)

**Resolved** (canonical: `open-01-construct-rows.md`): `+` and `*` are introduced at 01-01 and 01-00.
