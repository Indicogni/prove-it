-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
/-!
# TurnItAround
Warm-up for lesson 32-04: `contrapose!` swaps the goal with a hypothesis, negates both and pushes
the negations in. Two proofs are worked for you; adapt each one to a new statement. Real numbers
and sets of records only; nothing here says how to find an `ε` or a record by running code.
-/
namespace TurnItAround

/-- Worked: a real number that is at most every positive `ε` is at most `0`. -/
theorem le_zero_of_forall (x : ℝ) (h : ∀ ε > 0, x ≤ ε) : x ≤ 0 := by
  contrapose! h
  exact ⟨x / 2, by linarith, by linarith⟩

/-- Worked: if no record gets the id `n`, then `n` is not in the range of `f`. -/
theorem not_in_range {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  contrapose! h
  exact h

/-- A real number that is at least `-ε` for every positive `ε` is at least `0`. -/
theorem nonneg_of_forall (x : ℝ) (h : ∀ ε > 0, -ε ≤ x) : 0 ≤ x := by
  -- >>> GAP g1 (warm-up): turn the statement around as the ε squeeze does, then pick an ε.
  contrapose! h
  exact ⟨-x / 2, by linarith, by linarith⟩
  -- <<< GAP g1

/-- If every id missing from the image of `s` under `f` differs from `n`, then `n` is in that
image. -/
theorem in_image_of_forall {α : Type} (f : α → ℕ) (s : Set α) (n : ℕ)
    (h : ∀ m ∉ f '' s, m ≠ n) : n ∈ f '' s := by
  -- >>> GAP g2 (warm-up): the goal is not a negation; turn the statement around, then name a witness.
  contrapose! h
  exact ⟨n, h, rfl⟩
  -- <<< GAP g2

/-- Witnesses: each theorem applied at concrete values. -/
theorem le_zero_of_forall_witness : (-1 : ℝ) ≤ 0 :=
  le_zero_of_forall (-1) (fun ε hε => by linarith)

theorem not_in_range_witness : 3 ∉ Set.range (fun n : ℕ => 2 * n) :=
  not_in_range (fun n : ℕ => 2 * n) 3 (fun a => by omega)

theorem nonneg_of_forall_witness : (0 : ℝ) ≤ 1 :=
  nonneg_of_forall 1 (fun ε hε => by linarith)

theorem in_image_of_forall_witness : 3 ∈ (fun n : ℕ => n) '' Set.univ :=
  in_image_of_forall (fun n : ℕ => n) Set.univ 3 (fun m hm => absurd ⟨m, trivial, rfl⟩ hm)

end TurnItAround
