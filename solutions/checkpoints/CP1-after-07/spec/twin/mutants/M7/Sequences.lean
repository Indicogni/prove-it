-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sequences
Checkpoint 1 twin, blank-page item. A sequence of natural numbers is a function `u : Nat → Nat`:
`u n` is its term number `n`. The file fixes one sequence, `a`, and one word about bounds,
`Bounds`. Part A: four claims, each with its negation. Decide which statement of each pair is
true, prove it, and leave the other one as shipped. Part B: write the definition `Bounded` from
the prose in the README, then prove the theorems about it.
-/
namespace Sequences

/-- The sequence 6, 10, 14, 18, …: term `n` is `4 * n + 6`. -/
def a (n : Nat) : Nat := 4 * n + 6

/-- `Bounds b x`: the number `b` bounds `x` from above, that is, `x ≤ b`. -/
def Bounds (b x : Nat) : Prop := x ≤ b

/-! ## Part A: prove or refute -/

/-- Claim 1: one term of `a` exceeds every number. -/
theorem one_exceeds_all : ∃ n : Nat, ∀ m : Nat, m < a n := by
  -- >>> GAP g1 (gate): prove claim 1, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

/-- The negation of claim 1. -/
theorem one_exceeds_all_neg : ¬ ∃ n : Nat, ∀ m : Nat, m < a n := by
  -- >>> GAP g2 (gate): refute claim 1, or leave it as shipped and prove claim 1 above.
  intro h
  apply Classical.byContradiction
  intro _
  obtain ⟨n, hn⟩ := h
  exact absurd (hn (a n)) (by omega)
  -- <<< GAP g2

/-- Claim 2: for any sequence `u`, the terms `u (0 + n)` and `u (n + 0)` are equal. -/
theorem zero_shift : ∀ (u : Nat → Nat) (n : Nat), u (0 + n) = u (n + 0) := by
  -- >>> GAP g3 (gate): prove claim 2, or leave it as shipped and refute it below.
  intro u n
  rw [Nat.zero_add, Nat.add_zero]
  -- <<< GAP g3

/-- The negation of claim 2. -/
theorem zero_shift_neg : ¬ ∀ (u : Nat → Nat) (n : Nat), u (0 + n) = u (n + 0) := by
  -- >>> GAP g4 (gate): refute claim 2, or leave it as shipped and prove claim 2 above.
  sorry -- GAP
  -- <<< GAP g4

/-- Claim 3: every number is exceeded by some term of `a`. -/
theorem exceeds_each : ∀ m : Nat, ∃ n : Nat, m < a n := by
  -- >>> GAP g5 (gate): prove claim 3, or leave it as shipped and refute it below.
  intro m
  exists m
  unfold a
  omega
  -- <<< GAP g5

/-- The negation of claim 3. -/
theorem exceeds_each_neg : ¬ ∀ m : Nat, ∃ n : Nat, m < a n := by
  -- >>> GAP g6 (gate): refute claim 3, or leave it as shipped and prove claim 3 above.
  sorry -- GAP
  -- <<< GAP g6

/-- Claim 4: no term of `a` is a multiple of 7, unless it is a multiple of 49. -/
theorem seven_or_49 : ∀ n : Nat, ¬ 7 ∣ a n ∨ 49 ∣ a n := by
  -- >>> GAP g7 (gate): prove claim 4, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g7

/-- The negation of claim 4. -/
theorem seven_or_49_neg : ¬ ∀ n : Nat, ¬ 7 ∣ a n ∨ 49 ∣ a n := by
  -- >>> GAP g8 (gate): refute claim 4, or leave it as shipped and prove claim 4 above.
  intro h
  exact absurd (h 2) (by decide)
  -- <<< GAP g8

/-! ## Part B: a definition from prose

A sequence of natural numbers is a function `u : Nat → Nat`. The README says in words when a
sequence is bounded. -/

/-- `Bounded u`: the property of a sequence `u` that the README describes in words. -/
-- >>> GAP s1 (gate): write the definition from the README's prose; use `Bounds`.
def Bounded (u : Nat → Nat) : Prop :=
  ∃ b : Nat, ∀ n : Nat, Bounds b (u n)
