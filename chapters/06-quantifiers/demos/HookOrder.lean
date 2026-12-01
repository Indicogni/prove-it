-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HookOrder
The chapter's opening question. Two statements use the same symbols, `∀`, `∃` and `>`, in a
different order. Both are left as `sorry`: which of them can be proved, and which refuted?
-/
namespace HookOrder

theorem A : ∀ n : Nat, ∃ m, m > n := by
  sorry

theorem B : ∃ m : Nat, ∀ n, m > n := by
  sorry

end HookOrder
