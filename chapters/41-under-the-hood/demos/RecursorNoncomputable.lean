-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RecursorNoncomputable
Lesson 41-02: a definition written directly with `Tree.rec`, marked `noncomputable`. Lean makes no
program from it. Can the kernel still compute with it, and what does it rest on?
-/
namespace RecursorNoncomputable

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/-- The number of leaves, as one application of the recursor. -/
noncomputable def leavesRec (t : Tree) : Nat :=
  Tree.rec 1 (fun _ _ a b => a + b) t

/-- The kernel computes `leavesRec` on a concrete tree by the recursor's rules. -/
theorem leavesRec_two : leavesRec (Tree.node Tree.leaf Tree.leaf) = 2 := rfl

/-- info: 'RecursorNoncomputable.leavesRec_two' does not depend on any axioms -/
#guard_msgs in
#print axioms leavesRec_two

end RecursorNoncomputable
