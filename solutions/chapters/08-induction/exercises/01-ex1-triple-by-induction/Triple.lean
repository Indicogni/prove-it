-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Triple
Warm-up 08-01-ex1. `triple` adds 3 once per step down to 0, the way `double` adds 2. The claim
`triple n = 3 * n` for every `n` is set up for induction: the case split and the zero case are
written. You write the step case.
-/
namespace Triple

/-- Three times `n`, by adding 3 once per step down to 0. -/
def triple : Nat → Nat
  | 0 => 0
  | n + 1 => triple n + 3

/-- `triple n` is `3 * n` for every `n`. In the step, `ih` is the claim for `k`. -/
theorem triple_eq (n : Nat) : triple n = 3 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    -- >>> GAP g1 (warm-up): prove `triple (k + 1) = 3 * (k + 1)` with the help of `ih`.
    rw [triple]
    rw [ih]
    omega
    -- <<< GAP g1

end Triple
