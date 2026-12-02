-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Selftest contract for `./prove ai-check --against`: a definition to write and two statements to
prove, every body and proof `sorry`.
-/
namespace DoubleContract

/-- Twice `n`. The implementer writes the body. -/
def double (n : Nat) : Nat := sorry

theorem double_add (n : Nat) : double n = n + n := sorry

theorem double_lt (n : Nat) (h : 0 < n) : n < double n := sorry

end DoubleContract
