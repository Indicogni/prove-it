-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Progression
Core exercise (math lens) for lesson 10-03. A sequence `f` of natural numbers goes up by 2 at
every step: `f (n + 1) = f n + 2` for every `n`. Three steps from the start add 6, proved for
you with `grind`. You prove two changed statements: two steps from anywhere add 4, and `k` steps
from the start add `2 * k`.
-/
namespace Progression

/-- The odd numbers `1, 3, 5, …`, a sequence that goes up by 2 at every step. The witnesses use
it to show that the hypothesis `hf` can hold. -/
def odds (n : Nat) : Nat := 2 * n + 1

/-- Worked for you: three steps from the start add 6. `grind` fires `hf` on every term
that matches one of its patterns, `f (n + 1)` or `f n`, numerals included: `f 3` matches the
first with `n := 2` and the second with `n := 3`. -/
theorem three_steps (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  grind

/-- Changed statement 1: two steps from any starting point add 4. -/
-- >>> GAP g1 (core): prove it with `grind`, as in `three_steps`.
theorem two_steps_anywhere (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) (n : Nat) :
    f (n + 2) = f n + 4 := by
  grind
-- <<< GAP g1

/-- Changed statement 2: `k` steps from the start add `2 * k`, for every `k`. -/
-- >>> GAP g2 (core): induction on `k`, with `grind` in the step.
theorem steps_closed_form (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) (k : Nat) :
    f k = f 0 + 2 * k := by
  induction k
  · simp
  · grind
-- <<< GAP g2

/-- Witness for `two_steps_anywhere`: the theorem applied to the odd numbers, from 3. -/
theorem two_steps_anywhere_witness : odds (3 + 2) = odds 3 + 4 :=
  two_steps_anywhere odds (fun n => by unfold odds; omega) 3

/-- Witness for `steps_closed_form`: the theorem applied to the odd numbers, 5 steps out. -/
theorem steps_closed_form_witness : odds 5 = odds 0 + 2 * 5 :=
  steps_closed_form odds (fun n => by unfold odds; omega) 5

end Progression
