-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchPremises
Read-the-state item 41-02-st. Mirroring a tree keeps its size. A teammate started the proof with
plain `induction t` (anchor `r1`) and named the two cases, then stopped. Read the states, match
each goal to a minor premise of `Tree.rec`, answer the questions in `ANSWERS.toml`, then finish
both cases.
-/
namespace MatchPremises

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/-- The number of leaves and nodes. -/
def size : Tree → Nat
  | Tree.leaf => 1
  | Tree.node l r => size l + size r + 1

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node l r => Tree.node (mirror r) (mirror l)

/-- Mirroring keeps the size. Which goal belongs to which minor premise, and where do the
hypotheses of the `node` case come from? -/
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t -- @at r1
  case leaf =>
    -- >>> GAP g1 (read-state): the goal for the constructor with no subtrees.
    rfl
    -- <<< GAP g1
  case node l r ihl ihr =>
    -- >>> GAP g2 (read-state): say what the left side computes to, then use both hypotheses.
    show size (mirror r) + size (mirror l) + 1 = size l + size r + 1
    rw [ihl, ihr]
    omega
    -- <<< GAP g2

end MatchPremises
