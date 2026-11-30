-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IffApplied
The other common `↔` mistake (lesson 05-04): applying the equivalence to an argument as if it
were a function. Lean says it expected a function. Pinned with `#guard_msgs`; the sidecar
expects the synthetic `sorry` that Lean's error recovery leaves behind.
-/
namespace IffApplied

/--
error: Function expected at
  hPolicy
but this term has type
  canEdit ↔ owner ∨ editor

Note: Expected a function because this term is being applied to the argument
  (Or.inl hOwner)
-/
#guard_msgs in
theorem edit_of_owner (owner editor canEdit : Prop)
    (hPolicy : canEdit ↔ owner ∨ editor) (hOwner : owner) : canEdit := by
  exact hPolicy (Or.inl hOwner)

end IffApplied
