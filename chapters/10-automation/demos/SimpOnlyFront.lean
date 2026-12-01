-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpOnlyFront
Read-the-state item 10-01-st. The empty list sits in front this time. `simp only` with the
length lemma for a join: what is left?
-/
namespace SimpOnlyFront

/-- Nothing, then a log, then another log. -/
theorem front_length (xs ys : List Nat) : ([] ++ xs ++ ys).length = xs.length + ys.length := by
  simp only [List.length_append]

end SimpOnlyFront
