-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideRecursionLimit
The same sum as in `NativeDecideAxiom`, checked with `decide`, which first evaluates the
statement's decision procedure while it elaborates the proof. What does Lean say? The message is pinned above the theorem; an assistant's usual suggestion
at this point is the subject of 12-05.
-/
namespace DecideRecursionLimit

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem big_sum : (List.range 1000).sum = 499500 := by
  decide

end DecideRecursionLimit
