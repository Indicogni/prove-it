-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IffApplied
The other common `↔` mistake (lesson 05-04): applying the equivalence to an argument as if it
were a function. Lean says it expected a function. The sidecar declares the message kind, and
the message itself is generated into `generated/out/`.
-/
namespace IffApplied

theorem edit_of_owner (owner editor canEdit : Prop)
    (hPolicy : canEdit ↔ owner ∨ editor) (hOwner : owner) : canEdit := by
  exact hPolicy (Or.inl hOwner)

end IffApplied
