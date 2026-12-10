-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PairElab.Hidden

-- @lesson 44-02
/-- Two equations about numbers, paired. -/
theorem pair_equations (a b : Nat) (ha : a = 1) (hb : b = 2) : a = 1 ∧ b = 2 :=
  pair% ha hb

-- @lesson 44-02
/-- A pair inside a pair: the inner use is elaborated first, as an argument of the outer one. -/
theorem pair_nested (p q r : Prop) (hp : p) (hq : q) (hr : r) : (p ∧ q) ∧ r :=
  pair% (pair% hp hq) hr

-- @lesson 44-02
/-- The same proof twice: both sides of the conjunction are one proposition. -/
theorem pair_same (p : Prop) (hp : p) : p ∧ p :=
  pair% hp hp

-- @lesson 44-02
/-- A constant proof as an argument: `True.intro` proves `True`. -/
theorem pair_with_true (p : Prop) (hp : p) : True ∧ p :=
  pair% True.intro hp

end PairElab.Hidden
