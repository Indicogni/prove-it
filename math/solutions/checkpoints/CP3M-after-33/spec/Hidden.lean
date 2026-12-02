-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; moved here from the shipped `check.toml`, answer-leak lint).
  CP3-M blank-page item (CURRICULUM §4.8 CP3-M: a divisibility statement from prose, proved for a
  reference and killing mutants; AUTHORING §5.1 kind 5, kills and witnesses). The prose "every term
  is a multiple of d, and no number larger than d divides every term" is pinned by four reference
  sequences (`cubic` 3 and `naturals` 1, which both start at 0; `evens` 2; `pairs` 2, which is not
  affine and whose first two terms share 6), a family (`scaled c`, c), three wrong steps (`cubic` 1:
  not the largest; `cubic` 6: does not divide 3; `evens` 4: does not divide 6), a sequence with no
  step (`zeros`: every number divides every term), a family of wrong steps (`scaled (2 * c)`, c)
  and three consequences (`step_unique`, `step_of_first`, `step_dvd_add`). Readings these catch,
  each a file under `vacuity/extra/`: only the first half (`not_step_cubic_one`), the divisibility
  reversed (`step_cubic`), "some term" (`step_cubic`, since `cubic 0 = 0`), the first term only
  (`step_cubic`), the smallest instead of the largest (`step_cubic`), a strict bound
  (`step_cubic`), the second term as the step (`step_evens`), "largest" checked on the first two
  terms only (`step_pairs`; every other reference has the true step as the gcd of its first two
  terms), and the common-divisor reading `∀ e, (∀ n, e ∣ a n) → e ∣ d` (`not_step_zeros`: it makes
  0 the step of `zeros`, which the prose gives no step; on every sequence with a term above 0 it
  agrees with the prose). A "first k terms" reading for k of 3 or more is not caught.
  Interleaves 33-01 (divisibility is an existential), 33-04 (a remainder split with
  `interval_cases`), 31-03 (`omega` and `norm_num`), 12-03 (`/` on natural numbers, in `pairs`),
  06-04 and 06-05 (a witness, quantifier order in "no larger number divides every term"), 12-02
  (witnesses) and 12-06 (the audit's kills; 12-04 on the paths that include it). Policy: the CP3-M
  step of the math paths (`Prove.setStep`).
-/
namespace Steps.Hidden
open Steps

/-- Witness: the family theorem applies at `c = 5`. -/
-- @lesson 12-02
theorem step_scaled_witness : StepOf (scaled 5) 5 :=
  step_scaled 5 (by decide)

/-- Witness: the family of wrong steps applies at `c = 5`. -/
-- @lesson 12-02
theorem not_step_doubled_witness : ¬ StepOf (scaled (2 * 5)) 5 :=
  not_step_doubled 5 (by decide)

/-- Witness: both hypotheses of `step_unique` hold at once, for `cubic` and 3. -/
-- @lesson 12-02
theorem step_unique_witness : (3 : ℕ) = 3 :=
  step_unique cubic 3 3 step_cubic step_cubic

/-- Witness: the three hypotheses of `step_of_first` hold at once, for the multiples of 4. -/
-- @lesson 12-02
theorem step_of_first_witness : StepOf (scaled 4) 4 :=
  step_of_first (scaled 4) 4 (fun n => ⟨n + 1, rfl⟩) rfl (by decide)

/-- Witness: the hypothesis of `step_dvd_add` holds, for `cubic` and 3. -/
-- @lesson 12-02
theorem step_dvd_add_witness : 3 ∣ cubic 1 + cubic 2 :=
  step_dvd_add cubic 3 step_cubic 1 2

end Steps.Hidden
