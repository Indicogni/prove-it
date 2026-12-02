-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SquaresDecideNat
"Every square is 0 or 1 mod 4", stated twice: once over the residues `ZMod 4`, once over all of
`ℕ`. `decide` is asked to prove both. Which one does it prove, and what does its message say about
the other?
-/
namespace SquaresDecideNat

theorem sq_zmod_four : ∀ x : ZMod 4, x ^ 2 = 0 ∨ x ^ 2 = 1 := by
  decide

theorem sq_mod_four_nat : ∀ n : ℕ, n ^ 2 % 4 = 0 ∨ n ^ 2 % 4 = 1 := by
  decide

end SquaresDecideNat
