-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The learner states `sizeR_eq` in `helpers`; this check pins its
-- meaning (the two definitions agree on every tree) and checks `sizeR` on a second tree.
namespace SizeRec.Hidden
open SizeRec

/-- Your `sizeR_eq` says that `sizeR` and `size` agree on every tree. -/
-- @lesson 41-02
theorem sizeR_eq_meaning (t : Tree) : sizeR t = size t := by
  first
  | exact sizeR_eq t
  | exact (sizeR_eq t).symm

/-- `sizeR` on a tree with two nodes, computed by the recursor's rules. -/
-- @lesson 41-02
theorem sizeR_five : sizeR (Tree.node (Tree.node Tree.leaf Tree.leaf) Tree.leaf) = 5 := rfl

end SizeRec.Hidden
