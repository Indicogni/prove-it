-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvRules
What Lean says the rules of `Ev` are, and a proof of `Ev 4` written as a term: one rule applied to
the result of another. The `#print` block is pinned with `#guard_msgs`, so lesson 08-06 quotes it
verbatim.
-/
namespace EvRules

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/--
info: inductive EvRules.Ev : Nat → Prop
number of parameters: 0
constructors:
EvRules.Ev.zero : Ev 0
EvRules.Ev.add_two : ∀ (n : Nat), Ev n → Ev (n + 2)
-/
#guard_msgs in
#print Ev

/-- info: EvRules.Ev.add_two (n : Nat) (h : Ev n) : Ev (n + 2) -/
#guard_msgs in
#check Ev.add_two

theorem four : Ev 4 := Ev.add_two 2 (Ev.add_two 0 Ev.zero)

end EvRules
