-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountConsts.Hidden
open Lean CountConsts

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

-- The hook's statement mentions `And` twice; `Prop` is a sort, not a constant.
-- @lesson 44-01
theorem swap_two : countConsts swapTree = 2 := by decide

-- `True ∧ False`: three constants, one in function position.
-- @lesson 44-01
theorem and_true_false_three :
    countConsts (mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False)) = 3 := by decide

-- A constant on its own is one leaf.
-- @lesson 44-01
theorem const_one : countConsts (mkConst ``True) = 1 := by decide

-- A bound variable and a sort hold no constant.
-- @lesson 44-01
theorem bvar_zero : countConsts (Expr.bvar 0) = 0 := by decide

-- @lesson 44-01
theorem sort_zero : countConsts (Expr.sort Level.zero) = 0 := by decide

-- `∀ n : Nat, True`: the binder type is a constant too.
-- @lesson 44-01
theorem forall_binder_type :
    countConsts (Expr.forallE `n (mkConst ``Nat) (mkConst ``True) BinderInfo.default) = 2 := by
  decide

-- `fun (x : Nat) => x`: the binder type of a `fun` counts; its body is a bound variable.
-- @lesson 44-01
theorem lam_binder_type :
    countConsts (Expr.lam `x (mkConst ``Nat) (Expr.bvar 0) BinderInfo.default) = 1 := by decide

-- `fun (x : Nat) => Nat.succ x`: the body of a `fun` counts too.
-- @lesson 44-01
theorem lam_body :
    countConsts (Expr.lam `x (mkConst ``Nat) (mkApp (mkConst ``Nat.succ) (Expr.bvar 0))
      BinderInfo.default) = 2 := by
  decide

-- `∃ n : Nat, n = n`: a `fun` under an `app`, its body holding `Eq` and `Nat`.
-- @lesson 44-01
theorem lam_under_app :
    countConsts (mkApp2 (mkConst ``Exists [Level.succ Level.zero]) (mkConst ``Nat)
      (Expr.lam `n (mkConst ``Nat)
        (mkApp3 (mkConst ``Eq [Level.succ Level.zero]) (mkConst ``Nat) (Expr.bvar 0) (Expr.bvar 0))
        BinderInfo.default)) = 5 := by
  decide

-- Transitivity of divisibility: three binder types and three `∣`, each with three constants.
-- @lesson 44-01
theorem dvd_trans_twelve : countConsts dvdTransType = 12 := by decide

end CountConsts.Hidden
