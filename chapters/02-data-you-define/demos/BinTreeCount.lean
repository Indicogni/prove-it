-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BinTreeCount
A knockout tournament as a tree: each leaf is a player, each node a match whose winner moves up.
Count the leaves and the nodes of a few brackets. What do you notice, and is it true for every
tree?
-/
namespace BinTreeCount

/-- A binary tree: a leaf, or a node with a left and a right subtree. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- The number of leaves (players). -/
def BinTree.leaves (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 1
  | BinTree.node l r => l.leaves + r.leaves

/-- The number of nodes (matches). -/
def BinTree.nodes (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 0
  | BinTree.node l r => l.nodes + r.nodes + 1

/-- Two players, one match. -/
def final : BinTree := BinTree.node BinTree.leaf BinTree.leaf

/-- Three players: one waits for the final. -/
def threePlayers : BinTree := BinTree.node final BinTree.leaf

/-- Five players, unbalanced. -/
def five : BinTree := BinTree.node (BinTree.node final BinTree.leaf) final

/-- info: (5, 4) -/
#guard_msgs in
#eval (five.leaves, five.nodes)

#guard final.leaves == final.nodes + 1
#guard threePlayers.leaves == threePlayers.nodes + 1
#guard five.leaves == five.nodes + 1

#eval five.leaves -- @at fiveLeaves
#eval five.nodes -- @at fiveNodes
#eval threePlayers.nodes -- @at threeNodes

end BinTreeCount
