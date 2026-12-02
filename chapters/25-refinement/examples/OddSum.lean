-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSum
Lesson 25-04, the odd-number sum: 1 + 3 + 5 + … + (2n − 1), as a definition that adds the terms
one at a time and as the formula n². A `@[csimp]` theorem lets compiled code use the formula.
What does the theorem have to prove before Lean accepts that swap?
-/
namespace OddSum

/-- The sum of the first `n` odd numbers, one term at a time: `n` additions. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- The formula: one multiplication. -/
def sq (n : Nat) : Nat := n * n

/-- The sum of the first `n` odd numbers is `n * n`. -/
theorem sumOdd_eq (n : Nat) : sumOdd n = n * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ n ih =>
    simp only [sumOdd, ih] -- @at s3
    grind -- @at s4

/-- The two functions are equal, so compiled code may run `sq` wherever `sumOdd` appears. -/
@[csimp] theorem sumOdd_eq_sq : @sumOdd = @sq := by
  funext n -- @at u1
  exact sumOdd_eq n -- @at u2

#eval sumOdd 5 -- @at small
#eval sumOdd 100000000 -- @at big

end OddSum
