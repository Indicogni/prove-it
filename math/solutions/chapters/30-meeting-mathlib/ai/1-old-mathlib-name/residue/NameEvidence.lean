-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NameEvidence
Protected evidence for 30-ai1 (maintainer file, not shown to learners): on this pin both names
in the assistant's line are unknown, and the two names of the repair elaborate with the
statements the answer key gives. No lesson, demo or example prints the second unknown name.
-/
namespace NameEvidence

/-- error: Unknown identifier `div_le_div_of_le` -/
#guard_msgs in
#check div_le_div_of_le

/-- error: Unknown identifier `Real.add_pow_two_ge_two_mul` -/
#guard_msgs in
#check Real.add_pow_two_ge_two_mul

example (a b c : ℝ) (hc : 0 < c) : 2 * a * b / c ≤ (a ^ 2 + b ^ 2) / c :=
  div_le_div_of_nonneg_right (two_mul_le_add_sq a b) hc.le

end NameEvidence
