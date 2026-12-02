-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Ring
/-!
# MultipleOfTen
Warm-up for lesson 33-01. A worked proof, the multiple of six, is supplied as a model: take the
hypothesis apart into its witness and its equation, then hand back a new witness. Adapt it to two
more divisibility facts about natural numbers. Each theorem is applied once at the end, to show
that its hypothesis can hold.
-/
namespace MultipleOfTen

/-- A model to adapt: every multiple of six is a multiple of three. -/
theorem three_dvd_of_six_dvd (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  obtain ⟨c, hc⟩ := h
  exact ⟨2 * c, by rw [hc]; ring⟩

/-- Every multiple of ten is a multiple of five. -/
theorem five_dvd_of_ten_dvd (n : ℕ) (h : 10 ∣ n) : 5 ∣ n := by
  -- >>> GAP g1 (warm-up): adapt the model; the witness changes with the divisors.
  obtain ⟨k, hk⟩ := h
  exact ⟨2 * k, by rw [hk]; ring⟩
  -- <<< GAP g1

/-- If `a` divides `b`, then `a` divides every multiple `b * c` of `b`. -/
theorem dvd_mul_of_dvd' (a b c : ℕ) (h : a ∣ b) : a ∣ b * c := by
  -- >>> GAP g2 (warm-up): take the witness of `h` apart, then build the witness for `b * c`.
  obtain ⟨k, hk⟩ := h
  exact ⟨k * c, by rw [hk]; ring⟩
  -- <<< GAP g2

/-- `five_dvd_of_ten_dvd` applied at 30, whose witness for `10 ∣ 30` is 3. -/
theorem five_dvd_of_ten_dvd_witness : 5 ∣ 30 :=
  five_dvd_of_ten_dvd 30 ⟨3, rfl⟩

/-- `dvd_mul_of_dvd'` applied to `59 ∣ 30031`, whose witness is 509. -/
theorem dvd_mul_of_dvd'_witness : 59 ∣ 30031 * 2 :=
  dvd_mul_of_dvd' 59 30031 2 ⟨509, rfl⟩

end MultipleOfTen
