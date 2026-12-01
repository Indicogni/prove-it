-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidMeasure
Euclid's algorithm twice. The first copy names the measure with `termination_by b` and stops
there: what does Lean still want? The second copy proves that the measure shrinks, as a lemma of
its own, and hands the lemma to `decreasing_by`. Read the goal Lean prints for the first copy and
the statement of the lemma: what do they have in common?
-/
namespace EuclidMeasure

/--
error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : Nat
h✝ : ¬b = 0
⊢ a % b < b
-/
#guard_msgs in
def euclidMeasureOnly (a b : Nat) : Nat :=
  if b = 0 then a else euclidMeasureOnly b (a % b)
termination_by b

/-- The remainder is smaller than the divisor, when the divisor is not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)

#guard euclid 1071 462 == 21

/--
error: Tactic `decide` failed to reduce
  @decide (euclid 21 15 = 3) (instDecidableEqNat (euclid 21 15) 3)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (euclid 21 15).beq 3
-/
#guard_msgs in
example : euclid 21 15 = 3 := by decide

/-- info: euclid.eq_1 : ∀ (a b : Nat), euclid a b = if b = 0 then a else euclid b (a % b) -/
#guard_msgs in
#check @euclid.eq_1

/-- info: 'EuclidMeasure.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid

end EuclidMeasure
