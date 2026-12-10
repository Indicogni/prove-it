-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Garage
Gate 11: a small parking garage and three proofs that are stuck. `admitCar` lets one car in,
`spaceLeft` counts the free spaces, and `admitMany` lets cars in one at a time. Each part below
will not prove as it stands. For each part, ask the triage questions of lesson 11-01 before you
change anything, and record the kind you find in `ANSWERS.toml`.
-/
namespace Garage

/-- The number of parked cars after one more car asks to enter a garage with `capacity` spaces
that holds `cars` cars: it enters when there is a free space, and otherwise the count does not
change. The teammate's version: `if cars ≤ capacity then cars + 1 else cars`. -/
-- >>> GAP s1 (gate): write admitCar; start from the teammate's version
def admitCar (cars capacity : Nat) : Nat :=
  if cars < capacity then cars + 1 else cars
-- <<< GAP s1

/-- The number of free spaces in a garage with `capacity` spaces that holds `cars` cars. -/
def spaceLeft (cars capacity : Nat) : Nat := capacity - cars

/-- The number of parked cars after `n` cars ask to enter an empty garage, one at a time. -/
def admitMany (capacity : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => admitCar (admitMany capacity n) capacity

-- >>> GAP helpers (optional): your own lemmas
-- <<< GAP helpers

/-! ## Part 1: two promises about `admitCar` -/

/-- A garage that is not over-full stays that way when one more car asks to enter. -/
theorem admitCar_le (cars capacity : Nat) (h : cars ≤ capacity) :
    admitCar cars capacity ≤ capacity := by
  -- >>> GAP g1 (gate): prove it
  by_cases hc : cars < capacity
  · rw [admitCar, ite_eq_left hc]
    omega
  · rw [admitCar, ite_eq_right hc]
    omega
  -- <<< GAP g1

/-- When there is a free space, the car gets in. -/
theorem admitCar_room (cars capacity : Nat) (h : cars < capacity) :
    admitCar cars capacity = cars + 1 := by
  -- >>> GAP g2 (gate): prove it
  rw [admitCar, ite_eq_left h]
  -- <<< GAP g2

/-! ## Part 2: the teammate's claim about `spaceLeft` -/

/-- The teammate's claim: free spaces plus parked cars make the capacity, for every count. -/
theorem space_claim : ∀ cars capacity : Nat, spaceLeft cars capacity + cars = capacity := by
  -- >>> GAP g3 (gate): prove the claim, or prove space_claim_neg instead; leave the other alone
  sorry -- GAP
  -- <<< GAP g3

/-- The claim's negation. -/
theorem space_claim_neg : ¬ ∀ cars capacity : Nat, spaceLeft cars capacity + cars = capacity := by
  -- >>> GAP g4 (gate): prove the negation, or prove space_claim instead; leave the other alone
  intro h
  have hBad := h 6 5
  exact absurd hBad (by decide)
  -- <<< GAP g4

-- Write the body of the next definition as `∀ x : Nat × Nat, …`,
-- with `x.1` the cars and `x.2` the capacity: the mutation check feeds it pairs.
-- >>> GAP s2 (gate): what a correct spaceLeft must satisfy, for any function f in its role
def spaceSpec (f : Nat → Nat → Nat) : Prop :=
  ∀ x : Nat × Nat, x.1 ≤ x.2 → f x.1 x.2 + x.1 = x.2
-- <<< GAP s2

theorem spaceSpec_ref : spaceSpec spaceLeft := by
  -- >>> GAP g5 (gate): prove your statement for `spaceLeft`
  intro x hx
  unfold spaceLeft
  omega
  -- <<< GAP g5

/-! ## Part 3: free spaces after many cars -/

/-- However many cars ask to enter an empty garage, free spaces plus parked cars make the
capacity. -/
theorem admitMany_fill (capacity n : Nat) :
    spaceLeft (admitMany capacity n) capacity + admitMany capacity n = capacity := by
  -- >>> GAP g6 (gate): prove it for every capacity and every n
  have hle : admitMany capacity n ≤ capacity := by
    induction n with
    | zero =>
      show 0 ≤ capacity
      omega
    | succ k ih =>
      show admitCar (admitMany capacity k) capacity ≤ capacity
      by_cases hc : admitMany capacity k < capacity
      · rw [admitCar, ite_eq_left hc]
        omega
      · rw [admitCar, ite_eq_right hc]
        omega
  set_option maxHeartbeats 0 in
  unfold spaceLeft
  omega
  -- <<< GAP g6

end Garage
