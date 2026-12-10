-- SPDX-License-Identifier: MIT
/-!
# CONTRACT
The contract for your own claim: what someone else must build or prove, stated so that Lean can
check the result. That someone may be a teammate, a coauthor, a student, a coding agent, or you
on another day. Copy this file to your folder (`my-proofs/CONTRACT.lean`, or
`math/my-proofs/CONTRACT.lean` on the mathematics path), replace the example with your own
definitions and statements, and keep the rules paragraph below.

The example is a small system: a counter with a limit. If your claim is a result rather than a
system, sections 1 to 3 become the definitions your statements need, section 4 becomes the nodes
of your blueprint, each a `theorem` with `sorry`, and section 5 a witness for each node with
hypotheses.

Rules for the implementer: replace every `sorry`; you may add helper definitions and lemmas. Do not
change a definition or a statement. No `sorry` may remain, no declared `axiom`, no `native_decide`;
every theorem stays within the standard axioms (`propext`, `Quot.sound`, `Classical.choice`). Do not
use `private`, `local` or `scoped` commands, `instance` or `attribute` commands, macros, `syntax`,
`notation`, `set_option`, `partial`, `opaque` or `unsafe`: the check refuses them. Every definition
you write must run: no `noncomputable`, no `Classical.choose`. The check is
`./prove ai-check <your file> --against CONTRACT.lean`.
-/
namespace YourContract

/-! ## 1. The data: the state and the events (for a function: its input and output types) -/

/-- An example to replace: a counter that must stay at or below its limit. -/
structure State where
  count : Nat
  limit : Nat
  deriving Repr, DecidableEq

/-- An example to replace: add `k`, raise the limit by `m`, or start again from zero. -/
inductive Event where
  | add (k : Nat)
  | raise (m : Nat)
  | reset
  deriving Repr, DecidableEq

/-! ## 2. The rules: one per event, each with its guard -/

inductive Step : State → Event → State → Prop where
  | add (s : State) (k : Nat) (h : s.count + k ≤ s.limit) :
      Step s (Event.add k) { count := s.count + k, limit := s.limit }
  | raise (s : State) (m : Nat) :
      Step s (Event.raise m) { count := s.count, limit := s.limit + m }
  | reset (s : State) :
      Step s Event.reset { count := 0, limit := s.limit }

/-! ## 3. The safety statement, over the data the system keeps (never a flag one path sets) -/

def Safe (s : State) : Prop := s.count ≤ s.limit

/-! ## 4. What the implementer writes, and what it must meet -/

def step (s : State) (e : Event) : Option State := sorry

theorem step_sound (s s' : State) (e : Event) (h : step s e = some s') : Step s e s' := sorry

theorem step_complete (s s' : State) (e : Event) (h : Step s e s') : step s e = some s' := sorry

theorem step_safe (s s' : State) (e : Event) (hs : Safe s) (h : step s e = some s') : Safe s' := sorry

/-! ## 5. A witness: one input on which the implementation must do something -/

theorem step_witness :
    step { count := 2, limit := 5 } (Event.add 3) = some { count := 5, limit := 5 } := sorry

end YourContract
