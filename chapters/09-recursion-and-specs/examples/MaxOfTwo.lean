-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MaxOfTwo
The larger of two numbers, defined with an `if`. Is the result at least as large as each input,
and is it one of the two? Each proof takes the `if` apart first: how many cases does that give?
-/
namespace MaxOfTwo

/-- The larger of `a` and `b`. -/
def maxOf (a b : Nat) : Nat := if a ≤ b then b else a

/-- The result is at least `a` and at least `b`. -/
theorem le_maxOf (a b : Nat) : a ≤ maxOf a b ∧ b ≤ maxOf a b := by
  unfold maxOf
  split
  · omega
  · omega

/-- The result is one of the two inputs. -/
theorem maxOf_cases (a b : Nat) : maxOf a b = a ∨ maxOf a b = b := by
  unfold maxOf
  split
  · right
    rfl
  · left
    rfl

end MaxOfTwo
