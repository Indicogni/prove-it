-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Gate note (fixer round 2): check.toml denies `simp`, `simp_all` and `norm_num` in `shipped_vacuous`,
-- because each closes it without a cast or nonnegativity step written by the learner. `linarith`
-- and `nlinarith` alone also close it (their preprocessing adds `0 ≤ ↑n` for each cast atom);
-- they stay allowed, since the reference route `positivity` then `linarith` needs `linarith`.
-- Gate note (30-33 item-policies fixer): `simpa`, `grind` and `try?` are denied in `shipped_vacuous` as
-- well (each closes it in one word on the pin), and `grind` and `try?` in `gap_sq` (mutant M7).
-- `simpa` reaches every path at 30-05, so it passed here; `grind` and `try?` were refused only
-- because math-express and mastery-math skip 10-03 and 10-04, a refusal about other paths that
-- lapses once they reach those paths. Mutants M8 (`simpa`) and M9 (`grind`) test the denials.
namespace CastGate.Hidden
open CastGate

/-- Witness: the hypothesis of `scaled_triple` can hold. 3, 4, 5 is a triple, scaled here by 2. -/
-- @lesson 31-02
theorem triple_witness :
    ((2 * 3 : ℕ) : ℝ) ^ 2 + ((2 * 4 : ℕ) : ℝ) ^ 2 = ((2 * 5 : ℕ) : ℝ) ^ 2 :=
  scaled_triple 3 4 5 2 rfl

/-- Witness: the hypothesis of `gap_sq` can hold, at `a = 5` and `b = 2`. -/
-- @lesson 31-02
theorem gap_witness :
    ((5 - 2 : ℕ) : ℤ) ^ 2 = ((5 : ℕ) : ℤ) ^ 2 - 2 * ((5 : ℕ) : ℤ) * ((2 : ℕ) : ℤ) + ((2 : ℕ) : ℤ) ^ 2 :=
  gap_sq 5 2 (by decide)

/-- Witness: the hypothesis of `repaired` can hold. Your definition holds at 3 and 5. -/
-- @lesson 31-02
theorem repaired_witness : 3 < 5 :=
  repaired 3 5 holds_ref

/-- Witness: your definition holds at 0 and 1, through the family. -/
-- @lesson 31-02
theorem shortfall_witness : Shortfall 0 1 :=
  holds_family 0

/-- Part A at another triple: 5, 12, 13 scaled by 3. -/
-- @lesson 31-05
theorem triple_5_12_13 :
    ((3 * 5 : ℕ) : ℝ) ^ 2 + ((3 * 12 : ℕ) : ℝ) ^ 2 = ((3 * 13 : ℕ) : ℝ) ^ 2 :=
  scaled_triple 5 12 13 3 rfl

/-- The triangle formula at 0 and at 4: the theorem holds for every `n`, the empty triangle too. -/
-- @lesson 31-04
theorem triangle_zero :
    ((0 * (0 + 1) / 2 : ℕ) : ℚ) = ((0 : ℕ) : ℚ) * ((0 : ℕ) + 1) / 2 :=
  triangle_rat 0

-- @lesson 31-04
theorem triangle_four :
    ((4 * (4 + 1) / 2 : ℕ) : ℚ) = ((4 : ℕ) : ℚ) * ((4 : ℕ) + 1) / 2 :=
  triangle_rat 4

/-- The two-square inequality at 3 and 4, and at equal numbers, where the two sides meet. -/
-- @lesson 31-05
theorem amgm_3_4 : 2 * (3 * 4) ≤ 3 * 3 + 4 * 4 :=
  two_mul_le_nat 3 4

-- @lesson 31-05
theorem amgm_equal (m : ℕ) : 2 * (m * m) ≤ m * m + m * m :=
  two_mul_le_nat m m

/-- Part B at a balance in a bigger example: 120 paid against a fee of 121. -/
-- @lesson 31-02
theorem short_by_one : Shortfall 120 121 :=
  holds_family 120

/-- Overpaying never falls short: 130 against 121. -/
-- @lesson 31-02
theorem overpaid : ¬ Shortfall 130 121 :=
  kills_family 121 9

/-- The shipped theorem's hypothesis, at the bad case 3 and 5: false, as `shipped_vacuous` says. -/
-- @lesson 31-01
theorem shipped_at_3_5 : ¬ ((3 - 5 : ℕ) : ℚ) < 0 :=
  fun h => shipped_vacuous ⟨3, 5, h⟩

/-- Paying the fee exactly is no shortfall, at a number no visible theorem names. -/
-- @lesson 31-02
theorem no_shortfall_at_equal : ¬ Shortfall 121 121 :=
  fun h => absurd (repaired 121 121 h) (by decide)

/-- Two short of the fee is a shortfall too: the definition must hold beyond `k` against
`k + 1` and the two named pairs. -/
-- @lesson 31-02
theorem short_by_two : Shortfall 1 3 := by
  unfold Shortfall
  first
    | norm_num
    | decide
    | omega
    | simp

end CastGate.Hidden
