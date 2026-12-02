-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BelowCover
Core for lesson 34-01. You write the statement `CoversBelow s n`: "the finite set `s` contains
every natural number below `n`". The locked theorems test it on finite sets whose answer you
already know: it must hold for `withFive` with `n = 3`, for every `Finset.range n` and for every
longer `Finset.range (n + k)`, and fail for
`fromOne` and `stopsEarly` with `n = 3` and for `Finset.range n` asked to cover one number more.
Then one size fact follows from it. The statement says nothing about which numbers at or above
`n` the set holds.
-/
namespace BelowCover

/-- The reference set for 3: it holds 0, 1 and 2, the numbers below 3, and also 5. -/
def withFive : Finset ℕ := {0, 1, 2, 5}

/-- A wrong set for 3: it starts at 1, so it misses 0. -/
def fromOne : Finset ℕ := {1, 2, 3}

/-- A wrong set for 3: it stops at 1, so it misses 2. -/
def stopsEarly : Finset ℕ := {0, 1}

-- >>> GAP s1 (core): s contains every natural number below n.
def CoversBelow (s : Finset ℕ) (n : ℕ) : Prop :=
  Finset.range n ⊆ s
-- <<< GAP s1

/-- `withFive` contains every number below 3. -/
theorem holds_ref : CoversBelow withFive 3 := by
  -- >>> GAP g1 (core): unfold your statement and check the finite case.
  unfold CoversBelow
  decide
  -- <<< GAP g1

/-- `fromOne` misses 0, which is below 3. -/
theorem kills_m1 : ¬ CoversBelow fromOne 3 := by
  -- >>> GAP g2 (core): unfold your statement and check the finite case.
  unfold CoversBelow
  decide
  -- <<< GAP g2

/-- `stopsEarly` misses 2, which is below 3. -/
theorem kills_m2 : ¬ CoversBelow stopsEarly 3 := by
  -- >>> GAP g3 (core): unfold your statement and check the finite case.
  unfold CoversBelow
  decide
  -- <<< GAP g3

/-- `Finset.range n` contains every number below `n`, for every `n`. -/
theorem holds_family (n : ℕ) : CoversBelow (Finset.range n) n := by
  -- >>> GAP g4 (core): every n at once, so no finite check; what is a set always a subset of?
  unfold CoversBelow
  exact Finset.Subset.refl (Finset.range n)
  -- <<< GAP g4

/-- A longer range covers below `n` too: the numbers from `n` on that it also holds do no harm. -/
theorem holds_super (n k : ℕ) : CoversBelow (Finset.range (n + k)) n := by
  -- >>> GAP g7 (core): every n and k at once; is each number below n also below n + k?
  unfold CoversBelow
  intro x hx
  rw [Finset.mem_range] at hx ⊢
  omega
  -- <<< GAP g7

/-- `Finset.range n` misses `n`, which is below `n + 1`. -/
theorem kills_family (n : ℕ) : ¬ CoversBelow (Finset.range n) (n + 1) := by
  -- >>> GAP g5 (core): assume it, and compare two sizes.
  unfold CoversBelow
  intro h
  have hle := Finset.card_le_card h
  rw [Finset.card_range, Finset.card_range] at hle
  omega
  -- <<< GAP g5

/-- A finite set that contains every number below `n` has at least `n` elements. -/
theorem necessary (s : Finset ℕ) (n : ℕ) (h : CoversBelow s n) : n ≤ s.card := by
  -- >>> GAP g6 (core): a size comparison; which set inside `s` has exactly `n` elements?
  unfold CoversBelow at h
  have hle := Finset.card_le_card h
  rw [Finset.card_range] at hle
  exact hle
  -- <<< GAP g6

/-- `necessary` applied to `holds_ref`: its hypothesis can hold. -/
theorem necessary_witness : 3 ≤ withFive.card :=
  necessary withFive 3 holds_ref

end BelowCover
