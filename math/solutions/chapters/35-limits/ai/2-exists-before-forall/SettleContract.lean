-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SettleContract
AI item 35-ai2. The team's metrics library needs one definition: "the sequence `a` settles at the
value `L`", meant as the chapter's limit. An assistant proposed a definition, and the file holds
it in your region `s1`. Below it, three theorems state what the definition must say about
sequences whose answer you know. Which of them can you prove about the assistant's definition, and
what does the one you cannot prove tell you?
-/
namespace SettleContract

/-! Real division has no compiled code, so the reciprocal sequence is marked `noncomputable`:
`noncomputable section` … `end` does for every definition between them what `noncomputable def`
does for one. -/
noncomputable section

/-- The reciprocal sequence 1, 1/2, 1/3, …: the term with index `n` is `1 / (n + 1)`. -/
def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

end

/-- The alternating sequence 1, -1, 1, -1, …: a flag that flips at every tick. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- The assistant's definition, copied unchanged from `output/Contract.lean.txt` under another
name, so that the evidence theorem at the end of the file can speak about it. -/
def assistantConv (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε

/-- `Conv a L`, read "a settles at L": the sequence `a` tends to `L` in the sense of the chapter's
limit. The region holds the assistant's definition, with `|a n - L|` written `abs (a n - L)`. -/
-- >>> GAP s1 (ai): the assistant's definition, as proposed. Run the kills, then write your own. -- @shipped
def Conv (a : ℕ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∃ N, ∀ n ≥ N, abs (a n - L) < ε
-- <<< GAP s1

/-! ## The definition, tested on sequences whose answer you know -/

/-- 1, 1/2, 1/3, … settles at 0. -/
theorem holds_recip : Conv recip 0 := by
  -- >>> GAP g1 (ai): 1 / (n + 1) settles at 0.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  rw [recip, sub_zero, abs_of_pos (by positivity)]
  rw [one_div_lt (by positivity) hε]
  linarith
  -- <<< GAP g1

/-- Every constant sequence settles at its value. -/
theorem holds_const (c : ℝ) : Conv (fun _ => c) c := by
  -- >>> GAP g2 (ai): c, c, c, … settles at c.
  intro ε hε
  use 0
  intro n hn
  rw [sub_self, abs_zero]
  exact hε
  -- <<< GAP g2

/-- The alternating flag settles at no value. -/
theorem kills_alt (L : ℝ) : ¬ Conv alt L := by
  -- >>> GAP g3 (ai): 1, -1, 1, … does not settle at L.
  intro h
  obtain ⟨N, hN⟩ := h 1 one_pos
  have h₁ := hN (2 * N) (by omega)
  have h₂ := hN (2 * N + 1) (by omega)
  have e₁ : alt (2 * N) = 1 := by
    unfold alt
    simp
  have e₂ : alt (2 * N + 1) = -1 := by
    unfold alt
    simp [Nat.add_mod]
  rw [e₁, abs_sub_lt_iff] at h₁
  rw [e₂, abs_sub_lt_iff] at h₂
  obtain ⟨h₁a, h₁b⟩ := h₁
  obtain ⟨h₂a, h₂b⟩ := h₂
  linarith
  -- <<< GAP g3

/-- 1, 1/2, 1/3, … does not settle at 1/4: the limit is 0, and a definition must say so. -/
theorem kills_recip_quarter : ¬ Conv recip (1 / 4) := by
  -- >>> GAP g5 (ai): a tolerance below the gap between 1/4 and the late terms, then one late index.
  intro h
  obtain ⟨N, hN⟩ := h (1 / 8) (by norm_num)
  have h₁ := hN (N + 7) (by omega)
  have hsmall : recip (N + 7) ≤ 1 / 8 := by
    rw [recip, div_le_iff₀ (by positivity)]
    push_cast
    have hN0 : (0 : ℝ) ≤ N := by positivity
    linarith
  rw [abs_sub_lt_iff] at h₁
  linarith [h₁.2]
  -- <<< GAP g5

/-! ## The evidence about the assistant's definition -/

/-- The assistant's definition does not hold for 1, 1/2, 1/3, … and 0. -/
theorem assistant_misses_recip : ¬ assistantConv recip 0 := by
  -- >>> GAP g4 (ai): show that the assistant's definition fails for recip and 0.
  rintro ⟨N, hN⟩
  have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N)
  rw [recip, sub_zero, abs_of_pos (by positivity)] at h
  exact lt_irrefl _ h
  -- <<< GAP g4

end SettleContract
