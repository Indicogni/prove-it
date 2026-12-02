-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FinZero
Lesson 21-03. A ring buffer with `cap` slots starts writing at slot 0. `firstSlot` says so for
any `cap`; `firstSlot'` says so for a buffer with at least one slot, written into the type;
`firstSlotNZ` asks its caller for an instance saying that `cap` is not zero. The `#check` shows
the library's instance for numerals at `Fin n`. Which definitions does Lean accept, and why can
it not accept the first for every `cap`?
-/
namespace FinZero

/--
error: failed to synthesize instance of type class
  OfNat (Fin cap) 0
numerals are polymorphic in Lean, but the numeral `0` cannot be used in a context where the expected type is
  Fin cap
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
def firstSlot (cap : Nat) : Fin cap := 0

def firstSlot' (cap : Nat) : Fin (cap + 1) := 0

/-- info: 0 -/
#guard_msgs in
#eval firstSlot' 7

/-- info: @Fin.instOfNat : {n : Nat} → [NeZero n] → {i : Nat} → OfNat (Fin n) i -/
#guard_msgs in
#check @Fin.instOfNat

def firstSlotNZ (cap : Nat) [NeZero cap] : Fin cap := 0

/-- info: 0 -/
#guard_msgs in
#eval firstSlotNZ 7

end FinZero
