-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DepthSize
Core 08-03-ex2m (math variant). A tree is never deeper than it has nodes: the longest path down
uses some of the nodes, never more than all of them. The file supplies the worked proof of
`leaves_eq` from lesson 08-03 as a model; `depth_le_size` is yours. `max a b` is the larger of
`a` and `b`, and `omega` knows how `max` behaves.
-/
namespace DepthSize

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- The number of empty leaves. -/
def leaves : Tree → Nat
  | Tree.leaf => 1
  | Tree.node _ l r => leaves l + leaves r

/-- The number of nodes on the longest path down from the top. -/
def depth : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => max (depth l) (depth r) + 1

/-- The model from lesson 08-03: one more empty leaf than nodes. -/
theorem leaves_eq (t : Tree) : leaves t = size t + 1 := by
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    rw [leaves, size, ihl, ihr]
    omega

/-- The depth is at most the number of nodes. -/
theorem depth_le_size (t : Tree) : depth t ≤ size t := by
  -- >>> GAP g1 (core): an induction on t, with a leaf case and a node case.
  induction t with
  | leaf => decide
  | node v l r ihl ihr =>
    rw [depth, size]
    omega
  -- <<< GAP g1

end DepthSize
