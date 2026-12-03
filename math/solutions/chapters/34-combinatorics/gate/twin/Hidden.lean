-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountingGateTwin.Hidden
open CountingGateTwin

/-- Witness: the hypotheses of `holds_family` can hold. Seven natural numbers and six
remainders. -/
-- @lesson 34-03
theorem remainder_witness : SharesRemainder {1, 8, 15, 22, 40, 41, 50} 6 :=
  holds_family {1, 8, 15, 22, 40, 41, 50} 6 (by decide) (by decide)

/-- Witness: the hypotheses of `places_counted_two_ways` can hold. Four players and four teams,
team `t` made of `t`, `t + 1` and `t + 2`, read mod 4. -/
-- @lesson 34-04
theorem places_witness :
    ∑ p ∈ (Finset.univ : Finset (Fin 4)),
        ((Finset.univ : Finset (Fin 4)).filter
          (fun t => p ∈ ({t, t + 1, t + 2} : Finset (Fin 4)))).card =
      3 * (Finset.univ : Finset (Fin 4)).card :=
  places_counted_two_ways Finset.univ Finset.univ (fun t => {t, t + 1, t + 2}) (by decide)
    (by decide)

/-- Witness: the hypotheses of `all_odd_even_card` can hold. The graph on two vertices with one
edge: each vertex has degree 1, the degrees add up to `2 * 1`. -/
-- @lesson 34-04
theorem all_odd_witness : Even (Fintype.card Bool) :=
  all_odd_even_card (⊤ : SimpleGraph Bool) 1 (by decide) (by decide)

/-- Part 1 at n = 4: `0 + 1 + 4 + 9 + 16 = 30`, and six times 30 is `4 * 5 * 9`. -/
-- @lesson 34-02
theorem sum_sq_four : 6 * ∑ i ∈ Finset.range 5, i ^ 2 = 180 :=
  (sum_sq 4).trans (by norm_num)

/-- Part 1 says something: the squares up to 5 do not add up to 56. -/
-- @lesson 34-02
theorem sum_sq_five_ne : ∑ i ∈ Finset.range 6, i ^ 2 ≠ 56 := by
  intro h
  have h6 := sum_sq 5
  rw [h] at h6
  norm_num at h6

/-- Part 2 at n = 5: row 6 adds up to twice row 5. -/
-- @lesson 34-05
theorem row_double_five :
    ∑ k ∈ Finset.range 7, (6 : ℕ).choose k = 2 * ∑ k ∈ Finset.range 6, (5 : ℕ).choose k :=
  row_sum_double 5

/-- Your definition at the numbers 0 to 4 and remainders mod 5: no two share. -/
-- @lesson 34-03
theorem no_share_five : ¬ SharesRemainder (Finset.range 5) 5 :=
  kills_family 5

/-- Your definition and pigeonhole together: two of the numbers 0 to 4 share a remainder mod 4. -/
-- @lesson 34-03
theorem share_four : SharesRemainder (Finset.range 5) 4 :=
  holds_family _ 4 (by decide) (by decide)

/-- Part 4a says something: teams of three never fill exactly 10 places. -/
-- @lesson 34-04
theorem places_ne_ten {P T : Type} [DecidableEq P] (players : Finset P) (teams : Finset T)
    (members : T → Finset P) (hsub : ∀ t ∈ teams, members t ⊆ players)
    (hthree : ∀ t ∈ teams, (members t).card = 3) :
    ∑ p ∈ players, (teams.filter (fun t => p ∈ members t)).card ≠ 10 := by
  rw [places_counted_two_ways players teams members hsub hthree]
  omega

/-- Part 4b says something: no graph on three vertices has every degree odd and an even degree
sum. -/
-- @lesson 34-04
theorem no_odd_three {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ)
    (hs : ∑ v, G.degree v = 2 * m) (h : ∀ v, Odd (G.degree v)) : Fintype.card V ≠ 3 := by
  intro h3
  have he := all_odd_even_card G m hs h
  rw [h3] at he
  exact absurd he (by decide)

end CountingGateTwin.Hidden
