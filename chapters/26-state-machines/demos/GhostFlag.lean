-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GhostFlag
A teammate's model of the storage after the fencing fix. The old, unfenced model set a flag,
`stale`, whenever an old write landed, and the safety theorem says the flag stays `false`. The
theorem below builds, with no warning. Does this storage refuse old writes?
-/
namespace GhostFlag

/-- The storage model with the teammate's flag. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  stale : Bool
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored, no stale write seen. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [], stale := false }

/-- `lease`: the next token is issued and its holder sends a write. `deliver k`: a write sent
under token `k` arrives. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The teammate's storage after the fix. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | write (s : Store) (k : Nat) (hk : k ∈ s.sent) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

/-- The states some run can reach from `start`. -/
inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The teammate's safety theorem: the stale flag is never set. -/
theorem never_stale (t : Store) (h : Reachable t) : t.stale = false := by
  induction h with
  | start => rfl
  | step s u a hs ha ih =>
    cases ha with
    | lease => exact ih
    | write k hk => exact ih

/-- Two leases, then the newer write, then the older one. -/
def late : Store :=
  { issued := 2, sent := [2, 1], fence := 1, accepted := [1, 2], stale := false }

/-- `late` is reachable: a run gets there in four events. -/
theorem late_reachable : Reachable late := by
  have h1 : Reachable { start with issued := 1, sent := [1] } :=
    Reachable.step _ _ Act.lease Reachable.start (Step.lease start)
  have h2 : Reachable { start with issued := 2, sent := [2, 1] } :=
    Reachable.step _ _ Act.lease h1 (Step.lease _)
  have h3 : Reachable { start with issued := 2, sent := [2, 1], fence := 2, accepted := [2] } :=
    Reachable.step _ _ (Act.deliver 2) h2 (Step.write _ 2 (by decide))
  exact Reachable.step _ _ (Act.deliver 1) h3 (Step.write _ 1 (by decide))

/-- In `late`, the storage accepted token 2 and then token 1: the fence went down. -/
example : late.accepted = [1, 2] ∧ late.fence = 1 ∧ late.stale = false := by decide

end GhostFlag
