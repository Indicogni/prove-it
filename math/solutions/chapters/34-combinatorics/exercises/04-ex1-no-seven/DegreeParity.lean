-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DegreeParity
Warm-up for lesson 34-04. Somebody claims to have drawn a finite graph whose degrees add up to 7.
Prove that no such graph exists, whatever its vertices are. The statement is about finite simple
graphs: no loops, no repeated edges, finitely many vertices.
-/
namespace DegreeParity

/-- In no finite simple graph do the degrees add up to 7. -/
theorem degree_sum_ne_seven {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] :
    ∑ v, G.degree v ≠ 7 := by
  -- >>> GAP g1 (warm-up): no finite graph has degrees adding up to 7.
  rw [G.sum_degrees_eq_twice_card_edges]
  omega
  -- <<< GAP g1

end DegreeParity
