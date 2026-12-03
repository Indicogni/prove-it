-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Init
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
/-!
# CountingGate
Gate 34: four counting laws, each for every `n` or every finite graph. The sum of the first `n`
odd numbers. The sum along row `n` of Pascal's triangle. Among more integers than remainders, two
leave the same remainder: you write what "share a remainder" means, and theorems with known
answers test your definition. In a finite graph, the vertices of odd degree come in an even
number, in two halves: part 4a is the handshake identity for edges given as a finite set, each
with two ends; part 4b is the parity half, with the degree sum of a library graph given to you as
the hypothesis `hs`. Which counting move does each part need?
-/
namespace CountingGate

/-- Three integers for part 3: 1, 5 and 8. -/
def threeNumbers : Finset ℤ := {1, 5, 8}

/-- Three integers for part 3, one of them negative: -3, 2 and 10. -/
def withNegative : Finset ℤ := {-3, 2, 10}

/-- Two different elements of `s` leave the same remainder after division by `n`. -/
-- >>> GAP s1 (gate): define "two different elements of s leave the same remainder mod n".
def SharesResidue (s : Finset ℤ) (n : ℤ) : Prop :=
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Part 1. Odd numbers -/

/-- The first `n` odd numbers, `1 + 3 + … + (2n − 1)`, add up to `n` squared. -/
theorem sum_odd (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  -- >>> GAP g1 (gate): prove it for every n.
  sorry -- GAP
  -- <<< GAP g1

/-! ## Part 2. A row of Pascal's triangle -/

/-- The numbers in row `n` of Pascal's triangle add up to `2 ^ n`. -/
theorem row_sum (n : ℕ) : ∑ k ∈ Finset.range (n + 1), n.choose k = 2 ^ n := by
  -- >>> GAP g2 (gate): prove it for every n; Pascal's rule is allowed.
  sorry -- GAP
  -- <<< GAP g2

/-! ## Part 3. Remainders: your definition, tested -/

/-- 1 and 5 leave the same remainder mod 4. -/
theorem holds_ref : SharesResidue threeNumbers 4 := by
  -- >>> GAP g3 (gate): find the two elements.
  sorry -- GAP
  -- <<< GAP g3

/-- -3 and 2 leave the same remainder mod 5: the remainder of -3 is 2, not -3. -/
theorem holds_neg : SharesResidue withNegative 5 := by
  -- >>> GAP g4 (gate): find the two elements.
  sorry -- GAP
  -- <<< GAP g4

/-- 0, 1 and 2 leave three different remainders mod 3. -/
theorem kills_m1 : ¬ SharesResidue {0, 1, 2} 3 := by
  -- >>> GAP g5 (gate): no two of them share a remainder.
  sorry -- GAP
  -- <<< GAP g5

/-- A set with one element has no two different elements. -/
theorem kills_single : ¬ SharesResidue {7} 1 := by
  -- >>> GAP g6 (gate): there is only one element.
  sorry -- GAP
  -- <<< GAP g6

/-- 2 and 3 have the same quotient by 2 and different remainders. -/
theorem kills_m2 : ¬ SharesResidue {2, 3} 2 := by
  -- >>> GAP g7 (gate): their remainders differ.
  sorry -- GAP
  -- <<< GAP g7

/-- -1 and 1 leave different remainders mod 3: 2 and 1. -/
theorem kills_m3 : ¬ SharesResidue {-1, 1} 3 := by
  -- >>> GAP g8 (gate): their remainders differ.
  sorry -- GAP
  -- <<< GAP g8

/-- Pigeonhole: among more than `n` integers, two leave the same remainder mod `n`. -/
theorem holds_family (s : Finset ℤ) (n : ℕ) (hn : 0 < n) (hs : n < s.card) :
    SharesResidue s n := by
  -- >>> GAP g9 (gate): every s and n at once.
  sorry -- GAP
  -- <<< GAP g9

/-- The numbers 0, 1, …, n − 1 leave `n` different remainders mod `n`. -/
theorem kills_family (n : ℕ) :
    ¬ SharesResidue ((Finset.range n).image (fun i : ℕ => (i : ℤ))) n := by
  -- >>> GAP g10 (gate): every n at once; each of these numbers is its own remainder.
  sorry -- GAP
  -- <<< GAP g10

/-! ## Part 4a. The ends of the edges, counted two ways -/

/-- A finite set of edges, each with two ends in `verts`: the degrees (at each vertex, the number
of edges it ends) add up to twice the number of edges. -/
theorem ends_counted_two_ways {V E : Type} [DecidableEq V] (verts : Finset V) (edges : Finset E)
    (ends : E → Finset V) (hsub : ∀ e ∈ edges, ends e ⊆ verts)
    (htwo : ∀ e ∈ edges, (ends e).card = 2) :
    ∑ v ∈ verts, (edges.filter (fun e => v ∈ ends e)).card = 2 * edges.card := by
  -- >>> GAP g11 (gate): count the pairs (vertex, edge it ends) two ways.
  sorry -- GAP
  -- <<< GAP g11

/-! ## Part 4b. Odd degrees -/

/-- In a finite graph whose degrees add up to `2 * m`, the vertices of odd degree come in an even
number. -/
theorem odd_degree_even {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ)
    (hs : ∑ v, G.degree v = 2 * m) :
    Even (Finset.univ.filter (fun v => Odd (G.degree v))).card := by
  -- >>> GAP g12 (gate): prove it for every finite graph.
  sorry -- GAP
  -- <<< GAP g12

end CountingGate
