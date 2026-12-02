-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountingGate.Hidden
open CountingGate

/-- Witness: the hypotheses of `holds_family` can hold. Six integers, some negative, and five
remainders. -/
-- @lesson 34-03
theorem residue_witness : SharesResidue {-7, 0, 3, 11, 20, 26} ((5 : ℕ) : ℤ) :=
  holds_family {-7, 0, 3, 11, 20, 26} 5 (by decide) (by decide)

/-- Witness: the hypothesis of `odd_degree_even` can hold. The graph on two vertices with one
edge: each vertex has degree 1, the degrees add up to `2 * 1`. -/
-- @lesson 34-04
theorem odd_degree_witness :
    Even (Finset.univ.filter (fun v => Odd ((⊤ : SimpleGraph Bool).degree v))).card :=
  odd_degree_even (⊤ : SimpleGraph Bool) 1 (by decide)

/-- Part 1 at n = 10: the first ten odd numbers add up to 100. -/
-- @lesson 34-02
theorem sum_odd_ten : ∑ i ∈ Finset.range 10, (2 * i + 1) = 100 :=
  (sum_odd 10).trans (by norm_num)

/-- Part 1 says something: the first seven odd numbers do not add up to 50. -/
-- @lesson 34-02
theorem sum_odd_seven_ne : ∑ i ∈ Finset.range 7, (2 * i + 1) ≠ 50 := by
  rw [sum_odd]
  norm_num

/-- Part 2 at n = 10: row 10 of Pascal's triangle adds up to 1024. -/
-- @lesson 34-05
theorem row_sum_ten : ∑ k ∈ Finset.range 11, (10 : ℕ).choose k = 1024 :=
  (row_sum 10).trans (by norm_num)

/-- Part 2 says something: row 6 does not add up to 63. -/
-- @lesson 34-05
theorem row_sum_six_ne : ∑ k ∈ Finset.range 7, (6 : ℕ).choose k ≠ 63 := by
  rw [row_sum]
  norm_num

/-- Your definition at seven numbers 0 to 6 and remainders mod 7: no two share. -/
-- @lesson 34-03
theorem no_share_seven : ¬ SharesResidue ((Finset.range 7).image (fun i : ℕ => (i : ℤ))) ((7 : ℕ) : ℤ) :=
  kills_family 7

/-- Your definition and pigeonhole together: two of the numbers 0 to 6 share a remainder mod 6. -/
-- @lesson 34-03
theorem share_six : SharesResidue ((Finset.range 7).image (fun i : ℕ => (i : ℤ))) ((6 : ℕ) : ℤ) :=
  holds_family _ 6 (by decide) (by decide)

/-- Part 4 on the graph with two vertices and no edge: the degrees add up to `2 * 0`. -/
-- @lesson 34-04
theorem odd_degree_empty :
    Even (Finset.univ.filter (fun v => Odd ((⊥ : SimpleGraph Bool).degree v))).card :=
  odd_degree_even (⊥ : SimpleGraph Bool) 0 (by decide)

/-- Part 4 says something: in any finite graph, exactly one vertex of odd degree is impossible. -/
-- @lesson 34-04
theorem odd_degree_not_one {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (m : ℕ) (hs : ∑ v, G.degree v = 2 * m) :
    (Finset.univ.filter (fun v => Odd (G.degree v))).card ≠ 1 := by
  intro h
  have he := odd_degree_even G m hs
  rw [h] at he
  exact absurd he (by decide)

end CountingGate.Hidden
