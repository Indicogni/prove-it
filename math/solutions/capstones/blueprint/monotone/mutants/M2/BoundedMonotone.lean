-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Defs
import Mathlib.Tactic.Linarith
/-!
# BoundedMonotone
Blueprint capstone, option (b): a sequence of real numbers that never goes down and stays below
some bound converges, and its limit is the least upper bound of its terms. The result is stated
twice, with the chapter's own `TendsTo` and with Mathlib's `Filter.Tendsto`. Below the result,
five short theorems test the statements: what goes wrong if a hypothesis is dropped or turned
around, if the limit is any bound instead of the least one, or if the terms have no bound at all.
The blueprint is yours: its nodes go in the `helpers` region, and `BRIEF.md` fixes three of them.
Mathlib's monotone convergence theorems are not imported: the argument is yours.
-/
namespace BoundedMonotone

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L` (lesson 35-01). -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

-- >>> GAP helpers (capstone): your blueprint. State and prove its nodes: nodes 1, 2 and 4 under the names and in the form BRIEF.md gives, and the others as you plan them.
/-- Node 1: every term is at most the least upper bound of the terms. -/
theorem le_sSup_range (a : ℕ → ℝ) (hbdd : BddAbove (Set.range a)) (n : ℕ) :
    a n ≤ sSup (Set.range a) :=
  le_csSup hbdd ⟨n, rfl⟩

/-- Node 2: for every `ε > 0` some term is above `sSup (Set.range a) - ε`. -/
theorem exists_gt_sSup_sub (a : ℕ → ℝ) (hbdd : BddAbove (Set.range a)) (ε : ℝ) (hε : 0 < ε) :
    ∃ N, sSup (Set.range a) - ε < a N := by
  have _hb := hbdd
  have hlt : sSup (Set.range a) - ε < sSup (Set.range a) := by linarith
  obtain ⟨x, ⟨N, rfl⟩, hx⟩ := exists_lt_of_lt_csSup (Set.range_nonempty a) hlt
  exact ⟨N, hx⟩

/-- Node 3: a number above `L - ε` and at most `L` is within `ε` of `L`. -/
theorem abs_sub_lt_of_lt_of_le (x L ε : ℝ) (h1 : L - ε < x) (h2 : x ≤ L) : |x - L| < ε := by
  rw [abs_lt]
  constructor <;> linarith

/-- Node 4, the bridge: the chapter's definition and Mathlib's say the same thing. -/
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  rfl

/-- Counting has no limit: no number is within 1 of every term `n` from some index on. -/
theorem counting_not_tendsTo (L : ℝ) : ¬ TendsTo (fun n : ℕ => (n : ℝ)) L := by
  intro h
  obtain ⟨N, hN⟩ := h 1 (by norm_num)
  obtain ⟨k, hk⟩ := exists_nat_gt L
  have h1 := hN (N + k + 1) (by omega)
  rw [abs_lt] at h1
  push_cast at h1
  have hN0 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  linarith [h1.2]
-- <<< GAP helpers

/-! ## The result -/

/-- A sequence that never goes down and is bounded above tends to the least upper bound of its
terms. -/
theorem tendsTo_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    TendsTo a (sSup (Set.range a)) := by
  -- >>> GAP g1 (capstone): the main theorem of your blueprint; cite your nodes.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_gt_sSup_sub a hbdd ε hε
  refine ⟨N, fun n hn => ?_⟩
  exact abs_sub_lt_of_lt_of_le _ _ _ (lt_of_lt_of_le hN (hmono hn)) (le_sSup_range a hbdd n)
  -- <<< GAP g1

/-- The same result in Mathlib's language. -/
theorem tendsto_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    Filter.Tendsto a Filter.atTop (nhds (sSup (Set.range a))) := by
  -- >>> GAP g2 (capstone): from the main theorem, across the bridge.
  exact (tendsTo_iff_tendsto a _).mp (tendsTo_sSup a hmono hbdd)
  -- <<< GAP g2

/-! ## Why the statements say what they should -/

/-- Drop `Monotone a` and a bounded sequence need not converge. -/
theorem without_monotone : ¬ ∀ a : ℕ → ℝ, BddAbove (Set.range a) → ∃ L, TendsTo a L := by
  -- >>> GAP g3 (capstone): a bounded sequence that never settles.
  intro h
  obtain ⟨L, hL⟩ := h (fun n => if n % 2 = 0 then 0 else 1) ⟨1, by
    rintro _ ⟨n, rfl⟩
    show (if n % 2 = 0 then (0 : ℝ) else 1) ≤ 1
    split <;> norm_num⟩
  obtain ⟨N, hN⟩ := hL (1 / 2) (by norm_num)
  have h0 := hN (2 * N) (by omega)
  have h1 := hN (2 * N + 1) (by omega)
  have e0 : (2 * N) % 2 = 0 := by omega
  have e1 : (2 * N + 1) % 2 = 1 := by omega
  simp only [e0, e1, ↓reduceIte, one_ne_zero] at h0 h1
  rw [abs_lt] at h0 h1
  linarith [h0.1, h1.2]
  -- <<< GAP g3

/-- Drop the bound and a sequence that never goes down need not converge. -/
theorem without_bound : ¬ ∀ a : ℕ → ℝ, Monotone a → ∃ L, TendsTo a L := by
  -- >>> GAP g4 (capstone): a sequence that never goes down and has no bound.
  intro h
  obtain ⟨L, hL⟩ := h (fun n => (n : ℝ)) (fun m n hmn => Nat.cast_le.mpr hmn)
  exact counting_not_tendsTo L hL
  -- <<< GAP g4

/-- The bound has to be on the side the sequence moves to: a sequence that never goes up and is
bounded above need not converge. -/
theorem bound_on_wrong_side :
    ¬ ∀ a : ℕ → ℝ, Antitone a → BddAbove (Set.range a) → ∃ L, TendsTo a L := by
  -- >>> GAP g5 (capstone): a sequence that never goes up, bounded above, with no limit.
  intro h
  obtain ⟨L, hL⟩ := h (fun n => -(n : ℝ)) (fun m n hmn => by
    have : (m : ℝ) ≤ n := by exact_mod_cast hmn
    show -(n : ℝ) ≤ -(m : ℝ)
    linarith) ⟨0, by
    rintro _ ⟨n, rfl⟩
    have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    show -(n : ℝ) ≤ 0
    linarith⟩
  apply counting_not_tendsTo (-L)
  intro ε hε
  obtain ⟨N, hN⟩ := hL ε hε
  refine ⟨N, fun n hn => ?_⟩
  have := hN n hn
  rw [abs_lt] at this ⊢
  constructor <;> linarith [this.1, this.2]
  -- <<< GAP g5

/-- The limit is the least upper bound, not any upper bound. -/
theorem not_every_bound :
    ¬ ∀ a : ℕ → ℝ, Monotone a → ∀ b ∈ upperBounds (Set.range a), TendsTo a b := by
  -- >>> GAP g6 (capstone): one sequence and one bound of it that is not its limit.
  intro h
  have hb : (1 : ℝ) ∈ upperBounds (Set.range (fun _ : ℕ => (0 : ℝ))) := by
    rintro _ ⟨n, rfl⟩
    norm_num
  obtain ⟨N, hN⟩ := h (fun _ => 0) (fun _ _ _ => le_refl _) 1 hb (1 / 2) (by norm_num)
  have := hN N (le_refl N)
  rw [abs_lt] at this
  linarith [this.1]
  -- <<< GAP g6

/-- Without the bound, `sSup` still names a number, Mathlib's junk value 0: dropped from the main
theorem, `hbdd` would leave a claim that counting tends to 0. -/
theorem junk_value : sSup (Set.range (fun n : ℕ => (n : ℝ))) = 0 := by
  -- >>> GAP g7 (capstone): the library fact about `sSup` of a set with no upper bound.
  apply Real.sSup_of_not_bddAbove
  rintro ⟨b, hb⟩
  obtain ⟨k, hk⟩ := exists_nat_gt b
  have := hb ⟨k, rfl⟩
  linarith
  -- <<< GAP g7

end BoundedMonotone
