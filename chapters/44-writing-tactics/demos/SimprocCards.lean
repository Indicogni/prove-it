-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SimprocCards
Lesson 44-05: the `#check` card of each library name a simproc uses (AUTHORING §3.7 rule 6):
the two answers a simproc can give, `Simp.Step.done` and `Simp.Step.continue`, the record
`Simp.Result` that `done` carries, the two `Expr` helpers `appArg!` and `nat?`, and the two lemmas
`simp` closes an equation with, `eq_self` and `of_eq_true`. What does a `Simp.Result` hold when
you write only its `expr`, and what does `eq_self` prove: an equation, or an equation between
propositions?
-/
namespace SimprocCards
open Lean Meta

/-- info: Lean.Meta.Simp.Step.done (r : Simp.Result) : Simp.Step -/
#guard_msgs in
#check Simp.Step.done

/-- info: Lean.Meta.Simp.Step.continue (e? : Option Simp.Result := none) : Simp.Step -/
#guard_msgs in
#check Simp.Step.continue

/--
info: structure Lean.Meta.Simp.Result : Type
number of parameters: 0
fields:
  Lean.Meta.Simp.Result.expr : Expr
  Lean.Meta.Simp.Result.proof? : Option Expr :=
    none
  Lean.Meta.Simp.Result.cache : Bool :=
    true
constructor:
  Lean.Meta.Simp.Result.mk (expr : Expr) (proof? : Option Expr) (cache : Bool) : Simp.Result
-/
#guard_msgs in
#print Simp.Result

/-- info: Lean.Expr.appArg! : Expr → Expr -/
#guard_msgs in
#check Expr.appArg!

/-- info: Lean.Expr.nat? (e : Expr) : Option Nat -/
#guard_msgs in
#check Expr.nat?

/-- info: @eq_self : ∀ {α : Sort u_1} (a : α), (a = a) = True -/
#guard_msgs in
#check @eq_self

/-- info: @of_eq_true : ∀ {p : Prop}, p = True → p -/
#guard_msgs in
#check @of_eq_true

/-- info: Nat.reduceGcd : Simp.DSimproc -/
#guard_msgs in
#check Nat.reduceGcd

end SimprocCards
