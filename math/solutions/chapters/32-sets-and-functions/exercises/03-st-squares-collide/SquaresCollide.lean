-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.NormNum
/-!
# SquaresCollide
Read-the-state item for lesson 32-03. `demos/SquareInjAttempt.lean` tries to prove that squaring is
injective on the integers and gets stuck. Here you prove what is true instead.
-/
namespace SquaresCollide

/-- Squaring is not injective on the integers: two different integers have the same square. -/
theorem square_not_injective : ¬ Function.Injective (fun n : ℤ => n * n) := by
  -- >>> GAP g1 (read-state): assume squaring is injective and feed it two inputs.
  intro h
  have h1 : (1 : ℤ) = -1 := h (by norm_num)
  omega
  -- <<< GAP g1

end SquaresCollide
