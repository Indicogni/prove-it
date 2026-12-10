-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Implies
Core (code) for lesson 43-02: the Boolean implication that property tests write between a
condition and a check, and an operator `==>` for it that you declare. The course's hidden checks
use your operator in chains and next to `&&` and `||`.
-/
namespace Implies

/-- Boolean implication: `false` only when `a` is `true` and `b` is `false`. -/
def implies (a b : Bool) : Bool := !a || b

-- >>> GAP s1 (core): the operator `==>` for `implies`, at the level and grouping you choose (see the README).
infixr:25 " ==> " => implies
-- <<< GAP s1

/-- The curry law: two conditions in a row say the same as both conditions at once. -/
theorem curry_law (a b c : Bool) : implies a (implies b c) = implies (a && b) c := by
  -- >>> GAP g1 (core): prove it for every value of `a`, `b` and `c`.
  revert a b c
  decide
  -- <<< GAP g1

end Implies
