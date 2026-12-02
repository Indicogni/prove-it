-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CubesModNine
Core item for lesson 23-02, math lens. Every cube of a natural number leaves remainder 0, 1 or 8
when divided by 9. For 64-bit words, multiplication keeps only the remainder modulo `2 ^ 64`.
Find a word whose cube, computed that way, leaves another remainder, and pin it as a theorem.
-/
namespace CubesModNine

/-- Some 64-bit word has a wrapped cube whose remainder modulo 9 is not 0, 1 or 8. -/
-- >>> GAP g1 (core): name one word, then let `decide` check the three inequalities.
theorem cube_mod_nine_fails :
    ∃ x : UInt64, x * x * x % 9 ≠ 0 ∧ x * x * x % 9 ≠ 1 ∧ x * x * x % 9 ≠ 8 :=
  ⟨0xFFFF_FFFF_FFFF_FFFF, by decide⟩
-- <<< GAP g1

end CubesModNine
