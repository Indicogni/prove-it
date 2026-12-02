-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DegreeSum
Lesson 34-04's math example: add up the degrees of every vertex of a finite graph. Is the total
always even, whatever the graph? The file states the claim with the two instance arguments that
make it readable, and proves it from Mathlib's handshake lemma. It says nothing about any single
vertex.
-/
namespace DegreeSum

/-- In every finite simple graph, the degrees add up to an even number. -/
theorem degree_sum_even {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] :
    Even (∑ v, G.degree v) := by
  rw [G.sum_degrees_eq_twice_card_edges] -- @at d1
  exact even_two_mul _ -- @at d2

end DegreeSum
