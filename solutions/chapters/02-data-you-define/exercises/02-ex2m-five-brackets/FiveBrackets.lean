-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FiveBrackets
A knockout tournament for four players, drawn as a binary tree: each leaf is a player and each node
a match. How many different brackets are there? You list every one of them.
-/
namespace FiveBrackets

/-- A binary tree: a leaf, or a node with a left and a right subtree. In a tournament, a leaf is a
player and a node is a match between the winners of its two subtrees. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- Every binary tree with three leaves, each listed once, for comparison. -/
def threeLeafTrees : List BinTree :=
  [BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) BinTree.leaf,
   BinTree.node BinTree.leaf (BinTree.node BinTree.leaf BinTree.leaf)]

/-- Every binary tree with four leaves, each listed once. -/
def fourLeafTrees : List BinTree :=
  -- >>> GAP g1 (core): a list of every binary tree with exactly four leaves, each tree once
  [BinTree.node BinTree.leaf (BinTree.node BinTree.leaf (BinTree.node BinTree.leaf BinTree.leaf)),
   BinTree.node BinTree.leaf (BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) BinTree.leaf),
   BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) (BinTree.node BinTree.leaf BinTree.leaf),
   BinTree.node (BinTree.node BinTree.leaf (BinTree.node BinTree.leaf BinTree.leaf)) BinTree.leaf,
   BinTree.node (BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) BinTree.leaf) BinTree.leaf]
  -- <<< GAP g1

end FiveBrackets
