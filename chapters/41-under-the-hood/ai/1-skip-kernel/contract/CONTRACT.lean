-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
AI item 41-ai1: the contract handed to the assistant. A contract is a Lean file of statements with
`sorry` in place of every proof. This is course text: it is what was agreed.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide`, options that switch a check
off, and any axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace ZeroAddContract

/-- Zero plus any natural number is that number. -/
theorem zero_add (n : Nat) : 0 + n = n := sorry

/-- Zero plus a fee of five is five. -/
theorem zero_add_five : 0 + 5 = 5 := sorry

end ZeroAddContract
