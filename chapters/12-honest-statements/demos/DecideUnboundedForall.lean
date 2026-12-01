-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideUnboundedForall
"`ys` has the same members as `xs`", written with a quantifier over every natural number. After
`unfold`, can `decide` check it on two concrete lists?
-/
namespace DecideUnboundedForall

/-- Every natural number is in `ys` exactly when it is in `xs`. -/
def SameMembers (xs ys : List Nat) : Prop := ∀ x : Nat, x ∈ ys ↔ x ∈ xs

theorem same_members_sample : SameMembers [3, 1, 2, 1] [1, 2, 3] := by
  unfold SameMembers
  decide

end DecideUnboundedForall
