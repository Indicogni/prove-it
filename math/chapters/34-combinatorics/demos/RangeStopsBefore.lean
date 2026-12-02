-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RangeStopsBefore
Sums and products over `Finset.range n`, evaluated. Before each line, say which numbers the sum
runs over and what it adds up to. The last two lines take a sum and a product over no numbers at
all: what should those be?
-/
namespace RangeStopsBefore

/-- info: 6 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 4, i

/-- info: 10 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 5, i

/-- info: 24 -/
#guard_msgs in
#eval ∏ i ∈ Finset.range 4, (i + 1)

/-- info: 0 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 0, i

/-- info: 1 -/
#guard_msgs in
#eval ∏ i ∈ Finset.range 0, (i + 1)

-- The same evaluations once more, with anchors, for the lessons' predictions.
#eval ∑ i ∈ Finset.range 4, i -- @at sum4
#eval ∑ i ∈ Finset.range 5, i -- @at sum5
#eval ∏ i ∈ Finset.range 4, (i + 1) -- @at prod4
#eval ∑ i ∈ Finset.range 0, i -- @at sum0
#eval ∏ i ∈ Finset.range 0, (i + 1) -- @at prod0

end RangeStopsBefore
