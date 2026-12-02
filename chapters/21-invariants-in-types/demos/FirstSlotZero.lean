-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstSlotZero
Lesson 21-03. A ring buffer of `cap` slots starts writing at slot 0, so `firstSlot` returns `0`
as a value of `Fin cap`. Read the message: which instance is Lean looking for, and for which
`cap` can no such value exist?
-/
namespace FirstSlotZero

def firstSlot (cap : Nat) : Fin cap := 0

end FirstSlotZero
