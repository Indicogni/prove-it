-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisionBijection
Lesson 24-04's math example. Every `n` splits into a quotient and a remainder by 10. Does every
`n` come from rebuilding its own split? Can two different splits with a remainder below 10
rebuild the same `n`?
-/
namespace DivisionBijection

theorem rebuild_split (n : Nat) : 10 * (n / 10) + n % 10 = n := by
  omega

theorem split_unique (n q r : Nat) (h : 10 * q + r = n) (hr : r < 10) :
    q = n / 10 ∧ r = n % 10 := by
  omega

end DivisionBijection
