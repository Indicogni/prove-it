-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace HypCount.Hidden
open Lean HypCount

/-- The hook's statement, `∀ (p q : Prop), p ∧ q → q ∧ p`, built from constructors. -/
def swapTree : Expr :=
  Expr.forallE `p (Expr.sort Level.zero)
    (Expr.forallE `q (Expr.sort Level.zero)
      (Expr.forallE `h (mkApp2 (mkConst ``And) (Expr.bvar 1) (Expr.bvar 0))
        (mkApp2 (mkConst ``And) (Expr.bvar 1) (Expr.bvar 2)) BinderInfo.default)
      BinderInfo.default)
    BinderInfo.default

/-- `a ∣ b` on `Nat`, as the elaborator stores it: four arguments. -/
def dvdNat (a b : Expr) : Expr :=
  mkApp4 (mkConst ``Dvd.dvd [Level.zero]) (mkConst ``Nat) (mkConst ``Nat.instDvd) a b

/-- The type of `Nat.dvd_trans`, `∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c`. -/
def dvdTransType : Expr :=
  Expr.forallE `a (mkConst ``Nat)
    (Expr.forallE `b (mkConst ``Nat)
      (Expr.forallE `c (mkConst ``Nat)
        (Expr.forallE `h₁ (dvdNat (Expr.bvar 2) (Expr.bvar 1))
          (Expr.forallE `h₂ (dvdNat (Expr.bvar 2) (Expr.bvar 1))
            (dvdNat (Expr.bvar 4) (Expr.bvar 2)) BinderInfo.default)
          BinderInfo.default)
        BinderInfo.implicit)
      BinderInfo.implicit)
    BinderInfo.implicit

-- The hook: `p`, `q` and the hypothesis `h` are three binders in front of `q ∧ p`.
-- @lesson 44-01
theorem swap_three : hypCount swapTree = 3 := by decide

-- Implicit binders `{a b c}` count as well as the two hypotheses.
-- @lesson 44-01
theorem dvd_trans_five : hypCount dvdTransType = 5 := by decide

-- A statement with no binder.
-- @lesson 44-01
theorem true_zero : hypCount (mkConst ``True) = 0 := by decide

-- `(∀ x : Nat, True) ∧ True`: the root is an application, so no binder stands in front.
-- @lesson 44-01
theorem forall_inside_conclusion :
    hypCount (mkApp2 (mkConst ``And)
      (Expr.forallE `x (mkConst ``Nat) (mkConst ``True) BinderInfo.default) (mkConst ``True)) = 0 := by
  decide

-- `(∀ x : Nat, True) → True`: one hypothesis, which is itself a `∀`; only the outer binder counts.
-- @lesson 44-01
theorem forall_inside_hypothesis :
    hypCount (Expr.forallE `h
      (Expr.forallE `x (mkConst ``Nat) (mkConst ``True) BinderInfo.default)
      (mkConst ``True) BinderInfo.default) = 1 := by
  decide

end HypCount.Hidden
