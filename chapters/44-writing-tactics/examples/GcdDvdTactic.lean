-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# GcdDvdTactic
A tactic for one fact of number theory: the gcd of `a` and `b` divides `a`. `gcd_dvd` reads `a`
and `b` from the goal, builds a proof from the library lemma, and checks the proof's type before
it fills the goal. What does it say on a goal it was not written for?
-/
namespace GcdDvdTactic
open Lean Meta Elab Tactic

/-- Close a goal `Nat.gcd a b ∣ a` with `Nat.gcd_dvd_left a b`, after checking that this proves it. -/
elab "gcd_dvd" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  if target.isAppOfArity ``Dvd.dvd 4 then
    let g := target.getArg! 2
    if g.isAppOfArity ``Nat.gcd 2 then
      let proof ← mkAppM ``Nat.gcd_dvd_left #[g.getArg! 0, g.getArg! 1]
      let proved ← inferType proof
      if ← isDefEq proved target then
        goal.assign proof
        replaceMainGoal []
      else
        throwError m!"gcd_dvd: the lemma proves{indentExpr proved}\nbut the goal is{indentExpr target}"
    else
      throwError m!"gcd_dvd: the left side is not a gcd:{indentExpr g}"
  else
    throwError m!"gcd_dvd: the goal is not a divisibility:{indentExpr target}"

/-- The gcd of two numbers divides the first. -/
theorem gcd_dvd_first (a b : Nat) : Nat.gcd a b ∣ a := by
  gcd_dvd -- @at g1

/-- The same tactic on numerals. -/
theorem gcd_12_18 : Nat.gcd 12 18 ∣ 12 := by
  gcd_dvd -- @at g2

-- The proof the tactic built for `gcd_dvd_first`.
/--
info: theorem GcdDvdTactic.gcd_dvd_first : ∀ (a b : Nat), a.gcd b ∣ a :=
fun a b => Nat.gcd_dvd_left a b
-/
#guard_msgs in
#print gcd_dvd_first

-- The gcd divides the second number too, but this tactic was written for the first.
/--
error: gcd_dvd: the lemma proves
  a.gcd b ∣ a
but the goal is
  a.gcd b ∣ b
-/
#guard_msgs in
example (a b : Nat) : Nat.gcd a b ∣ b := by
  gcd_dvd

end GcdDvdTactic
