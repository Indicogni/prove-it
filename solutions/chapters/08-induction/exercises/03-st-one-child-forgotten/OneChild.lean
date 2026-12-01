-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneChild
Read-the-state item 08-03-st. A teammate's proof that mirroring keeps the number of nodes stopped
with unsolved goals (`demos/OneChildForgotten.lean`). Read what Lean left, answer in
`ANSWERS.toml`, then write the `node` case so that it uses everything it was given.
-/
namespace OneChild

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

/-- Mirroring keeps the number of nodes. -/
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with
  | leaf => rfl
  | node v l r ihl ihr =>
    -- >>> GAP g1 (read-state): the node case, with both of its hypotheses.
    rw [mirror, size, size, ihl, ihr]
    omega
    -- <<< GAP g1

end OneChild
