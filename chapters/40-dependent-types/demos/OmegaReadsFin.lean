-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaReadsFin
Lesson 40-02. A slot `i : Fin n` carries a proof that its number is below `n`. Can `omega` use
that proof without being told about it?
-/
namespace OmegaReadsFin

/-- The number after a slot of `n` is a slot of `n + 1`. -/
theorem next_slot_below {n : Nat} (i : Fin n) : i.val + 1 < n + 1 := by
  omega

end OmegaReadsFin
