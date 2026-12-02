-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FoldSpec.Hidden
open FoldSpec

/-- The requests and rules every statement is decided on. Each wrong optimizer under
solutions/…/fold/mutants shows on at least one of them: rules that fold at the top and only
deeper down, a subtraction and a comparison of two constants (equal ones included), a rule with
a field the request carries and one it does not, a dead branch inside a live one, a comparison of a
field with itself, an operand that a rewrite could duplicate, a comparison whose compared value
folds, and a left operand that folds only two levels down (hand mutants M8 and M9, which an
optimizer statement made of fixed test rules does not reject: fold cheat C5). -/
def inputs : List (Env × Expr) :=
  [([], Expr.lit 7),
   ([("items", 3)], Expr.var "items"),
   ([], Expr.bin Op.add (Expr.lit 100) (Expr.lit 50)),
   ([], Expr.bin Op.sub (Expr.lit 10) (Expr.lit 4)),
   ([("items", 3)], Expr.bin Op.mul (Expr.var "items") (Expr.bin Op.add (Expr.lit 100) (Expr.lit 50))),
   ([("items", 3)], Expr.bin Op.add (Expr.bin Op.mul (Expr.lit 2) (Expr.lit 3)) (Expr.var "items")),
   ([], Expr.cond Cmp.le (Expr.lit 3) (Expr.lit 3) (Expr.lit 1) (Expr.lit 2)),
   ([], Expr.cond Cmp.lt (Expr.lit 3) (Expr.lit 3) (Expr.lit 1) (Expr.lit 2)),
   ([("cart_total", 4200)],
     Expr.cond Cmp.lt (Expr.var "cart_total") (Expr.lit 5000)
       (Expr.bin Op.add (Expr.lit 400) (Expr.lit 99)) (Expr.lit 0)),
   ([("cart_total", 6100)],
     Expr.cond Cmp.lt (Expr.var "cart_total") (Expr.lit 5000) (Expr.lit 499)
       (Expr.cond Cmp.eq (Expr.lit 1) (Expr.lit 1) (Expr.lit 0) (Expr.lit 99))),
   ([("items", 3), ("tier", 2)],
     Expr.bin Op.mul (Expr.bin Op.add (Expr.var "items") (Expr.var "tier")) (Expr.lit 2)),
   ([("items", 3)], Expr.bin Op.sub (Expr.var "zone") (Expr.var "items")),
   ([("items", 3)], Expr.cond Cmp.lt (Expr.var "items") (Expr.var "items") (Expr.lit 1) (Expr.lit 2)),
   ([("items", 3)],
     Expr.cond Cmp.lt (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2)) (Expr.var "items") (Expr.lit 1)
       (Expr.lit 0)),
   ([("items", 3)],
     Expr.bin Op.mul (Expr.bin Op.add (Expr.bin Op.sub (Expr.lit 7) (Expr.lit 2)) (Expr.lit 1))
       (Expr.var "items"))]

-- @lesson 22-01
#guard isFolded (Expr.var "items")

-- @lesson 22-01
#guard !isFolded (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2))

-- @lesson 22-01
#guard isFolded (Expr.bin Op.add (Expr.var "items") (Expr.lit 2))

-- @lesson 22-01
#guard !isFolded (Expr.bin Op.mul (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2)) (Expr.var "items"))

-- @lesson 22-01
#guard !isFolded (Expr.cond Cmp.lt (Expr.lit 1) (Expr.lit 2) (Expr.var "a") (Expr.var "b"))

-- @lesson 22-01
#guard isFolded (Expr.cond Cmp.lt (Expr.var "a") (Expr.lit 2) (Expr.lit 1) (Expr.lit 0))

-- @lesson 22-01
#guard !isFolded (Expr.cond Cmp.lt (Expr.var "a") (Expr.lit 2) (Expr.lit 1)
  (Expr.bin Op.sub (Expr.lit 5) (Expr.lit 5)))

-- @lesson 22-01
#guard !isFolded (Expr.bin Op.add (Expr.var "x") (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2)))

-- @lesson 22-01
#guard !isFolded (Expr.cond Cmp.lt (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2)) (Expr.var "x")
  (Expr.lit 0) (Expr.lit 1))

-- @lesson 22-01
#guard !isFolded (Expr.cond Cmp.lt (Expr.var "x") (Expr.bin Op.mul (Expr.lit 2) (Expr.lit 3))
  (Expr.lit 0) (Expr.lit 1))

-- @lesson 22-01
#guard !isFolded (Expr.cond Cmp.lt (Expr.var "x") (Expr.lit 1)
  (Expr.bin Op.sub (Expr.lit 5) (Expr.lit 5)) (Expr.lit 0))

-- @lesson 22-01
#guard isFolded (Expr.bin Op.mul
  (Expr.cond Cmp.le (Expr.var "a") (Expr.bin Op.add (Expr.var "b") (Expr.lit 1)) (Expr.lit 2)
    (Expr.var "c"))
  (Expr.bin Op.sub (Expr.var "d") (Expr.lit 3)))

end FoldSpec.Hidden
