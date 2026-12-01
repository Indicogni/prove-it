-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MirrorSum
Warm-up 08-02-ex1. A binary tree holds a number at every node. `mirror` swaps the two subtrees of
every node, all the way down, and `total` adds up the numbers. Mirroring moves numbers around
and should not change their sum. The case split is supplied; the node case, with one hypothesis
per subtree, is yours. It says nothing about any tree type other than this file's `Tree`.
-/
namespace MirrorSum

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The sum of the values at the nodes. -/
def total : Tree → Nat
  | Tree.leaf => 0
  | Tree.node v l r => v + total l + total r

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node v l r => Tree.node v (mirror r) (mirror l)

/-- Mirroring a tree keeps the sum of its values. -/
theorem total_mirror (t : Tree) : total (mirror t) = total t := by
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    -- >>> GAP g1 (warm-up): prove the node case, with the help of `ihl` and `ihr`.
    rw [mirror, total, total, ihl, ihr]
    omega
    -- <<< GAP g1

end MirrorSum
