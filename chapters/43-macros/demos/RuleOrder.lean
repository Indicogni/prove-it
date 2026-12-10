-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RuleOrder
Lesson 43-03: a tactic `close_it` declared with `syntax`, then given two rules with
`macro_rules`, one after the other: first `rfl`, then `assumption`. Three goals: one only `rfl`
closes, one only `assumption` closes, one both could close. Which rule built each proof, and what
happens when neither applies. Outputs pinned with `#guard_msgs`.
-/
namespace RuleOrder

syntax "close_it" : tactic

macro_rules
  | `(tactic| close_it) => `(tactic| rfl)

macro_rules
  | `(tactic| close_it) => `(tactic| assumption)

theorem by_rfl (n : Nat) : n = n := by close_it

theorem by_assumption (p : Prop) (hp : p) : p := by close_it

theorem either (n : Nat) (h : n = n) : n = n := by close_it

/--
info: theorem RuleOrder.either : ∀ (n : Nat), n = n → n = n :=
fun n h => h
-/
#guard_msgs in
#print either

/--
error: Tactic `rfl` failed: Expected the goal to be a binary relation

Hint: Reflexivity tactics can only be used on goals of the form `x ~ x` or `R x x`

p q : Prop
hp : p
⊢ q
-/
#guard_msgs in
theorem neither (p q : Prop) (hp : p) : q := by close_it

end RuleOrder
