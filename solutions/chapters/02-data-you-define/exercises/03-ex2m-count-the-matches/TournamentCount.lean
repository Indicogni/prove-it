-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TournamentCount
A knockout tournament drawn as a binary tree: each leaf is a player, each node is a match between
the winners of its two subtrees. You write two counts by recursion on the tree: the players and the
matches. Three brackets are supplied to try them on.
-/
namespace TournamentCount

/-- A binary tree: a leaf, or a node with a left and a right subtree. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- Two players, one match. -/
def final : BinTree := BinTree.node BinTree.leaf BinTree.leaf

/-- Four players: two semi-finals, then the final. -/
def semis : BinTree := BinTree.node final final

/-- Three players: one waits for the final while the other two play. -/
def bye : BinTree := BinTree.node BinTree.leaf final

/-- The number of leaves of `t`: the players of the tournament. -/
def BinTree.leaves (t : BinTree) : Nat :=
  -- >>> GAP g1 (core): match on t; a leaf is one player; a node has the players of both subtrees
  match t with
  | BinTree.leaf => 1
  | BinTree.node l r => l.leaves + r.leaves
  -- <<< GAP g1

/-- The number of nodes of `t`: the matches of the tournament. -/
def BinTree.nodes (t : BinTree) : Nat :=
  -- >>> GAP g2 (core): match on t; a leaf holds no match; a node is one match plus those below it
  match t with
  | BinTree.leaf => 0
  | BinTree.node l r => l.nodes + r.nodes + 1
  -- <<< GAP g2

end TournamentCount
