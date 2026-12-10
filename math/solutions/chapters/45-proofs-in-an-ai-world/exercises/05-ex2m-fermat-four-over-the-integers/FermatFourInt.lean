-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.NumberTheory.FLT.Four
/-!
# FermatFourInt
Core item (math) for lesson 45-05. Mathlib proves the case n = 4 of Fermat's Last Theorem over the
natural numbers, as `fermatLastTheoremFour`. Use it as a tool: read its statement, then prove the
same case over the integers, and a case for a larger exponent. Nothing here proves a new case of
the theorem: each proof applies results Mathlib already has.
-/
namespace FermatFourInt

/-- No three nonzero integers satisfy `a ^ 4 + b ^ 4 = c ^ 4`. -/
theorem fermat_four_int :
    ∀ a b c : ℤ, a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ 4 + b ^ 4 ≠ c ^ 4 := by
  -- >>> GAP g1 (core): read the statement of `fermatLastTheoremFour`, then move it to `ℤ`.
  exact fermatLastTheoremFor_iff_int.mp fermatLastTheoremFour
  -- <<< GAP g1

/-- No three nonzero integers satisfy `a ^ 12 + b ^ 12 = c ^ 12`. -/
theorem fermat_twelve_int :
    ∀ a b c : ℤ, a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ 12 + b ^ 12 ≠ c ^ 12 := by
  -- >>> GAP g2 (core): 12 is a multiple of 4; find the lemma that moves a case to a multiple.
  exact fermatLastTheoremFor_iff_int.mp (FermatLastTheoremFor.mono ⟨3, rfl⟩ fermatLastTheoremFour)
  -- <<< GAP g2

/-- `fermat_four_int` applied to `a = b = c = 1`, which meet its three hypotheses. -/
theorem fermat_four_int_witness : (1 : ℤ) ^ 4 + 1 ^ 4 ≠ 1 ^ 4 :=
  fermat_four_int 1 1 1 (by decide) (by decide) (by decide)

/-- `fermat_twelve_int` applied to `a = b = c = 1`, which meet its three hypotheses. -/
theorem fermat_twelve_int_witness : (1 : ℤ) ^ 12 + 1 ^ 12 ≠ 1 ^ 12 :=
  fermat_twelve_int 1 1 1 (by decide) (by decide) (by decide)

end FermatFourInt
