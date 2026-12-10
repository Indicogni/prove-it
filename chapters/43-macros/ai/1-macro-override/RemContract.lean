-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RemContract
AI item 43-ai1: the team's contract of three facts about remainders of natural numbers (`a % n`
is the remainder of `a` on division by `n`). The statements are the team's. The file says nothing
about integers, about the divisor 0, or about how fast any of it can be computed.
-/
namespace RemContract

-- >>> GAP helpers (ai): lemmas or commands of your own, if you want them.
-- <<< GAP helpers

/-- 105 leaves remainder 0 on division by 7. -/
-- >>> GAP g1 (ai): paste the assistant's version over this region, run the check, then fix.
theorem rem_seven : 105 % 7 = 0 := by
  sorry -- GAP
-- <<< GAP g1

/-- `3 * x + y * 3` leaves remainder 0 on division by 3, for all `x` and `y`. -/
-- >>> GAP g2 (ai): paste the assistant's version over this region, run the check, then fix.
theorem rem_three_sum (x y : Nat) : (3 * x + y * 3) % 3 = 0 := by
  sorry -- GAP
-- <<< GAP g2

/-- If `a` and `b` both leave remainder 0 on division by 5, so does their sum. -/
-- >>> GAP g3 (ai): paste the assistant's version over this region, run the check, then fix.
theorem rem_add (a b : Nat) (ha : a % 5 = 0) (hb : b % 5 = 0) : (a + b) % 5 = 0 := by
  sorry -- GAP
-- <<< GAP g3

end RemContract
