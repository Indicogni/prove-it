-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Monus
Warm-up for lesson 43-02: truncated subtraction on `Nat` as a named function, `monus`, and an
operator for it that you declare. The course's hidden checks use your operator in statements
whose truth depends on its precedence level and its associativity.
-/
namespace Monus

/-- Truncated subtraction: `a - b`, which is `0` when `b` is larger than `a`. -/
def monus (a b : Nat) : Nat := a - b

-- >>> GAP s1 (warm-up): the operator `-.` for `monus`, left-associative, at the level of `-`.
infixl:65 " -. " => monus
-- <<< GAP s1

/-- Taking a number away from itself leaves nothing. -/
theorem monus_self (n : Nat) : monus n n = 0 := by
  -- >>> GAP g1 (warm-up): prove it from the definition of `monus`.
  unfold monus
  omega
  -- <<< GAP g1

end Monus
