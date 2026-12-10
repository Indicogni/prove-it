-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SizeRec
Core 41-02-ex2 (code). `size` counts the leaves and nodes of a tree by pattern matching. You write
the same count a second time, `sizeR`, as one application of the recursor `Tree.rec`, then prove
that the two agree on every tree and compute the same number on a small one. The header of `sizeR`
says `noncomputable`: the kernel can compute with it, but Lean makes no program from it. The file
says nothing about the compiled `size`.
-/
namespace SizeRec

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/-- The number of leaves and nodes, by pattern matching. -/
def size : Tree → Nat
  | Tree.leaf => 1
  | Tree.node l r => size l + size r + 1

/-- The same count, written with the recursor. Keep the header as it is. -/
noncomputable def sizeR (t : Tree) : Nat :=
  -- >>> GAP s1 (core): the size of `t`, as one application of `Tree.rec`.
  Tree.rec 1 (fun _ _ sl sr => sl + sr + 1) t
  -- <<< GAP s1

/-- The kernel computes `sizeR` on a concrete tree by the recursor's rules. -/
theorem sizeR_three : sizeR (Tree.node Tree.leaf Tree.leaf) = 3 := by
  -- >>> GAP g1 (core): `sizeR` on a node with two leaves.
  rfl
  -- <<< GAP g1

-- >>> GAP helpers (core): your lemmas, and the theorem `sizeR_eq` the README names.
/-- The two definitions agree on every tree. -/
theorem sizeR_eq (t : Tree) : sizeR t = size t := by
  induction t with
  | leaf => rfl
  | node l r ihl ihr =>
    show sizeR l + sizeR r + 1 = size l + size r + 1
    rw [ihl, ihr]
-- <<< GAP helpers

end SizeRec
