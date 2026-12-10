-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Lean3Name
Lesson 42-04: a one-line proof copied from Lean 3 code, which spelled namespaces in lower case.
What does Lean 4 report?
-/
namespace Lean3Name

theorem le_succ' (n : Nat) : n ≤ n + 1 := nat.le_succ n

end Lean3Name
