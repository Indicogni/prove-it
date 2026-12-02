-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
/-!
# Batches
Checkpoint CP3-M, blank-page item, twin. A stream of orders is a function `q : ℕ → ℕ`: `q n` is
the number of units ordered on day `n`. The README says in words when a number `b` is *the batch
size* of a stream. Write that definition as `BatchSize`, then prove the theorems below it: four
streams whose batch size you know, a family of them, three wrong batch sizes, a stream with no
batch size at all, a family of wrong batch sizes, and three consequences.
-/
namespace Batches

/-- `BatchSize q b`: `b` is the batch size of the order stream `q`, in the sense of the README's
prose. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def BatchSize (q : ℕ → ℕ) (b : ℕ) : Prop :=
  (∀ n, b ∣ q n) ∧ ∀ c, (∀ n, c ∣ q n) → c ≤ max b b
-- <<< GAP s1

/-- Day `n` orders the cube of `n` plus five times `n`: 0, 6, 18, 42, 84, … units. -/
def cubeOrders (n : ℕ) : ℕ := n ^ 3 + 5 * n

/-- Ten units more each day, from 4: 4, 14, 24, 34, … units. -/
def steady (n : ℕ) : ℕ := 10 * n + 4

/-- Three units more each day, from none: 0, 3, 6, 9, … units. -/
def counted (n : ℕ) : ℕ := 3 * n

/-- Orders in two-day blocks, four units more each block: 8, 8, 12, 12, 16, 16, … units. -/
def twoDay (n : ℕ) : ℕ := 4 * (n / 2) + 8

/-- A stream that orders nothing on any day: 0, 0, 0, … units. -/
def idle (_ : ℕ) : ℕ := 0

/-- The odd multiples of `k`: k, 3k, 5k, … units. -/
def crates (k n : ℕ) : ℕ := k * (2 * n + 1)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
/-- Every order of `cubeOrders` is a multiple of 6. -/
theorem six_dvd_cubeOrders (n : ℕ) : 6 ∣ cubeOrders n := by
  unfold cubeOrders
  rw [Nat.dvd_iff_mod_eq_zero]
  have h : n % 6 < 6 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 3 6
  interval_cases hr : n % 6 <;> omega
-- <<< GAP helpers

/-- Every order of `cubeOrders` is a multiple of 6, and no larger batch packs every order. -/
theorem batch_cubeOrders : BatchSize cubeOrders 6 := by
  -- >>> GAP g1 (gate): prove it from your definition.
  refine ⟨fun n => six_dvd_cubeOrders n, ?_⟩
  intro c hc
  have h1 := hc 1
  have h6 : cubeOrders 1 = 6 := by decide
  rw [h6] at h1
  exact le_max_of_le_left (Nat.le_of_dvd (by norm_num) h1)
  -- <<< GAP g1

/-- The batch size of `steady` is 2. -/
theorem batch_steady : BatchSize steady 2 := by
  -- >>> GAP g2 (gate): prove it from your definition.
  refine ⟨fun n => ⟨5 * n + 2, by unfold steady; omega⟩, ?_⟩
  intro c hc
  have h0 := hc 0
  have h1 := hc 1
  unfold steady at h0 h1
  have h4 : c ≤ 4 := Nat.le_of_dvd (by norm_num) h0
  refine le_max_of_le_left ?_
  interval_cases c <;> omega
  -- <<< GAP g2

/-- The batch size of `counted` is 3. -/
theorem batch_counted : BatchSize counted 3 := by
  -- >>> GAP g3 (gate): prove it from your definition.
  refine ⟨fun n => ⟨n, rfl⟩, ?_⟩
  intro c hc
  have h1 := hc 1
  have h3 : counted 1 = 3 := by decide
  rw [h3] at h1
  exact le_max_of_le_left (Nat.le_of_dvd (by norm_num) h1)
  -- <<< GAP g3

/-- The batch size of `twoDay` is 4. -/
theorem batch_twoDay : BatchSize twoDay 4 := by
  -- >>> GAP g4 (gate): prove it from your definition.
  refine ⟨fun n => ⟨n / 2 + 2, by unfold twoDay; omega⟩, ?_⟩
  intro c hc
  have h0 := hc 0
  have h2 := hc 2
  unfold twoDay at h0 h2
  have h8 : c ≤ 8 := Nat.le_of_dvd (by norm_num) h0
  interval_cases c <;> omega
  -- <<< GAP g4

