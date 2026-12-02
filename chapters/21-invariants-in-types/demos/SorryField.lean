-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SorryField
Lesson 21-04. `Split.ofPercent` fills its proof field with `sorry`. The code that runs never
looks at a proof, so is the `sorry` harmless? Read what `#eval` says about a split built this
way, and what two theorems about the same split manage to prove.
-/
namespace SorryField

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000
  deriving Repr

/-- `p` percent of the traffic to the canary; the proof is left for later. -/
def Split.ofPercent (p : Nat) : Split :=
  { stable := 10000 - p * 100, canary := p * 100, total := by sorry }

/--
error: Aborting evaluation since the expression depends on the 'sorry' axiom, which can lead to runtime instability and crashes.

To attempt to evaluate anyway despite the risks, use the '#eval!' command.
-/
#guard_msgs in
#eval Split.ofPercent 150

/-- Every split sends at most all of the traffic to the canary. -/
theorem canary_le (s : Split) : s.canary ≤ 10000 := by
  have := s.total
  omega

theorem claim : (Split.ofPercent 150).canary ≤ 10000 :=
  canary_le (Split.ofPercent 150)

theorem not_claim : ¬ (Split.ofPercent 150).canary ≤ 10000 := by
  decide

/-- info: 'SorryField.claim' depends on axioms: [propext, sorryAx, Quot.sound] -/
#guard_msgs in
#print axioms claim

/-- info: 'SorryField.not_claim' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms not_claim

end SorryField
