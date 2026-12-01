-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShiftedNames
The names after `| node` are given in order: first the constructor's fields, then one hypothesis
per child. This proof leaves out the name for the value `v`. Which object does each name end up
naming, and what does `rw` say about `ihl`?
-/
namespace ShiftedNames

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node v l r => Tree.node v (mirror r) (mirror l)

/--
error: Invalid rewrite argument: Expected an equality or iff proof or definition name, but `ihl` is a value of type
  Tree
-/
#guard_msgs in
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with
  | leaf => rfl
  | node l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr]
    omega

end ShiftedNames
