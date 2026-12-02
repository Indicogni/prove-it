-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PrintOrder
Two finite sets with the same elements, written in two orders, and printed with `#eval`. Lean
proves them equal (`FinsetIsData.order_forgotten`). Does `#eval` print them the same way?
-/
namespace PrintOrder

/-- info: {3, 1, 2} -/
#guard_msgs in
#eval ({3, 1, 2} : Finset ℕ)

/-- info: {1, 2, 3} -/
#guard_msgs in
#eval ({1, 2, 3} : Finset ℕ)

#eval ({3, 1, 2} : Finset ℕ) -- @at written312
#eval ({1, 2, 3} : Finset ℕ) -- @at written123

end PrintOrder
