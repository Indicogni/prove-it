-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Checkpoint CP4, software variant, Part B: the contract the team handed to three coding agents. A
contract is a Lean file of definitions and statements with `sorry` in place of the bodies the agent
writes and of every proof. This is course text: it is what was agreed.

The webhook dashboard shows how many distinct events a log holds. The agent writes `distinct` and
proves the two theorems. `remove` and `dedup` are the receiver's own code, copied here unchanged; a
reply must keep them as they are.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace DistinctContract

/-- `remove x ids`: the list `ids` with every copy of `x` taken out, the rest in order. -/
def remove (x : Nat) : List Nat → List Nat
  | [] => []
  | y :: ys => if y = x then remove x ys else y :: remove x ys

/-- The deduplicator: the first delivery of each event is kept, later deliveries of the same event
are dropped. -/
def dedup : List Nat → List Nat
  | [] => []
  | x :: xs => x :: remove x (dedup xs)

/-- The number of distinct events in a log: the agent writes it. -/
def distinct : List Nat → Nat := sorry

/-- `distinct` counts what the deduplicator keeps, for every log. -/
theorem distinct_eq (xs : List Nat) : distinct xs = (dedup xs).length := sorry

/-- A log never holds more distinct events than deliveries. -/
theorem distinct_le (xs : List Nat) : distinct xs ≤ xs.length := sorry

end DistinctContract
