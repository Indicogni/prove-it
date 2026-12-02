-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DegreeBounds
Core for lesson 34-04. Two counts that follow from the handshake lemma. If no vertex has more
than `d` neighbours, how many edges can the graph have at most? If every vertex has exactly three
neighbours, what must be true of the number of vertices? You state and prove a helper of your own
first. The statements are about finite simple graphs only.
-/
namespace DegreeBounds

-- >>> GAP helpers (core): your helper about regular graphs, stated and proved.
/-- In a graph where every vertex has `d` neighbours, twice the number of edges is the number of
vertices times `d`. -/
theorem two_mul_card_edges_of_regular {V : Type} [Fintype V] (G : SimpleGraph V)
    [DecidableRel G.Adj] (d : ℕ) (h : ∀ v, G.degree v = d) :
    2 * G.edgeFinset.card = Fintype.card V * d := by
  have hs := G.sum_degrees_eq_twice_card_edges
  simp only [h, Finset.sum_const, Finset.card_univ, smul_eq_mul] at hs
  omega
-- <<< GAP helpers

/-- If every vertex has at most `d` neighbours, twice the number of edges is at most the number of
vertices times `d`. -/
theorem two_mul_card_edges_le {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (d : ℕ) (h : ∀ v, G.degree v ≤ d) : 2 * G.edgeFinset.card ≤ Fintype.card V * d := by
  -- >>> GAP g1 (core): bound the sum of degrees term by term.
  rw [← G.sum_degrees_eq_twice_card_edges]
  have hle := Finset.sum_le_sum (s := Finset.univ) (g := fun _ => d) (fun v _ => h v)
  rw [Finset.sum_const, Finset.card_univ, smul_eq_mul] at hle
  exact hle
  -- <<< GAP g1

/-- If every vertex has exactly three neighbours, the number of vertices is even. -/
theorem card_even_of_cubic {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (h : ∀ v, G.degree v = 3) : Even (Fintype.card V) := by
  -- >>> GAP g2 (core): use your helper, then turn evenness into a remainder.
  have hs := two_mul_card_edges_of_regular G 3 h
  rw [Nat.even_iff]
  omega
  -- <<< GAP g2

/-- Witness: the complete graph on the four pairs of booleans, where every vertex is joined to the
three others. Its degrees are at most 3. -/
theorem two_mul_card_edges_le_witness :
    2 * (⊤ : SimpleGraph (Bool × Bool)).edgeFinset.card ≤ Fintype.card (Bool × Bool) * 3 :=
  two_mul_card_edges_le (⊤ : SimpleGraph (Bool × Bool)) 3 (by decide)

/-- Witness: the same graph is cubic, every degree is exactly 3. -/
theorem card_even_of_cubic_witness : Even (Fintype.card (Bool × Bool)) :=
  card_even_of_cubic (⊤ : SimpleGraph (Bool × Bool)) (by decide)

end DegreeBounds
