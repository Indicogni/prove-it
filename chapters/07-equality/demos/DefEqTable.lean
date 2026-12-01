-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DefEqTable
Six equations that are true for every value of their variables. For each one, does `rfl` prove it,
that is, do both sides compute to the same thing? The ones `rfl` proves compile; the refusals are
pinned with `#guard_msgs`.
-/
namespace DefEqTable

/-- An arithmetic expression, as in chapter 02: a number, a sum, or a product. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- The number an expression stands for. -/
def Expr.eval (e : Expr) : Nat :=
  match e with
  | Expr.num n => n
  | Expr.add a b => a.eval + b.eval
  | Expr.mul a b => a.eval * b.eval

/-! ## Numbers: `+` and `*` look at their second argument -/

example (n : Nat) : n + 1 = Nat.succ n := by rfl

example (n : Nat) : n * 0 = 0 := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  n * 1
is not definitionally equal to the right-hand side
  n

n : Nat
⊢ n * 1 = n
-/
#guard_msgs in
example (n : Nat) : n * 1 = n := by rfl

/-! ## Lists: `++` looks at its first argument -/

example (xs : List Nat) : [] ++ xs = xs := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  xs ++ []
is not definitionally equal to the right-hand side
  xs

xs : List Nat
⊢ xs ++ [] = xs
-/
#guard_msgs in
example (xs : List Nat) : xs ++ [] = xs := by rfl

/-! ## The optimiser's two rules: drop `+ 0` on the right, drop `0 +` on the left -/

example (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  ((Expr.num 0).add e).eval
is not definitionally equal to the right-hand side
  e.eval

e : Expr
⊢ ((Expr.num 0).add e).eval = e.eval
-/
#guard_msgs in
example (e : Expr) : (Expr.add (Expr.num 0) e).eval = e.eval := by rfl

/-! ## Divisibility: `d ∣ 0` and `d ∣ d` -/

example (d : Nat) : d ∣ 0 := ⟨0, rfl⟩

/--
error: Application type mismatch: The argument
  rfl
has type
  ?m.8 = ?m.8
but is expected to have type
  d = d * 1
in the application
  Exists.intro 1 rfl
-/
#guard_msgs in
example (d : Nat) : d ∣ d := ⟨1, rfl⟩

end DefEqTable
