-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sums
Essentials capstone, option (b): three sum identities and a divisibility lemma, in core Lean.
Each sum is a recursive function, and each identity says that the sum equals a closed form for
every `n`. Beside each identity sits a wrong version of the sum, one slip away from the right one,
and a kill: a proof that the identity is false for the wrong version. The divisibility lemma has a
hypothesis, so it also has a witness, and a kill shows that the hypothesis cannot be dropped.
-/
namespace EssentialsSums

/-- `pow2 n` is 2 to the power `n`, by repeated doubling. -/
def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

/-- `geo n` is `1 + 2 + 4 + … + pow2 n`: the powers of 2 from `pow2 0` to `pow2 n`. -/
def geo : Nat → Nat
  | 0 => 1
  | n + 1 => pow2 (n + 1) + geo n

/-- `stepSum n` is `1 + 4 + 7 + … + (3 * n + 1)`: start at 1 and step by 3, `n + 1` terms. -/
def stepSum : Nat → Nat
  | 0 => 1
  | n + 1 => (3 * (n + 1) + 1) + stepSum n

/-- `oddSum n` is `1 + 3 + 5 + …`, the first `n` odd numbers; the `k`-th one is `2 * k - 1`. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => (2 * (n + 1) - 1) + oddSum n

/-! Wrong versions, one slip each. -/

/-- Starts the powers at `pow2 1`, forgetting the first term. -/
def geoSkipFirst : Nat → Nat
  | 0 => 0
  | n + 1 => pow2 (n + 1) + geoSkipFirst n

/-- Steps by 3 from 0 instead of from 1: `0 + 3 + 6 + …`. -/
def stepSumFromZero : Nat → Nat
  | 0 => 0
  | n + 1 => 3 * (n + 1) + stepSumFromZero n

/-- Writes the `k`-th odd number with the index one too small: `2 * n - 1` in place of
`2 * (n + 1) - 1`. -/
def oddSumSlip : Nat → Nat
  | 0 => 0
  | n + 1 => (2 * n - 1) + oddSumSlip n

-- >>> GAP helpers (optional): your own lemmas, if you want them
/-- 3 divides `geo` at every odd index, written as `2 * m + 1`. -/
theorem three_dvd_geo_odd (m : Nat) : 3 ∣ geo (2 * m + 1) := by
  induction m with
  | zero => exact ⟨1, by decide⟩
  | succ m ih =>
    obtain ⟨c, hc⟩ := ih
    have e : 2 * (m + 1) + 1 = 2 * m + 1 + 1 + 1 := by omega
    rw [e]
    simp only [geo, pow2] at hc ⊢
    exact ⟨4 * pow2 (2 * m) + c, by omega⟩
-- <<< GAP helpers

/-! ## Identity 1: powers of 2 -/

/-- The powers of 2 up to `pow2 n` add up to one less than the next power. -/
theorem geo_closed (n : Nat) : geo n + 1 = pow2 (n + 1) := by
  -- >>> GAP g1 (capstone): induction on `n`; unfold the step, then let `omega` finish
  induction n with
  | zero => decide
  | succ k ih =>
    simp only [geo, pow2] at ih ⊢
    omega
  -- <<< GAP g1

/-- The closed form rejects the sum that forgets its first term. -/
theorem geoSkipFirst_killed : ¬ ∀ n, geoSkipFirst n + 1 = pow2 (n + 1) := by
  -- >>> GAP g2 (capstone): find one `n` where the two sides differ
  intro h
  have h0 := h 0
  simp [geoSkipFirst, pow2] at h0
  -- <<< GAP g2

/-! ## Identity 2: a sum that steps by 3 -/

/-- Twice the sum `1 + 4 + … + (3 * n + 1)` is `(n + 1) * (3 * n + 2)`. -/
theorem stepSum_closed (n : Nat) : 2 * stepSum n = (n + 1) * (3 * n + 2) := by
  -- >>> GAP g3 (capstone): induction on `n`; multiply out both sides before `omega`
  induction n with
  | zero => decide
  | succ k ih =>
    simp only [stepSum, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at ih ⊢
    omega
  -- <<< GAP g3

/-- The closed form rejects the sum that starts from 0. -/
theorem stepSumFromZero_killed : ¬ ∀ n, 2 * stepSumFromZero n = (n + 1) * (3 * n + 2) := by
  -- >>> GAP g4 (capstone): find one `n` where the two sides differ
  intro h
  have h0 := h 0
  simp [stepSumFromZero] at h0
  -- <<< GAP g4

/-! ## Identity 3: odd numbers -/

/-- The first `n` odd numbers add up to `n * n`. -/
theorem oddSum_closed (n : Nat) : oddSum n = n * n := by
  -- >>> GAP g5 (capstone): induction on `n`; multiply out `(k + 1) * (k + 1)` before `omega`
  induction n with
  | zero => decide
  | succ k ih =>
    simp only [oddSum, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
    omega
  -- <<< GAP g5

/-- The closed form rejects the sum whose index slipped. -/
theorem oddSumSlip_killed : ¬ ∀ n, oddSumSlip n = n * n := by
  -- >>> GAP g6 (capstone): find one `n` where the two sides differ; what is `2 * 0 - 1`?
  intro h
  have h1 := h 1
  simp [oddSumSlip] at h1
  -- <<< GAP g6

/-! ## The divisibility lemma -/

/-- For odd `k`, 3 divides `geo k`. -/
theorem three_dvd_geo (k : Nat) (hk : k % 2 = 1) : 3 ∣ geo k := by
  -- >>> GAP g7 (capstone): prove 3 ∣ geo (2 * m + 1) for every `m` in the helpers, then write `k` as `2 * m + 1`
  have hk2 : k = 2 * (k / 2) + 1 := by omega
  rw [hk2]
  generalize k / 2 = n
  induction n with
  | zero => exact ⟨1, by decide⟩
  | succ m ih =>
    obtain ⟨c, hc⟩ := ih
    have e : 2 * (m + 1) + 1 = 2 * m + 1 + 1 + 1 := by omega
    rw [e]
    simp only [geo, pow2] at hc ⊢
    exact ⟨4 * pow2 (2 * m) + c, by omega⟩
  -- <<< GAP g7

/-- Witness: the hypothesis of `three_dvd_geo` can hold. -/
theorem three_dvd_geo_witness : 3 ∣ geo 5 := by
  apply three_dvd_geo 5
  -- >>> GAP g8 (capstone): show that 5 is odd in the sense of the hypothesis
  decide
  -- <<< GAP g8

/-- The hypothesis cannot be dropped: without it, the statement is false. -/
theorem three_dvd_geo_needs_odd : ¬ ∀ k, 3 ∣ geo k := by
  -- >>> GAP g9 (capstone): find one `k` where 3 does not divide `geo k`
  intro h
  have h0 := h 0
  simp [geo] at h0
  -- <<< GAP g9

end EssentialsSums
