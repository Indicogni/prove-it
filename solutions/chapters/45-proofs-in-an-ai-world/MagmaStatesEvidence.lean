-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MagmaStatesEvidence
Maintainer evidence for the protected answer `first_decidable` of 45-05-st. Not a learner file.
At anchor `n3` of `examples/MagmaLaws.lean` the goal is `Assoc Bool nand → False`, which mentions
no variable, and `decide` still cannot evaluate it: instance search does not unfold `Assoc`. After
`n4` (`unfold Assoc nand`) it can. The definitions are copies of the example's.
-/
namespace MagmaStatesEvidence

def Assoc (α : Type) (op : α → α → α) : Prop :=
  ∀ x y z : α, op (op x y) z = op x (op y z)

def nand (a b : Bool) : Bool := !(a && b)

/--
error: failed to synthesize
  Decidable (Assoc Bool nand → False)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example (hassoc : Assoc Bool nand) : False := by
  revert hassoc
  decide

example (hassoc : Assoc Bool nand) : False := by
  revert hassoc
  unfold Assoc nand
  decide

end MagmaStatesEvidence
