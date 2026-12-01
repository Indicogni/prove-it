-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeLinks
Induction on a binary tree, whose node case has two induction hypotheses, one per subtree. Every
node of the tree has two child links, one to each subtree, so a tree has twice as many links as
nodes. Every step carries its SAFE or CHOICE label for Proof Theater (lesson 08-02). It counts
links in this file's `Tree`, not pointers in memory.
-/
namespace TreeLinks

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- The number of child links: two per node, one to each subtree, which may be a leaf. -/
def links : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => links l + links r + 2

/-- A tree has twice as many links as nodes. What does the node case get to assume? -/
theorem links_eq (t : Tree) : links t = 2 * size t := by
  induction t with -- @at k1 -- @safe
  | leaf => rfl -- @at k2 -- @safe
  | node v l r ihl ihr =>
    rw [links, size, ihl, ihr] -- @at k3 -- @safe
    omega -- @at k4 -- @safe

/-- The same proof with `_` for the value, which the node case never uses. -/
theorem links_eq' (t : Tree) : links t = 2 * size t := by
  induction t with -- @at p1 -- @safe
  | leaf => rfl -- @at p2 -- @safe
  | node _ l r ihl ihr =>
    rw [links, size, ihl, ihr] -- @at p3 -- @safe
    omega -- @at p4 -- @safe

end TreeLinks
