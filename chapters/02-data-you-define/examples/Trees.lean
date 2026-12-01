-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Trees
Lesson 02-02: four inductive types (the session's phase, an arithmetic expression, Peano's natural
numbers and a binary tree) and Lean's own `List`, `Nat` and `Option`. Every value below is built
from constructors. How does Lean print each one?
-/
namespace Trees

/-- The phase a login session is in. Each constructor is one situation, and there is no other
value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. It records
the shape of a sum; it does not compute one. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- A natural number as Peano wrote it: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- A binary tree: a leaf, or a node with a left and a right subtree. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- The expression 2 + 3, written as a tree of constructors. -/
def twoPlusThree : Expr := Expr.add (Expr.num 2) (Expr.num 3)

/-- The number two, written with `MyNat`'s constructors. -/
def two : MyNat := MyNat.succ (MyNat.succ MyNat.zero)

/-- A bracket for three players: two of them play first, and the winner meets the third. -/
def bracket : BinTree := BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) BinTree.leaf

#eval Phase.active -- @at phase
#eval twoPlusThree -- @at sum
#eval two -- @at two
#eval bracket -- @at bracket
#eval List.cons 1 (List.cons 2 (List.cons 3 List.nil)) -- @at listCons
#eval 1 :: 2 :: 3 :: [] -- @at listInfix
#eval [1, 2] ++ [3] -- @at append
#eval Nat.succ (Nat.succ (Nat.succ Nat.zero)) -- @at natThree
#eval (some 3 : Option Nat) -- @at some3
#eval (none : Option Nat) -- @at none

/-- The list literal and the chain of `::` are the same value. -/
example : [1, 2, 3] = 1 :: 2 :: 3 :: [] := rfl

end Trees