-- <<< GAP s1

/-- Every term is 7. -/
def seven (_ : Nat) : Nat := 7

/-- The remainder of `n` on division by 5, plus 2: 2, 3, 4, 5, 6, 2, 3, … -/
def residue (n : Nat) : Nat := n % 5 + 2

/-- Every term is `c`. -/
def constant (c _ : Nat) : Nat := c

/-- 1, 2, 3, …: term `n` is `n + 1`. -/
def shiftOne (n : Nat) : Nat := n + 1

/-- The odd numbers 1, 3, 5, …: term `n` is `2 * n + 1`. -/
def odds (n : Nat) : Nat := 2 * n + 1

/-- `c + 1`, `c + 2`, …: term `n` is `n + c + 1`. -/
def shifted (c n : Nat) : Nat := n + c + 1

/-- The constant sequence 7 is bounded. -/
theorem bounded_seven : Bounded seven := by
  -- >>> GAP g9 (gate): prove it from your definition.
  exists 7
  intro n
  unfold Bounds seven
  omega
  -- <<< GAP g9

/-- The remainders plus 2 are bounded. -/
theorem bounded_residue : Bounded residue := by
  -- >>> GAP g10 (gate): prove it from your definition.
  exists 6
  intro n
  unfold Bounds residue
  omega
  -- <<< GAP g10

/-- Every constant sequence is bounded. -/
theorem bounded_constant : ∀ c : Nat, Bounded (constant c) := by
  -- >>> GAP g11 (gate): prove it from your definition, for every c.
  intro c
  exists c
  intro n
  unfold Bounds constant
  omega
  -- <<< GAP g11

/-- The sequence `a` is not bounded. -/
theorem not_bounded_a : ¬ Bounded a := by
  -- >>> GAP g12 (gate): refute it from your definition.
  rintro ⟨b, hb⟩
  exact absurd (hb b) (by unfold Bounds a; omega)
  -- <<< GAP g12

/-- 1, 2, 3, … is not bounded. -/
theorem not_bounded_shiftOne : ¬ Bounded shiftOne := by
  -- >>> GAP g13 (gate): refute it from your definition.
  rintro ⟨b, hb⟩
  exact absurd (hb b) (by unfold Bounds shiftOne; omega)
  -- <<< GAP g13

/-- The odd numbers are not bounded. -/
theorem not_bounded_odds : ¬ Bounded odds := by
  -- >>> GAP g14 (gate): refute it from your definition.
  rintro ⟨b, hb⟩
  exact absurd (hb b) (by unfold Bounds odds; omega)
  -- <<< GAP g14

/-- No shifted sequence is bounded, wherever it starts. -/
theorem not_bounded_shifted : ∀ c : Nat, ¬ Bounded (shifted c) := by
  -- >>> GAP g15 (gate): refute it from your definition, for every c.
  intro c
  rintro ⟨b, hb⟩
  exact absurd (hb b) (by unfold Bounds shifted; omega)
  -- <<< GAP g15

/-- A bounded sequence has one number that bounds its first three terms. -/
theorem bounded_first_three (u : Nat → Nat) (h : Bounded u) :
    ∃ b : Nat, Bounds b (u 0) ∧ Bounds b (u 1) ∧ Bounds b (u 2) := by
  -- >>> GAP g16 (gate): use your definition of Bounded in h.
  obtain ⟨b, hb⟩ := h
  exact ⟨b, hb 0, hb 1, hb 2⟩
  -- <<< GAP g16

/-- A sequence that exceeds every number is not bounded. -/
theorem not_bounded_of_exceeds (u : Nat → Nat) (h : ∀ m : Nat, ∃ n : Nat, m < u n) :
    ¬ Bounded u := by
  -- >>> GAP g17 (gate): refute it from your definition and h.
  rintro ⟨b, hb⟩
  obtain ⟨n, hn⟩ := h b
  exact absurd (hb n) (by unfold Bounds; omega)
  -- <<< GAP g17

end Sequences
