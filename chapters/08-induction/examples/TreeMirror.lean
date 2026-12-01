-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeMirror
Mirroring a binary tree swaps the two subtrees of every node, all the way down. Does the
mirrored tree have as many nodes as the original? The proof is an induction on the tree, written
twice. How many goals does it open, and which hypotheses does the `node` case get? Every step
carries its SAFE or CHOICE label (lesson 08-03). The file says nothing about trees in a user
interface or on disk: `Tree` is this file's own type.
-/
namespace TreeMirror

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

/-- Mirroring keeps the number of nodes, with plain `induction t`: how many goals does it leave,
and what are the new names called before `case` names them? -/
theorem size_mirror_case (t : Tree) : size (mirror t) = size t := by
  induction t -- @at c1 -- @safe
  case leaf => rfl -- @at c2 -- @safe
  case node v l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr] -- @at c3 -- @safe
    omega -- @at c4 -- @safe

/-- The same statement with `induction t with`: the `node` case names a hypothesis for each
subtree. -/
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with -- @at s1 -- @safe
  | leaf => rfl -- @at s2 -- @safe
  | node v l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr] -- @at s3 -- @safe
    omega -- @at s4 -- @safe

end TreeMirror
