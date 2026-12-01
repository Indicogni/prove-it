-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AddFrames
Lesson 07-01's Evaluation Stepper. `n + 0`, `n + 2` and `0 + 3` rewritten one step at a time,
using only the two lines of the definition of `+` on `Nat`: `n + 0 = n`, and
`n + Nat.succ m = Nat.succ (n + m)`, where `Nat.succ m` is `m + 1`, the successor of `m`. Each
`example … := rfl` line asks Lean to confirm that two neighbouring frames compute to the same
thing. Which of the three calculations depends on knowing the number on the right of `+`? The
same steps for the optimiser rule `e + 0 ⇒ e` on the expression tree of chapter 02 follow. The
file says nothing about how compiled code adds.
-/
namespace AddFrames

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

/- The two rows of `+` on `Nat`, which look at the number on the right:
     n + 0       = n
     n + (m + 1) = (n + m) + 1        (`m + 1` is `Nat.succ m`)
   A numeral counts as one more than the numeral before it: `2` computes as `1 + 1`.
   The two rows of `++` on lists, which look at the list on the left:
     []        ++ ys = ys
     (x :: xs) ++ ys = x :: (xs ++ ys) -/

/-- `n + 0`: the first row of `+`. -/
example (n : Nat) : n + 0 = n := rfl

/-! ## `n + 2`: the second line twice, then the first -/

example (n : Nat) : n + 2 = Nat.succ (n + 1) := rfl
example (n : Nat) : Nat.succ (n + 1) = Nat.succ (Nat.succ (n + 0)) := rfl
example (n : Nat) : Nat.succ (Nat.succ (n + 0)) = Nat.succ (Nat.succ n) := rfl

/-! ## `0 + 3`: a known number on the right, so every step applies -/

example : 0 + 3 = Nat.succ (0 + 2) := rfl
example : Nat.succ (0 + 2) = Nat.succ (Nat.succ (0 + 1)) := rfl
example : Nat.succ (Nat.succ (0 + 1)) = Nat.succ (Nat.succ (Nat.succ (0 + 0))) := rfl
example : Nat.succ (Nat.succ (Nat.succ (0 + 0))) = Nat.succ (Nat.succ (Nat.succ 0)) := rfl
example : Nat.succ (Nat.succ (Nat.succ 0)) = 3 := rfl

/-! For numerals, `rfl` compares values: it accepts any two sums of the same value, frames or not. -/

example : 0 + 3 = (0 + 1) + 2 := rfl

/-! ## The optimiser rule `e + 0 ⇒ e` -/

example (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval + (Expr.num 0).eval := rfl
example (e : Expr) : e.eval + (Expr.num 0).eval = e.eval + 0 := rfl
example (e : Expr) : e.eval + 0 = e.eval := rfl

/-! ## The optimiser rule `0 + e ⇒ e`: two steps, then nothing applies -/

example (e : Expr) : (Expr.add (Expr.num 0) e).eval = (Expr.num 0).eval + e.eval := rfl
example (e : Expr) : (Expr.num 0).eval + e.eval = 0 + e.eval := rfl

/-! ## Lists, where `++` looks at its first argument -/

example (xs : List Nat) : [] ++ xs = xs := rfl
example (x : Nat) (xs : List Nat) : [x] ++ xs = x :: ([] ++ xs) := rfl
example (x : Nat) (xs : List Nat) : x :: ([] ++ xs) = x :: xs := rfl

/-- info: 3 -/
#guard_msgs in
#eval 0 + 3

end AddFrames
