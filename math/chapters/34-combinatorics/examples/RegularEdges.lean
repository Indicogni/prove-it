-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RegularEdges
Lesson 34-04's worked proof. A graph is `d`-regular when every vertex has exactly `d` neighbours.
How many edges does it have? The proof starts from Mathlib's handshake lemma and rewrites its sum
of degrees. Before each step, predict what the hypothesis `hs` will say after it. The theorem is
about finite simple graphs only: no loops, no repeated edges, finitely many vertices.
-/
namespace RegularEdges

/-- In a graph where every vertex has `d` neighbours, twice the number of edges is the number of
vertices times `d`. -/
theorem two_mul_card_edges_of_regular {V : Type} [Fintype V] (G : SimpleGraph V)
    [DecidableRel G.Adj] (d : ℕ) (h : ∀ v, G.degree v = d) :
    2 * G.edgeFinset.card = Fintype.card V * d := by
  have hs := G.sum_degrees_eq_twice_card_edges -- @at r1
  simp only [h, Finset.sum_const, Finset.card_univ, smul_eq_mul] at hs -- @at r2
  omega -- @at r3

end RegularEdges