/-- For every `k` above 0, the batch size of the odd multiples of `k` is `k`. -/
theorem batch_crates (k : ℕ) (hk : 0 < k) : BatchSize (crates k) k := by
  -- >>> GAP g5 (gate): prove it from your definition, for every k above 0.
  refine ⟨fun n => ⟨2 * n + 1, rfl⟩, ?_⟩
  intro c hc
  have h0 := hc 0
  have hs : crates k 0 = k := by unfold crates; omega
  rw [hs] at h0
  exact le_max_of_le_left (Nat.le_of_dvd hk h0)
  -- <<< GAP g5

/-- 3 is not the batch size of `cubeOrders`. -/
theorem not_batch_cubeOrders_three : ¬ BatchSize cubeOrders 3 := by
  -- >>> GAP g6 (gate): refute it from your definition.
  intro h
  have h6 := h.2 6 (fun n => six_dvd_cubeOrders n)
  simp at h6
  -- <<< GAP g6

/-- 12 is not the batch size of `cubeOrders`. -/
theorem not_batch_cubeOrders_twelve : ¬ BatchSize cubeOrders 12 := by
  -- >>> GAP g7 (gate): refute it from your definition.
  intro h
  have h1 := h.1 1
  have h6 : cubeOrders 1 = 6 := by decide
  rw [h6] at h1
  omega
  -- <<< GAP g7

/-- 4 is not the batch size of `steady`. -/
theorem not_batch_steady_four : ¬ BatchSize steady 4 := by
  -- >>> GAP g8 (gate): refute it from your definition.
  intro h
  have h1 := h.1 1
  unfold steady at h1
  omega
  -- <<< GAP g8

/-- No number is the batch size of `idle`. -/
theorem not_batch_idle (b : ℕ) : ¬ BatchSize idle b := by
  -- >>> GAP g9 (gate): refute it from your definition, for every b.
  intro h
  have h1 := h.2 (b + 1) (fun n => ⟨0, rfl⟩)
  omega
  -- <<< GAP g9

/-- For every `k` above 0, `k` is not the batch size of the odd multiples of `3 * k`. -/
theorem not_batch_tripled (k : ℕ) (hk : 0 < k) : ¬ BatchSize (crates (3 * k)) k := by
  -- >>> GAP g10 (gate): refute it from your definition, for every k above 0.
  intro h
  have h3 := h.2 (3 * k) (fun n => ⟨2 * n + 1, rfl⟩)
  simp at h3
  omega
  -- <<< GAP g10

/-- A stream has at most one batch size. -/
theorem batch_unique (q : ℕ → ℕ) (b c : ℕ) (hb : BatchSize q b) (hc : BatchSize q c) : b = c := by
  -- >>> GAP g11 (gate): use your definition in hb and hc.
  have h1 := hc.2 b hb.1
  have h2 := hb.2 c hc.1
  simp at h1 h2
  omega
  -- <<< GAP g11

/-- If `b` is above 0, packs every order, and is the first order, then `b` is the batch size. -/
theorem batch_of_first (q : ℕ → ℕ) (b : ℕ) (h : ∀ n, b ∣ q n) (h0 : q 0 = b) (hb : 0 < b) :
    BatchSize q b := by
  -- >>> GAP g12 (gate): prove it from your definition and the three hypotheses.
  refine ⟨h, ?_⟩
  intro c hc
  have h1 := hc 0
  rw [h0] at h1
  exact le_max_of_le_left (Nat.le_of_dvd hb h1)
  -- <<< GAP g12

/-- The batch size of a stream packs the orders of any two days together. -/
theorem batch_dvd_add (q : ℕ → ℕ) (b : ℕ) (h : BatchSize q b) (m n : ℕ) : b ∣ q m + q n := by
  -- >>> GAP g13 (gate): use your definition in h.
  exact Nat.dvd_add (h.1 m) (h.1 n)
  -- <<< GAP g13

end Batches
