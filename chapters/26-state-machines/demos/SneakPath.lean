-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SneakPath
The fenced storage with one more code path, `sneak`: a write whose token is below the fence is
added to the log, and the fence is left alone. Does `noStaleWrite_reachable` still go through? Is
the state `stale_reached` one where an older write landed after a newer one? Which of the two
statements, the one over the log and the fence or the one over the log alone, notices?
-/
namespace SneakPath

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [] }

/-- `lease`: the lock service issues the next token, and its holder sends a write under it.
`deliver k`: the network delivers a write sent under token `k`. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage: it accepts a write only if its token is at least the fence. A write
stays in `sent`, so the network may deliver it again, late, or never. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }
  | sneak (s : Store) (k : Nat) (hk : k ∈ s.sent) (hlt : k < s.fence) :
      Step s (Act.deliver k) { s with accepted := k :: s.accepted }

/-- The states some run can reach from `start`. -/
inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-! ## Safety stated over the data -/

/-- No accepted write carries a token above the fence. -/
def NoStaleWrite (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.fence

/-- Every reachable state keeps the log below the fence. Which step changes the log? -/
theorem noStaleWrite_reachable (t : Store) (h : Reachable t) : NoStaleWrite t := by
  induction h with
  | start =>
    unfold NoStaleWrite
    decide
  | step s u a hs ha ih =>
    unfold NoStaleWrite at ih ⊢
    cases ha with
    | lease =>
      show ∀ j ∈ s.accepted, j ≤ s.fence
      exact ih
    | accept k hk hf =>
      show ∀ j ∈ k :: s.accepted, j ≤ k
      intro j hj
      rcases List.mem_cons.mp hj with h1 | h1
      · omega
      · have hj' := ih j h1
        omega
    | sneak k hk hlt =>
      show ∀ j ∈ k :: s.accepted, j ≤ s.fence
      intro j hj
      rcases List.mem_cons.mp hj with h1 | h1
      · omega
      · exact ih j h1

/-- The log is newest first: each token in it is at least every token accepted before it. -/
def NewestFirst : List Nat → Prop
  | [] => True
  | k :: rest => (∀ j ∈ rest, j ≤ k) ∧ NewestFirst rest

/-- Two leases, the write under token 2, then the sneak path logs token 1 below the fence. -/
theorem stale_reached : Reachable { issued := 2, sent := [2, 1], fence := 2, accepted := [1, 2] } :=
  Reachable.step _ _ (Act.deliver 1)
    (Reachable.step _ _ (Act.deliver 2)
      (Reachable.step _ _ Act.lease (Reachable.step _ _ Act.lease Reachable.start (Step.lease _))
        (Step.lease _))
      (Step.accept _ 2 (by decide) (by decide)))
    (Step.sneak _ 1 (by decide) (by decide))

/-- The log of `stale_reached` is not newest first: token 1 was accepted after token 2. -/
theorem stale_breaks_newestFirst :
    ¬ NewestFirst
      ({ issued := 2, sent := [2, 1], fence := 2, accepted := [1, 2] } : Store).accepted := by
  intro h
  have h2 := h.1 2 (by decide)
  omega

end SneakPath
