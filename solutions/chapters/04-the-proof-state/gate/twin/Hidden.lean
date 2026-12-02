-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DivisorFacts.Hidden
open DivisorFacts

/-! Witnesses: each locked theorem applied to concrete numbers, with one `decide` per hypothesis,
so no theorem is true only because its hypotheses can never hold together. The two
read-the-state witnesses pick numbers where the teammate's stuck goals are false: 2 divides
neither 3 nor 5, and 2 does not divide 1. -/

-- @lesson 04-02
theorem refl_and_bounds_witness : 2 ∣ 2 ∧ 2 ≤ 8 ∧ 4 ≤ 8 :=
  refl_and_bounds 2 4 8 (by decide) (by decide) (by decide)

-- @lesson 04-03
theorem eq_backward_witness : 3 ∣ 3 → 3 ∣ 3 → 3 = 3 :=
  eq_backward 3 3 3 (by decide)

-- @lesson 04-04
theorem sum_forward_witness : 3 ∣ 6 + 9 + 12 ∧ 3 ≤ 6 + 9 + 12 :=
  sum_forward 3 6 9 12 (by decide) (by decide) (by decide) (by decide)

-- @lesson 04-05
theorem mutual_term_witness : 0 < 5 ∧ 5 = 5 :=
  mutual_term 5 5 (by decide) (by decide) (by decide)

-- @lesson 04-03
theorem dvd_sum_now_witness : 2 ∣ 3 + 5 :=
  dvd_sum_now 2 4 3 5 (by decide) (by decide)

-- @lesson 04-04
theorem dvd_end_now_witness : 2 ∣ 16 :=
  dvd_end_now 2 4 8 16 1 (by decide) (by decide) (by decide) (by decide)

/-! No further hidden checks. Every locked theorem quantifies over all its propositions (or all
natural numbers), so the statement lock already implies the theorem at any concrete instance;
a check of that kind could never fail. The witnesses above are what the lock does not give. -/

end DivisorFacts.Hidden
