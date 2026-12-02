-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FourRegular
Read-the-state item for lesson 34-04. `demos/FourRegularAttempt.lean` tries this statement from
the handshake lemma and stops at `omega`. Here you prove the same statement. It is about finite
simple graphs where every vertex has exactly four neighbours.
-/
namespace FourRegular

/-- If every vertex has exactly four neighbours, there are twice as many edges as vertices. -/
theorem card_edges_of_four_regular {V : Type} [Fintype V] (G : SimpleGraph V)
    [DecidableRel G.Adj] (h : ∀ v, G.degree v = 4) :
    G.edgeFinset.card = 2 * Fintype.card V := by
  -- >>> GAP g1 (read-state): finish the rewriting the attempt left undone, then the arithmetic.
  have hs := G.sum_degrees_eq_twice_card_edges
  simp only [h, Finset.sum_const, Finset.card_univ, smul_eq_mul] at hs
  omega
  -- <<< GAP g1

/-- Witness: the complete graph on five vertices (`none` and the four pairs of booleans), where
every vertex is joined to the four others. -/
theorem card_edges_of_four_regular_witness :
    (⊤ : SimpleGraph (Option (Bool × Bool))).edgeFinset.card =
      2 * Fintype.card (Option (Bool × Bool)) :=
  card_edges_of_four_regular (⊤ : SimpleGraph (Option (Bool × Bool))) (by decide)

end FourRegular
