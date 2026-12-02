-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FourRegularAttempt
A teammate's attempt for read-the-state item 34-04-st: in a graph where every vertex has four
neighbours, the number of edges is twice the number of vertices. They start from the handshake
lemma, rewrite its sum, and hand the rest to `omega`. Step through it and read `hs` before the
last line: what does `omega` see on each side?
-/
namespace FourRegularAttempt

theorem card_edges_of_four_regular {V : Type} [Fintype V] (G : SimpleGraph V)
    [DecidableRel G.Adj] (h : ∀ v, G.degree v = 4) :
    G.edgeFinset.card = 2 * Fintype.card V := by
  have hs := G.sum_degrees_eq_twice_card_edges -- @at f1
  simp only [h, Finset.sum_const] at hs -- @at f2
  omega -- @at f3

end FourRegularAttempt
