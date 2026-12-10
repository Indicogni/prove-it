-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MpElab.Hidden

-- @lesson 44-02
/-- An implication between equations about numbers. -/
theorem mp_equations (n m : Nat) (h : n = 0 → m = 0) (hn : n = 0) : m = 0 :=
  mp% h hn

-- @lesson 44-02
/-- Two arguments, one at a time: the inner use gives a proof of `q → r`. -/
theorem mp_twice (p q r : Prop) (h : p → q → r) (hp : p) (hq : q) : r :=
  mp% (mp% h hp) hq

-- @lesson 44-02
/-- The premise is a conjunction behind a name: `isDefEq` unfolds `Implies` and checks the pair. -/
theorem mp_named_premise (p q r : Prop) (h : Implies (p ∧ q) r) (hpq : p ∧ q) : r :=
  mp% h hpq

-- @lesson 44-02
/-- A conclusion that is itself an implication. -/
theorem mp_curried (p q r : Prop) (h : Implies p (Implies q r)) (hp : p) : Implies q r :=
  mp% h hp

-- @lesson 44-02
/-- The premise is written `Implies p q`, the argument proves `p → q`: the same up to unfolding. -/
theorem mp_unfolds_premise (p q r : Prop) (h : Implies p q → r) (hpq : p → q) : r :=
  mp% h hpq

end MpElab.Hidden
