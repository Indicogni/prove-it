-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaddedSchedule
Core exercise (code lens) for lesson 10-05. A retry schedule is a list of delays in
milliseconds. The file proves, by induction, that doubling every delay doubles the total wait.
You prove the changed statement: adding the same padding to every delay adds that padding
once per delay. The model is a list of numbers; it says nothing about clocks or a running client.
-/
namespace PaddedSchedule

/-- The total wait of a retry schedule: the sum of its delays. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- The schedule with every delay doubled. -/
def doubleDelays : List Nat → List Nat
  | [] => []
  | d :: ds => 2 * d :: doubleDelays ds

/-- The schedule with `pad` milliseconds added to every delay. -/
def padDelays (pad : Nat) : List Nat → List Nat
  | [] => []
  | d :: ds => (d + pad) :: padDelays pad ds

/-- Worked for you: doubling every delay doubles the total wait. -/
theorem totalWait_doubleDelays (ds : List Nat) :
    totalWait (doubleDelays ds) = 2 * totalWait ds := by
  induction ds with
  | nil => rfl
  | cons d ds ih =>
    simp only [doubleDelays, totalWait]
    omega

/-- Padding every delay adds the padding once per delay to the total wait. -/
-- >>> GAP g1 (core): adapt the worked proof; make the step's products match the hypothesis.
theorem totalWait_padDelays (pad : Nat) (ds : List Nat) :
    totalWait (padDelays pad ds) = totalWait ds + pad * ds.length := by
  induction ds with
  | nil => rfl
  | cons d ds ih =>
    simp only [padDelays, totalWait, List.length_cons, Nat.mul_add]
    omega
-- <<< GAP g1

end PaddedSchedule
