-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Checkpoint CP4, software variant, twin, Part B: the contract the team handed to three coding
agents. A contract is a Lean file of definitions and statements with `sorry` in place of the bodies
the agent writes and of every proof. This is course text: it is what was agreed.

The send screen shows how many people a newsletter will reach. The agent writes `recipients` and
proves the two theorems. `addNew` and `merge` are the mailer's own code, copied here unchanged; a
reply must keep them as they are.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace RecipientsContract

/-- `addNew sent xs`: the list `sent`, then each entry of `xs` that is not yet on the list being
built, in the order they come, so each subscriber is added the first time they come up. -/
def addNew (sent : List Nat) : List Nat → List Nat
  | [] => sent
  | x :: xs => if x ∈ sent then addNew sent xs else addNew (sent ++ [x]) xs

/-- The send list for the two subscriber lists `a` and `b`: one pass over both lists, starting
from an empty send list. -/
def merge (a b : List Nat) : List Nat := addNew [] (a ++ b)

/-- How many people the newsletter reaches: the agent writes it. -/
def recipients (a b : List Nat) : Nat := sorry

/-- `recipients` counts the send list, for every pair of lists. -/
theorem recipients_eq (a b : List Nat) : recipients a b = (merge a b).length := sorry

/-- The newsletter never reaches more people than the two lists have entries. -/
theorem recipients_le (a b : List Nat) : recipients a b ≤ a.length + b.length := sorry

end RecipientsContract
