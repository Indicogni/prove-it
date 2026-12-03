-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Gate note (fixer round 2): check.toml denies `simp`, `simp_all` and `norm_num` in `stock_vacuous`,
-- because each closes it without a cast or nonnegativity step written by the learner. `linarith`
-- and `nlinarith` alone also close it (their preprocessing adds `0 ≤ ↑n` for each cast atom);
-- they stay allowed, since the reference route `positivity` then `linarith` needs `linarith`.
-- Gate note (30-33 item-policies fixer): `simpa`, `grind` and `try?` are denied in `stock_vacuous` as
-- well (each closes it in one word on the pin), and `grind` and `try?` in `gap_sq_rat` (mutant M7).
-- `simpa` reaches every path at 30-05, so it passed here; `grind` and `try?` were refused only
-- because math-express and mastery-math skip 10-03 and 10-04, a refusal about other paths that
-- lapses once they reach those paths. Mutants M8 (`simpa`) and M9 (`grind`) test the denials.
namespace CastGateTwin.Hidden
open CastGateTwin

/-- Witness: the hypothesis of `scaled_triple_rat` can hold. 3, 4, 5 is a triple, scaled by
`1 / 2`. -/
-- @lesson 31-04
theorem triple_witness :
    ((1 / 2 : ℚ) * ((3 : ℕ) : ℚ)) ^ 2 + ((1 / 2 : ℚ) * ((4 : ℕ) : ℚ)) ^ 2
      = ((1 / 2 : ℚ) * ((5 : ℕ) : ℚ)) ^ 2 :=
  scaled_triple_rat 3 4 5 (1 / 2) rfl

/-- Witness: the hypothesis of `gap_sq_rat` can hold, at `a = 7` and `b = 2`. -/
-- @lesson 31-02
theorem gap_witness :
    ((7 - 2 : ℕ) : ℚ) ^ 2 = ((7 : ℕ) : ℚ) ^ 2 - 2 * ((7 : ℕ) : ℚ) * ((2 : ℕ) : ℚ) + ((2 : ℕ) : ℚ) ^ 2 :=
  gap_sq_rat 7 2 (by decide)

/-- Witness: the hypothesis of `stock_repaired` can hold. Your definition holds at 7 and 9. -/
-- @lesson 31-02
theorem repaired_witness : 7 < 9 :=
  stock_repaired 7 9 holds_ref

/-- Witness: your definition holds at 3 and 7, through the family. -/
-- @lesson 31-02
theorem oversold_witness : Oversold 3 7 :=
  holds_family 3

/-- Part A at another triple: 8, 15, 17 scaled by 3. -/
-- @lesson 31-05
theorem triple_8_15_17 :
    ((3 : ℚ) * ((8 : ℕ) : ℚ)) ^ 2 + ((3 : ℚ) * ((15 : ℕ) : ℚ)) ^ 2
      = ((3 : ℚ) * ((17 : ℕ) : ℚ)) ^ 2 :=
  scaled_triple_rat 8 15 17 3 rfl

/-- The pairs formula at 0, where `n - 1` stops at 0 in `ℕ`, and at 5. -/
-- @lesson 31-02
theorem pairs_zero : ((0 * (0 - 1) / 2 : ℕ) : ℚ) = ((0 : ℕ) : ℚ) * (((0 : ℕ) : ℚ) - 1) / 2 :=
  pairs_rat 0

-- @lesson 31-04
theorem pairs_five : ((5 * (5 - 1) / 2 : ℕ) : ℚ) = ((5 : ℕ) : ℚ) * (((5 : ℕ) : ℚ) - 1) / 2 :=
  pairs_rat 5

/-- The two-square inequality at 3 and 4, and at equal numbers, where the two sides meet. -/
-- @lesson 31-05
theorem amgm_3_4 : ((3 * 4 : ℕ) : ℚ) ≤ ((3 * 3 + 4 * 4 : ℕ) : ℚ) / 2 :=
  amgm_rat 3 4

-- @lesson 31-05
theorem amgm_equal (m : ℕ) : ((m * m : ℕ) : ℚ) ≤ ((m * m + m * m : ℕ) : ℚ) / 2 :=
  amgm_rat m m

/-- Part B in a bigger example: 25 sold from a stock of 12. -/
-- @lesson 31-02
theorem oversold_12_25 : Oversold 12 25 :=
  holds_family 12

/-- Selling less than the stock is never oversold: 30 sold from 45. -/
-- @lesson 31-02
theorem not_oversold_45_30 : ¬ Oversold 45 30 :=
  kills_family 30 15

/-- The shipped theorem's hypothesis, at 7 and 9: false, as `stock_vacuous` says. -/
-- @lesson 31-01
theorem shipped_at_7_9 : ¬ ((7 - 9 : ℕ) : ℚ) < 0 :=
  fun h => stock_vacuous ⟨7, 9, h⟩

/-- Selling exactly the stock is not overselling, at a number no visible theorem names. -/
-- @lesson 31-02
theorem not_oversold_at_equal : ¬ Oversold 25 25 :=
  fun h => absurd (stock_repaired 25 25 h) (by decide)

/-- Two more sold than in stock is oversold too: the definition must hold beyond `k` against
`2 * k + 1` and the two named pairs. -/
-- @lesson 31-02
theorem oversold_by_two : Oversold 3 5 := by
  unfold Oversold
  first
    | norm_num
    | decide
    | omega
    | simp

end CastGateTwin.Hidden
