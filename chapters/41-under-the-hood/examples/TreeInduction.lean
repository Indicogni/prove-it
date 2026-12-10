-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeInduction
Every tree has an odd size: count the leaves and the nodes, and the total is odd. The proof is an
induction on the tree, written twice: with plain `induction t` and named cases, then with
`induction t with`. Which goal belongs to which constructor, and which goal gets induction
hypotheses? The file says nothing about trees that hold data: `Tree` is this file's own type.
-/
namespace TreeInduction

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/-- The number of leaves and nodes. -/
def size : Tree → Nat
  | Tree.leaf => 1
  | Tree.node l r => size l + size r + 1

/-- Every tree has an odd size, with plain `induction t`: how many goals does it leave, and what
does each one know? -/
theorem size_odd_case (t : Tree) : size t % 2 = 1 := by
  induction t -- @at i1
  case leaf => rfl -- @at i2
  case node l r ihl ihr =>
    show (size l + size r + 1) % 2 = 1 -- @at i3
    omega -- @at i4

/-- The same statement with `induction t with`: one alternative per constructor. -/
theorem size_odd (t : Tree) : size t % 2 = 1 := by
  induction t with -- @at s1
  | leaf => rfl -- @at s2
  | node l r ihl ihr =>
    show (size l + size r + 1) % 2 = 1 -- @at s3
    omega -- @at s4

end TreeInduction
