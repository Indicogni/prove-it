-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BareGrind
Lesson 23-04: the repaired payments check and its specification, handed to `grind` with no facts
at all, only the definition unfolded. Does it find the `.toNat` facts by itself? And if it does,
where in its proof is the guard `cost ≤ bal` used?
-/
namespace BareGrind

/-- The repair: compare the price with the balance, then the fee with what is left. -/
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford
  grind

/-- info: 'BareGrind.safeCanAfford_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms safeCanAfford_iff

end BareGrind
