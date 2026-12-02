-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExactH
Lesson 23-01: the Warm-up's statement, proved by handing over `h` unchanged. Does Lean accept a
comparison of words where the goal compares natural numbers? Compare `demos/OmegaBlindToUInt.lean`,
where `omega` is given the same hypothesis and the same goal.
-/
namespace ExactH

theorem toNat_le_by_exact (a b : UInt64) (h : a ≤ b) : a.toNat ≤ b.toNat := by
  exact h

/-- info: 'ExactH.toNat_le_by_exact' does not depend on any axioms -/
#guard_msgs in
#print axioms toNat_le_by_exact

end ExactH
