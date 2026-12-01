-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AlwaysOne
Core item for lesson 09-02, math lens. The model: a divisor finder that never answers keeps the
soundness promise and breaks the completeness promise. Your finder answers `1` every time. Which
promise does it keep, and which does it break?
-/
namespace AlwaysOne

/-- Soundness: whatever `f` returns for `n` is a divisor of `n` strictly between `1` and `n`. -/
def IsSoundFinder (f : Nat → Option Nat) : Prop :=
  ∀ n d, f n = some d → 1 < d ∧ d < n ∧ d ∣ n

/-- Completeness: whenever `n` has a divisor strictly between `1` and `n`, `f n` is not `none`. -/
def IsCompleteFinder (f : Nat → Option Nat) : Prop :=
  ∀ n, (∃ d, 1 < d ∧ d < n ∧ d ∣ n) → f n ≠ none

/-- A finder that never answers. -/
def neverFinds (_ : Nat) : Option Nat := none

/-- A finder that answers `1` for every `n`. -/
def alwaysOne (_ : Nat) : Option Nat := some 1

/-- Model: `neverFinds` is sound. It never returns `some d`, so there is no answer to check. -/
theorem neverFinds_sound : IsSoundFinder neverFinds := by
  intro n d h
  cases h

/-- Model: `neverFinds` is not complete. `4` has the divisor `2`, and `neverFinds 4` is `none`. -/
theorem neverFinds_incomplete : ¬ IsCompleteFinder neverFinds := by
  intro h
  have h4 := h 4 ⟨2, by decide, by decide, by decide⟩
  exact h4 (by rfl)

/-- `alwaysOne` is complete. -/
theorem alwaysOne_complete : IsCompleteFinder alwaysOne := by
  -- >>> GAP g1 (core): introduce `n`, the divisor fact and the equation `alwaysOne n = none`.
  intro n _ h
  cases h
  -- <<< GAP g1

/-- `alwaysOne` is not sound. -/
theorem alwaysOne_unsound : ¬ IsSoundFinder alwaysOne := by
  -- >>> GAP g2 (core): pick an `n`, feed its answer to the promise, and read what comes back.
  intro h
  have h1 := h 4 1 (by rfl)
  obtain ⟨h11, _, _⟩ := h1
  omega
  -- <<< GAP g2

end AlwaysOne
