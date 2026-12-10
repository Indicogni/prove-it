-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# NativeTrust
Lesson 41-05, read only: `native_decide` is never allowed in graded work. It settles a closed
statement by running compiled code, not by asking the kernel. What does the axiom list say, and
what does that extra name ask you to trust?
-/
namespace NativeTrust

theorem sum_below_1000 : (List.range 1000).sum = 499500 := by
  native_decide

#print axioms sum_below_1000

end NativeTrust
