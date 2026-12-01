-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Remainders
Core exercise (math lens) for lesson 12-02. A lemma from a number theory problem set assumes that
`n` is a multiple of 3 and leaves remainder 7 when divided by 15. Every corollary of it built. You
find out why, then prove the corrected lemma.
-/
namespace Remainders

/-- The lemma's hypotheses: `3 ∣ n` (read "3 divides n") and `n % 15 = 7` (read "n mod 15 is 7":
the remainder of `n` on division by 15). -/
-- >>> GAP g1 (core): show that no natural number meets both hypotheses.
theorem remainders_clash (n : Nat) (h3 : 3 ∣ n) (h15 : n % 15 = 7) : False := by
  omega
-- <<< GAP g1

/-- The corrected lemma: a multiple of 3 that leaves remainder 1 on division by 5 leaves
remainder 6 on division by 15. -/
-- >>> GAP g2 (core): prove the remainder from both hypotheses.
theorem remainders_fixed (n : Nat) (h3 : 3 ∣ n) (h5 : n % 5 = 1) : n % 15 = 6 := by
  omega
-- <<< GAP g2

/-- Witness for `remainders_fixed`: the lemma applied to one number that meets both hypotheses.
The statement is the lemma's conclusion at that number. -/
-- >>> GAP g3 (core): apply remainders_fixed to that number, with a proof of each hypothesis.
theorem remainders_fixed_witness : 6 % 15 = 6 :=
  remainders_fixed 6 (by decide) (by decide)
-- <<< GAP g3

end Remainders
