-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DepthMirror
Core 08-03-ex2 (code variant). A mirrored tree is as deep as the original. The file supplies the
worked proof of `size_mirror` from lesson 08-03 as a model; `depth_mirror` is yours. `max a b` is
the larger of `a` and `b`, and `omega` knows how `max` behaves. `Tree` is this file's own type;
the depth of a real UI tree or folder tree is not modelled here.
-/
namespace DepthMirror

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- The number of nodes on the longest path down from the top. -/
def depth : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => max (depth l) (depth r) + 1

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node v l r => Tree.node v (mirror r) (mirror l)

/-- The model from lesson 08-03: mirroring keeps the number of nodes. -/
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr]
    omega

/-- Mirroring keeps the depth. -/
theorem depth_mirror (t : Tree) : depth (mirror t) = depth t := by
  -- >>> GAP g1 (core): an induction on t, with a leaf case and a node case.
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    rw [mirror, depth, depth, ihl, ihr]
    omega
  -- <<< GAP g1

end DepthMirror
