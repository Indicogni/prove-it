-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MirrorTwice
Warm-up 08-03-ex1. Mirroring a tree twice gives back the tree you started with. The induction
and the `leaf` case are supplied; the `node` case, with its two hypotheses, is yours. `Tree` is
this file's own type; nothing here is about trees in a user interface.
-/
namespace MirrorTwice

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node v l r => Tree.node v (mirror r) (mirror l)

/-- Mirroring twice is doing nothing. -/
theorem mirror_mirror (t : Tree) : mirror (mirror t) = t := by
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    -- >>> GAP g1 (warm-up): show mirror (mirror (Tree.node v l r)) = Tree.node v l r.
    rw [mirror, mirror, ihl, ihr]
    -- <<< GAP g1

end MirrorTwice
