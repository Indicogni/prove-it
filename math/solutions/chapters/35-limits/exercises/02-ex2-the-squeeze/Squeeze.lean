-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# Squeeze
Core item for lesson 35-02. You write the statement `EventuallyBetween b a c`: "from some index on,
`b n` lies between `a n` and `c n`". The theorems below test it on sequences whose answer you know,
and then you prove the squeeze with it: if `b` is eventually between `a` and `c`, and `a` and `c`
tend to the same limit `L`, then `b` tends to `L` too. Which quantifiers does "from some index on"
need, and which threshold serves the squeeze?
-/
namespace Squeeze

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`: the term with index `n` is `1 / (n + 1)`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The reciprocal sequence tends to `0` (lesson 35-01). -/
theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  rw [recip, sub_zero, abs_of_pos (by positivity)]
  rw [one_div_lt (by positivity) hε]
  linarith

/-- The constant law: the sequence `c, c, c, …` tends to `c` (lesson 35-02). -/
theorem tendsTo_const (c : ℝ) : TendsTo (fun _ => c) c := by
  intro ε hε
  use 0
  intro n hn
  rw [sub_self, abs_zero]
  exact hε

/-- The sequence `5, 5, 5, 0, 0, 0, …`: three terms of 5, then 0 from index 3 on. -/
def late (n : ℕ) : ℝ := if n < 3 then 5 else 0

/-- `EventuallyBetween b a c`, read "b is eventually between a and c": from some index on, every
term `b n` lies between `a n` and `c n`, ends included. -/
-- >>> GAP s1 (core): from some index on, a n ≤ b n and b n ≤ c n.
def EventuallyBetween (b a c : ℕ → ℝ) : Prop :=
  ∃ N, ∀ n ≥ N, a n ≤ b n ∧ b n ≤ c n
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-! ## Your statement, tested on sequences whose answer you know -/

/-- Half the reciprocal sequence lies between `0` and the reciprocal sequence, at every index. -/
theorem holds_half : EventuallyBetween (fun n => recip n / 2) (fun _ => 0) recip := by
  -- >>> GAP g1 (core): every index works; recip n is positive.
  use 0
  intro n _
  have h : 0 < recip n := by
    rw [recip]
    positivity
  constructor
  · change (0 : ℝ) ≤ recip n / 2
    linarith
  · change recip n / 2 ≤ recip n
    linarith
  -- <<< GAP g1

/-- `5, 5, 5, 0, 0, …` lies between `0` and `0` from index 3 on, though not before. -/
theorem holds_late : EventuallyBetween late (fun _ => 0) (fun _ => 0) := by
  -- >>> GAP g2 (core): which index is late enough?
  use 3
  intro n hn
  have h : ¬ n < 3 := by omega
  have e : late n = 0 := by
    rw [late]
    simp [h]
  constructor
  · change (0 : ℝ) ≤ late n
    rw [e]
  · change late n ≤ 0
    rw [e]
  -- <<< GAP g2

/-- A constant lies between itself and itself, for every constant `x`. -/
theorem holds_const (x : ℝ) : EventuallyBetween (fun _ => x) (fun _ => x) (fun _ => x) := by
  -- >>> GAP g3 (core): the same constant three times.
  use 0
  intro n _
  constructor
  · exact le_refl x
  · exact le_refl x
  -- <<< GAP g3

/-- `2` is never between `0` and `1`. -/
theorem kills_above : ¬ EventuallyBetween (fun _ => 2) (fun _ => 0) (fun _ => 1) := by
  -- >>> GAP g4 (core): take the threshold your statement hands you, and look at that index.
  intro h
  obtain ⟨N, hN⟩ := h
  have h₁ := (hN N (le_refl N)).2
  norm_num at h₁
  -- <<< GAP g4

/-- `-1` is never between `0` and `1`. -/
theorem kills_below : ¬ EventuallyBetween (fun _ => -1) (fun _ => 0) (fun _ => 1) := by
  -- >>> GAP g5 (core): the same move, on the other side.
  intro h
  obtain ⟨N, hN⟩ := h
  have h₁ := (hN N (le_refl N)).1
  norm_num at h₁
  -- <<< GAP g5

/-! ## The squeeze -/

/-- The squeeze: a sequence eventually between two sequences with the same limit has that limit
too. -/
theorem tendsTo_squeeze {a b c : ℕ → ℝ} {L : ℝ} (hb : EventuallyBetween b a c)
    (ha : TendsTo a L) (hc : TendsTo c L) : TendsTo b L := by
  -- >>> GAP g6 (core): one threshold past three others, then pin b n between a n and c n.
  intro ε hε
  obtain ⟨N, hN⟩ := hb
  obtain ⟨N₁, hN₁⟩ := ha ε hε
  obtain ⟨N₂, hN₂⟩ := hc ε hε
  use max N (max N₁ N₂)
  intro n hn
  obtain ⟨hn₀, hn₁₂⟩ := max_le_iff.mp hn
  obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn₁₂
  obtain ⟨hl, hr⟩ := hN n hn₀
  obtain ⟨ha₁, ha₂⟩ := abs_sub_lt_iff.mp (hN₁ n hn₁)
  obtain ⟨hc₁, hc₂⟩ := abs_sub_lt_iff.mp (hN₂ n hn₂)
  rw [abs_sub_lt_iff]
  constructor
  · linarith
  · linarith
  -- <<< GAP g6

/-- Witness: the hypotheses of the squeeze can all hold at once, with a middle sequence that is not
constant. Half the reciprocal sequence sits between `0` and the reciprocal sequence, so it tends to
`0`. -/
theorem tendsTo_squeeze_witness : TendsTo (fun n => recip n / 2) 0 :=
  tendsTo_squeeze holds_half (tendsTo_const 0) recip_tendsTo_zero

end Squeeze
