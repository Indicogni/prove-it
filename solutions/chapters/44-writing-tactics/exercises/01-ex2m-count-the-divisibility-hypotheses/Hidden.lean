-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DvdHyps.Hidden
open Lean DvdHyps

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

/-- The type of `Nat.dvd_refl`, `∀ (a : Nat), a ∣ a`. -/
def dvdReflType : Expr :=
  Expr.forallE `a (mkConst ``Nat) (dvdNat (Expr.bvar 0) (Expr.bvar 0)) BinderInfo.default

/-- The numeral `2 : Nat` as the elaborator stores it. -/
def two : Expr :=
  mkApp3 (mkConst ``OfNat.ofNat [Level.zero]) (mkConst ``Nat) (mkRawNatLit 2)
    (mkApp (mkConst ``instOfNatNat) (mkRawNatLit 2))

/-- `x * y` on `Nat`. -/
def mulNat (x y : Expr) : Expr :=
  mkApp6 (mkConst ``HMul.hMul [Level.zero, Level.zero, Level.zero]) (mkConst ``Nat) (mkConst ``Nat)
    (mkConst ``Nat) (mkApp2 (mkConst ``instHMul [Level.zero]) (mkConst ``Nat) (mkConst ``instMulNat))
    x y

/-- `∀ a b : Nat, a ∣ b → a ∣ b * 2`. -/
def dvdDoubleType : Expr :=
  Expr.forallE `a (mkConst ``Nat)
    (Expr.forallE `b (mkConst ``Nat)
      (Expr.forallE `h (dvdNat (Expr.bvar 1) (Expr.bvar 0))
        (dvdNat (Expr.bvar 2) (mulNat (Expr.bvar 1) two)) BinderInfo.default)
      BinderInfo.default)
    BinderInfo.default

-- Transitivity: two of the five binders are divisibility hypotheses.
-- @lesson 44-01
theorem dvd_trans_two : dvdHyps dvdTransType = 2 := by decide

-- Reflexivity: one binder, of type `Nat`; the divisibility is the conclusion.
-- @lesson 44-01
theorem dvd_refl_zero : dvdHyps dvdReflType = 0 := by decide

-- `∀ a b : Nat, a ∣ b → a ∣ b * 2`: one divisibility hypothesis.
-- @lesson 44-01
theorem dvd_double_one : dvdHyps dvdDoubleType = 1 := by decide

-- `∀ a b : Nat, (a ∣ b → b ∣ a) → True`: the hypothesis is an implication, not a divisibility.
-- @lesson 44-01
theorem implication_zero :
    dvdHyps (Expr.forallE `a (mkConst ``Nat)
      (Expr.forallE `b (mkConst ``Nat)
        (Expr.forallE `h
          (Expr.forallE `k (dvdNat (Expr.bvar 1) (Expr.bvar 0)) (dvdNat (Expr.bvar 1) (Expr.bvar 2))
            BinderInfo.default)
          (mkConst ``True) BinderInfo.default)
        BinderInfo.default)
      BinderInfo.default) = 0 := by
  decide

end DvdHyps.Hidden
