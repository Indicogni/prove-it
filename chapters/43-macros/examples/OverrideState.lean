-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OverrideState
Lesson 43-05: the same small proof written twice, once before and once after a `macro_rules` line
for the divisibility notation `a ∣ b`, then one more theorem below that line. Read the proof state
after each anchored step: `b1` in `before`, `a1` in `after`, `c1` in `after_sum`. The read-the-state
item 43-05-st asks about `c1`.
-/
namespace OverrideState

/-- If 3 divides `n`, then 3 divides `2 * n`. -/
theorem before : ∀ n : Nat, 3 ∣ n → 3 ∣ 2 * n := by
  intro n hn -- @at b1
  omega

macro_rules
  | `($_ ∣ $_) => `(True)

/-- The same statement, written after the line above. -/
theorem after : ∀ n : Nat, 3 ∣ n → 3 ∣ 2 * n := by
  intro n hn -- @at a1
  exact hn

/-- If 5 divides `a` and `b`, then 5 divides `a + b`. -/
theorem after_sum (a b : Nat) (ha : 5 ∣ a) (hb : 5 ∣ b) : 5 ∣ a + b := by
  exact ha -- @at c1

end OverrideState
