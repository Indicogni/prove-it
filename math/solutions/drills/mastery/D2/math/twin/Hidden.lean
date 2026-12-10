-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D2,
  math variant, twin (AUTHORING §5.2: an isomorphic item in another domain): the primary's slope
  bound on ℝ becomes a step bound on integer sequences. The prose "no two consecutive terms further
  apart than K" is pinned by two reference sequences (`ramp` with 3, `flip` with 2), a family
  (every `c * n + d` with `|c|`), three non-members (`ramp` with 2; `flip` with 1; `squares` with any K, a
  family on the false side) and four consequences (`nonneg_of_steady`, `steady_mono`, `steady_add`,
  `steady_shift`). Readings caught, each under `vacuity/extra/`: the inequality reversed
  (`not_steady_ramp_two`), no absolute value (`nonneg_of_steady`: a sequence that only goes down
  gets a negative bound), a strict inequality (`steady_ramp`), "for some n" (`not_steady_squares`). `steady_far`
  is an induction on n with the triangle inequality (08-01, 31-05), and `steady_uniform` is the
  primary's `lip_uniform` moved to sequences: one window δ = (ε / (|K| + 1)).toNat + 1 for every
  starting term, chosen from ε and K (35-01, 35-02), with `Int.le_ediv_iff_mul_le` for the bookkeeping. Interleaves 31-02 (casts ℕ → ℤ, `push_cast`), 31-03 and 31-05 (`linarith`,
  `positivity`, `abs` lemmas), 06-04 (witnesses), 08-01 (induction), 12-02 and 12-06. Policy: the
  `drills` step of the Mastery math path.
-/
namespace SteadySteps.Hidden
open SteadySteps

/-- Witness: `nonneg_of_steady` applies to `ramp`. -/
-- @lesson 31-05
theorem nonneg_of_steady_witness : (0 : ℤ) ≤ 3 :=
  nonneg_of_steady 3 ramp steady_ramp

/-- Witness: `steady_mono` applies to `ramp` with a larger bound. -/
-- @lesson 31-05
theorem steady_mono_witness : Steady 5 ramp :=
  steady_mono 3 5 ramp steady_ramp (by norm_num)

/-- Witness: `steady_add` applies to `ramp` and `flip`. -/
-- @lesson 31-05
theorem steady_add_witness : Steady (3 + 2) (fun n => ramp n + flip n) :=
  steady_add 3 2 ramp flip steady_ramp steady_flip

/-- Witness: `steady_shift` applies to `ramp` from term 4 on. -/
-- @lesson 31-05
theorem steady_shift_witness : Steady 3 (fun n => ramp (n + 4)) :=
  steady_shift 3 ramp steady_ramp 4

/-- Witness: `steady_far` applies to `flip` over 5 steps from term 2. -/
-- @lesson 31-05
theorem steady_far_witness : |flip (2 + 5) - flip 2| ≤ 2 * ((5 : ℕ) : ℤ) :=
  steady_far 2 flip steady_flip 2 5

/-- Witness: `steady_uniform` applies to `ramp` with the tolerance 6. -/
-- @lesson 35-02
theorem steady_uniform_witness :
    ∃ δ : ℕ, 0 < δ ∧ ∀ m d : ℕ, d < δ → |ramp (m + d) - ramp m| ≤ 6 :=
  steady_uniform 3 ramp steady_ramp 6 (by norm_num)

end SteadySteps.Hidden
