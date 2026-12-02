-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DeprecationEvidence
Protected evidence for 30-ai2 (maintainer file, not shown to learners): on this pin the
assistant's name is a deprecated alias that still elaborates, with the warning pinned here, and
the name the warning recommends elaborates without one. The item's answer key relies on both.
-/
namespace DeprecationEvidence

/--
warning: `div_nat_le_self_of_nonnneg` has been deprecated: Use `div_nat_le_self_of_nonneg` instead

Hint: Replace the deprecated name:
  div_nat_le_self_of_nonnn̵eg
-/
#guard_msgs in
example (x : ℝ) (hx : 0 ≤ x) : x / 3 ≤ x := div_nat_le_self_of_nonnneg hx 3

example (x : ℝ) (hx : 0 ≤ x) : x / 3 ≤ x := div_nat_le_self_of_nonneg hx 3

end DeprecationEvidence
