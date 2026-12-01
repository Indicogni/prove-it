-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChooseWitness
`obtain` cannot open a proof of `∃` to return data. The library has a second route,
`Classical.choose`. What does it return, can Lean run it, and what does it cost?
-/
namespace ChooseWitness

/-- info: @Classical.choose : {α : Sort u_1} → {p : α → Prop} → (∃ x, p x) → α -/
#guard_msgs in
#check @Classical.choose

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'
-/
#guard_msgs in
def runWitness (h : ∃ n : Nat, n > 0) : Nat := Classical.choose h

/-- Marked `noncomputable`, the same definition is accepted: a value Lean cannot run. -/
noncomputable def someWitness (h : ∃ n : Nat, n > 0) : Nat := Classical.choose h

/-- The value has the property, by the library fact that comes with `Classical.choose`. -/
theorem someWitness_pos (h : ∃ n : Nat, n > 0) : someWitness h > 0 := Classical.choose_spec h

/-- info: 'ChooseWitness.someWitness' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms someWitness

end ChooseWitness
