-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Checkpoint CP4, mathematics variant, twin, Part B: the contract a signals team handed to three
proving agents. A contract is a Lean file of definitions and statements with `sorry` in place of
every proof. This is course text: it is what was agreed.

If a schedule comes back after `c` minutes and after `d` minutes, it comes back after `c + d`
minutes and, when `d ≤ c`, after `c - d` minutes. The agent proves the two theorems. `Returns` is
the team's definition, copied here unchanged; a reply must keep it as it is.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace ReturnsContract

/-- `Returns s c`: every state of the schedule `s` comes back `c` minutes later. -/
def Returns (s : Nat → Nat) (c : Nat) : Prop := ∀ n, s (n + c) = s n

/-- Two return times add up to a return time. -/
theorem returns_add (s : Nat → Nat) (c d : Nat) (hc : Returns s c) (hd : Returns s d) :
    Returns s (c + d) := sorry

/-- The difference of two return times is a return time. -/
theorem returns_sub (s : Nat → Nat) (c d : Nat) (hc : Returns s c) (hd : Returns s d)
    (h : d ≤ c) : Returns s (c - d) := sorry

end ReturnsContract
