-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundToTen
Warm-up for lesson 12-04. `roundToTen` rounds a number to the nearest multiple of 10, with halves
(5, 15, 25, …) going up. A teammate wrote `teammateSpec` for it, and it lets a wrong version
through: `roundDown`, which always rounds down. You write `spec`, a statement that also rejects
the wrong versions, and prove it for `roundToTen`. The file says nothing about rounding to other
multiples.
-/
namespace RoundToTen

/-- `n` rounded to the nearest multiple of 10: look at the last digit, `n % 10`. Below 5, drop it;
from 5 up, go up to the next multiple of 10. So 14 becomes 10, and 15 becomes 20. -/
def roundToTen (n : Nat) : Nat := if n % 10 < 5 then n - n % 10 else n - n % 10 + 10

/-- A wrong version: always rounds down, so 19 becomes 10. -/
def roundDown (n : Nat) : Nat := n / 10 * 10

/-- The teammate's statement: the result is a multiple of 10, and at most 5 above `n`. -/
def teammateSpec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, f n % 10 = 0 ∧ f n ≤ n + 5

/-- The teammate's statement accepts the wrong version `roundDown`. -/
theorem teammate_accepts_roundDown : teammateSpec roundDown := by
  intro n
  unfold roundDown
  omega

-- >>> GAP s1 (warm-up): the teammate's two clauses, plus one that rejects rounding down too far.
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, f n % 10 = 0 ∧ f n ≤ n + 5 ∧ n < f n + 5
-- <<< GAP s1

-- >>> GAP g1 (warm-up): roundToTen meets your statement.
theorem spec_ref : spec roundToTen := by
  intro n
  unfold roundToTen
  split <;> omega
-- <<< GAP g1

end RoundToTen
