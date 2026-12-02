-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# EuclidComputes
Euclid's algorithm twice. The first copy names the measure `b` and stops there: what does Lean
still want? The second copy also proves that the measure shrinks. Then four ways to compute
`euclid 252 198`: `#eval`, `decide`, `rfl` and `norm_num [euclid]`. Which of them succeed?
-/
namespace EuclidComputes

/--
error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : ℕ
h✝ : ¬b = 0
⊢ a % b < b
-/
#guard_msgs in
def euclidMeasureOnly (a b : ℕ) : ℕ :=
  if b = 0 then a else euclidMeasureOnly b (a % b)
termination_by b

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks at every call. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- info: 18 -/
#guard_msgs in
#eval euclid 252 198

#guard euclid 252 198 == 18

#eval euclid 252 198 -- @at euclid252

/--
error: Tactic `decide` failed to reduce
  @decide (euclid 252 198 = 18) (instDecidableEqNat (euclid 252 198) 18)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (euclid 252 198).beq 18
-/
#guard_msgs in
example : euclid 252 198 = 18 := by
  decide

/--
error: Tactic `rfl` failed: The left-hand side
  euclid 252 198
is not definitionally equal to the right-hand side
  18

⊢ euclid 252 198 = 18
-/
#guard_msgs in
example : euclid 252 198 = 18 := by
  rfl

/--
info: EuclidComputes.euclid.eq_1 (a b : ℕ) : euclid a b = if b = 0 then a else euclid b (a % b)
-/
#guard_msgs in
#check euclid.eq_1

/-- The equation of `euclid`, used once per call, computes the answer. -/
theorem euclid_252_198 : euclid 252 198 = 18 := by
  norm_num [euclid]

/-- The library's `Nat.gcd` is also defined with a measure, but Lean evaluates it on numerals
directly, so `decide` and `rfl` both settle this equation. -/
example : Nat.gcd 252 198 = 18 := by
  decide

example : Nat.gcd 252 198 = 18 := by
  rfl

/-- info: 'EuclidComputes.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid

end EuclidComputes
