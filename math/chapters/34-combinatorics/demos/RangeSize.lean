-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RangeSize
The size of `Finset.range 5`, evaluated. Before you run it: which numbers are in the set, and how
many are there? The file evaluates one size and proves nothing.
-/
namespace RangeSize

/-- info: 5 -/
#guard_msgs in
#eval (Finset.range 5).card

#eval (Finset.range 5).card -- @at range5Card

end RangeSize
