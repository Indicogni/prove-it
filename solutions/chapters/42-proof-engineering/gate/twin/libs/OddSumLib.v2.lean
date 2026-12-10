-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSumLib (version 2)
Version 2 of the twin library. Two changes, both of which its authors call compatible:

* `oddSum` is sealed (`attribute [irreducible] oddSum`, the attribute `@[irreducible]` set after
  its lemmas): clients should reach it through its lemmas.
* The argument of `oddSum_succ` is implicit, `{n : Nat}`: Lean finds it from the goal.

The statements of all three lemmas are unchanged.
-/
namespace OddSumLib

/-- The sum of the first `n` odd numbers: `oddSum 3 = 1 + 3 + 5`. Version 2: sealed, below. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

/-- No odd numbers sum to 0. -/
@[simp] theorem oddSum_zero : oddSum 0 = 0 := by
  rw [oddSum]

/-- One more odd number: the `(n + 1)`-th odd number is `2 * n + 1`. Version 2: `n` is
implicit. -/
@[simp] theorem oddSum_succ {n : Nat} : oddSum (n + 1) = oddSum n + (2 * n + 1) := by
  rw [oddSum]

/-- The closed form: the first `n` odd numbers sum to `n` squared. -/
theorem oddSum_eq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rw [oddSum_zero]
  | succ k ih =>
    rw [oddSum_succ, ih]
    simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
    omega

-- Version 2: `oddSum` is sealed once its equations are proved; clients use the three lemmas.
attribute [irreducible] oddSum

end OddSumLib
