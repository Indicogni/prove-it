-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FiveBrackets.Hidden

-- The hidden checks compare trees with `==`, which lesson 02-05 explains.
deriving instance BEq for BinTree

/-- The number of leaves (players) of a tree. -/
def leaves (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 1
  | BinTree.node l r => leaves l + leaves r

-- Every tree in your list has exactly four leaves.
-- @lesson 02-02
#guard fourLeafTrees.all (fun t => leaves t == 4)

-- No tree appears twice in your list.
-- @lesson 02-02
#guard fourLeafTrees.eraseDups.length == fourLeafTrees.length

/-- How many binary trees have four leaves (the Catalan number C3). -/
def fourLeafCount : Nat := 5

-- Your list has as many trees as there are binary trees with four leaves: none is missing.
-- @lesson 02-02
#guard fourLeafTrees.length == fourLeafCount

end FiveBrackets.Hidden
