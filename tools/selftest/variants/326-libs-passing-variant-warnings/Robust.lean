-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lib
/-!
# Robust
Selftest item for library variants (check 19, `libs`): the proof must pass against both versions
of the course library `Lib`.
-/
namespace Robust

-- >>> GAP g1 (core): rewrite with the library's equation, which both versions keep.
theorem robust (n : Nat) : n ≤ Lib.double n + 1 := by
  have _h := Lib.le_double n
  exact Nat.le_succ_of_le (Lib.double_le n)
-- <<< GAP g1

end Robust
