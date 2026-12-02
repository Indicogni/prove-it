-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# SubAddBack
Lesson 31-03, commit b: take `b` away from `a`, then add it back. Do you get `a` again? Once on
natural numbers and once on integers, at `a = 2` and `b = 3`; then the claim for every `a` and `b`
on natural numbers, with the guard hypothesis `b ≤ a`.
-/
namespace SubAddBack

#eval (2 - 3 + 3 : ℕ) -- @at e1

#eval (2 - 3 + 3 : ℤ) -- @at e2

/-- With the guard `b ≤ a`, is `a - b + b = a` on natural numbers? -/
theorem sub_add_back (a b : ℕ) (h : b ≤ a) : a - b + b = a := by
  omega -- @at s1

end SubAddBack
