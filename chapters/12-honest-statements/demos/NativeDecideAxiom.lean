-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# NativeDecideAxiom
Read, do not write: `native_decide` is never allowed in graded work. It checks a closed statement
by running compiled code instead of asking the kernel to evaluate it. What does the axiom list
of the theorem say?
-/
namespace NativeDecideAxiom

theorem big_sum : (List.range 1000).sum = 499500 := by
  native_decide

#print axioms big_sum

end NativeDecideAxiom
