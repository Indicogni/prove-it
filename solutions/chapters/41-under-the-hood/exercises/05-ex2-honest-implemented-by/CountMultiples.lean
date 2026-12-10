-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountMultiples
Core (code) for lesson 41-05. `countBelow` is the model: it counts the multiples of 3 below `n`,
one number at a time, and the kernel can compute with it. Compiled code runs `countBelowFast` in
its place, because of the `@[implemented_by]` line. You write the fast version and prove that it
equals the model for every `n`, which closes the gap between what the kernel checks and what runs.
The file says nothing about how fast either version is.
-/
namespace CountMultiples

/-- The fast version: the number of multiples of 3 below `n`, by a closed formula. Its body is
arithmetic only: no `if`, no `match`, no recursion. -/
def countBelowFast (n : Nat) : Nat :=
  -- >>> GAP s1 (definition): the fast count, as a closed formula.
  (n + 2) / 3
  -- <<< GAP s1

/-- The model: walk up to `n`, adding one for each multiple of 3 below it. Compiled code
(`#eval`, `#guard`, a program) runs `countBelowFast` in its place. -/
@[implemented_by countBelowFast]
def countBelow : Nat → Nat
  | 0 => 0
  | k + 1 => countBelow k + (if k % 3 = 0 then 1 else 0)

-- >>> GAP helpers (core): your lemmas, and the theorem `fast_eq` the README names.
/-- The fast version agrees with the model at every `n`. -/
theorem fast_eq (n : Nat) : countBelowFast n = countBelow n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    unfold countBelowFast at *
    show (k + 1 + 2) / 3 = countBelow k + (if k % 3 = 0 then 1 else 0)
    rw [← ih]
    by_cases h : k % 3 = 0
    · simp only [h, ↓reduceIte]
      omega
    · simp only [h, ↓reduceIte]
      omega
-- <<< GAP helpers

end CountMultiples
