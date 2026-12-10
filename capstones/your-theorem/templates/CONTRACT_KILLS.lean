-- SPDX-License-Identifier: MIT
/-!
# CONTRACT_KILLS
Wrong implementations your contract must reject, one kill theorem each. Copy this file next to
your `CONTRACT.lean` and replace the example. The definitions are copied from the contract,
because the contract you hand over holds only what the implementer must meet.

Write at least two wrong implementations, each a slip someone could make, and for each one prove
false the statement of the contract that rejects it. If a wrong implementation meets every
statement, your contract has a gap: add the statement that rejects it, or record in
`DECISIONS.md` why no statement can.

The copied definitions must stay the contract's: a weaker copy proves the kills about another
contract. `./prove ai-check CONTRACT_KILLS.lean --against CONTRACT.lean` fails, since this file
implements nothing, but each `definition-bodies` line it prints should name only a definition the
contract leaves to the implementer.
-/
namespace YourContractKills

structure State where
  count : Nat
  limit : Nat
  deriving Repr, DecidableEq

inductive Event where
  | add (k : Nat)
  | raise (m : Nat)
  | reset
  deriving Repr, DecidableEq

inductive Step : State → Event → State → Prop where
  | add (s : State) (k : Nat) (h : s.count + k ≤ s.limit) :
      Step s (Event.add k) { count := s.count + k, limit := s.limit }
  | raise (s : State) (m : Nat) :
      Step s (Event.raise m) { count := s.count, limit := s.limit + m }
  | reset (s : State) :
      Step s Event.reset { count := 0, limit := s.limit }

def Safe (s : State) : Prop := s.count ≤ s.limit

/-- An example to replace. The slip: it adds without checking the limit. -/
def stepNoCheck : State → Event → Option State
  | s, Event.add k => some { count := s.count + k, limit := s.limit }
  | s, Event.raise m => some { count := s.count, limit := s.limit + m }
  | s, Event.reset => some { count := 0, limit := s.limit }

/-- The safety statement rejects it: adding 3 to 4 passes the limit 5. -/
theorem noCheck_killed : ¬ ∀ (s s' : State) (e : Event),
    Safe s → stepNoCheck s e = some s' → Safe s' := by
  intro h
  have h1 := h { count := 4, limit := 5 } { count := 7, limit := 5 } (Event.add 3)
    (by simp [Safe]) (by decide)
  simp [Safe] at h1

end YourContractKills
