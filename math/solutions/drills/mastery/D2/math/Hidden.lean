-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D2,
  math variant (CURRICULUM §4.13; AUTHORING §5.3 item 4), graded like a gate: a definition from
  prose pinned by learner-proved kills (§5.1 kind 5), then proofs. The prose "no two inputs have
  outputs further apart than K times their own distance" is pinned by two reference functions
  (`line` with 3, the absolute value with 1), a family (every affine function with `|a|`), three
  non-members (`line` with 2; the absolute value with 1 / 2; `square` with any K, a family on the
  false side) and four consequences (`nonneg_of_lip`, `lip_mono`, `lip_add`, `lip_comp`; the last
  takes no `0 ≤ L`, which follows from `hg` through `nonneg_of_lip`). Readings these catch, each a
  file under `vacuity/extra/`: the inequality reversed (`lip_abs`), no absolute value on the right
  (`lip_abs`), a strict inequality (`lip_abs`, at x = y), "for some x and y" (`not_lip_square`).
  The one-sided reading `f x - f y ≤ K * |x - y|` agrees with the prose (swap x and y) and is
  accepted. `lip_uniform` is the ε–δ proof of uniform continuity with δ = ε / (|K| + 1), which
  works for every K, negative ones included. Interleaves 35-01 and 35-02 (ε arguments, a δ chosen
  from ε), 31-03 and 31-05 (`linarith`, `nlinarith`, `positivity`, `abs` lemmas), 06-04 and 06-05
  (witnesses, quantifier order: one δ for all x), 12-02 and 12-06 (witnesses, kills). Policy: the
  `drills` step of the Mastery math path.
-/
namespace SlopeBound.Hidden
open SlopeBound

/-- Witness: `nonneg_of_lip` applies to `line` at two different inputs. -/
-- @lesson 31-05
theorem nonneg_of_lip_witness : (0 : ℝ) ≤ 3 :=
  nonneg_of_lip 3 line lip_line 0 1 (by norm_num)

/-- Witness: `lip_mono` applies to `line` with a larger bound. -/
-- @lesson 31-05
theorem lip_mono_witness : Lip 5 line :=
  lip_mono 3 5 line lip_line (by norm_num)

/-- Witness: `lip_add` applies to `line` and the absolute value. -/
-- @lesson 31-05
theorem lip_add_witness : Lip (3 + 1) (fun x => line x + |x|) :=
  lip_add 3 1 line (fun x => |x|) lip_line lip_abs

/-- Witness: `lip_comp` applies to the absolute value after `line`. -/
-- @lesson 31-05
theorem lip_comp_witness : Lip (1 * 3) (fun x => |line x|) :=
  lip_comp 3 1 line (fun x => |x|) lip_line lip_abs

/-- Witness: `lip_uniform` applies to `line`. -/
-- @lesson 35-02
theorem lip_uniform_witness : ∀ ε > 0, ∃ δ > 0, ∀ x y : ℝ, |x - y| < δ → |line x - line y| < ε :=
  lip_uniform 3 line lip_line

end SlopeBound.Hidden
