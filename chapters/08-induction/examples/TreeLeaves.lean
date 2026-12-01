-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeLeaves
A binary tree with `n` nodes has `n + 1` empty leaves. Read a node as a match of a knockout
tournament and an empty leaf as a player: every bracket has one more player than it has matches.
Chapter 02 checked this on a few brackets with `#guard`; here an induction proves it for every
tree (lesson 08-03). The file says nothing about how a real tournament is scheduled.
-/
namespace TreeLeaves

/-- A binary tree: an empty `leaf`, or a `node` with a value and two subtrees. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes (the matches of a bracket). -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- The number of empty leaves (the players of a bracket). -/
def leaves : Tree → Nat
  | Tree.leaf => 1
  | Tree.node _ l r => leaves l + leaves r

/-- Every tree has one more empty leaf than it has nodes. -/
theorem leaves_eq (t : Tree) : leaves t = size t + 1 := by
  induction t with -- @at s1 -- @safe
  | leaf => rfl -- @at s2 -- @safe
  | node v l r ihl ihr =>
    rw [leaves, size, ihl, ihr] -- @at s3 -- @safe
    omega -- @at s4 -- @safe

/-- The same claim, with the hypotheses left in the context instead of rewritten: what does
`omega` see before it runs? -/
theorem leaves_eq_ctx (t : Tree) : leaves t = size t + 1 := by
  induction t with -- @at o1 -- @safe
  | leaf => rfl -- @at o2 -- @safe
  | node v l r ihl ihr =>
    rw [leaves, size] -- @at o3 -- @safe
    omega -- @at o4 -- @safe

end TreeLeaves
