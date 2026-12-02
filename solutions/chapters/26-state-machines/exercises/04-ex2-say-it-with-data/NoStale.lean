-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoStale
Core for lesson 26-04. The storage three ways, and your statement `NoStale`, tested against all
three.
-/
namespace NoStale

/-- The storage, with the flag the old code kept. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  stale : Bool
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored, the flag down. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [], stale := false }

/-- `lease`: a new token and a write under it. `deliver k`: a write under `k` arrives. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage. No rule touches `stale`. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The old storage: it accepts every sent write, and raises `stale` below the fence. -/
inductive StepU : Store → Act → Store → Prop where
  | lease (s : Store) :
      StepU s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      StepU s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }
  | acceptOld (s : Store) (k : Nat) (hk : k ∈ s.sent) (ho : k < s.fence) :
      StepU s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted, stale := true }

inductive ReachableU : Store → Prop where
  | start : ReachableU start
  | step (s t : Store) (a : Act) (hs : ReachableU s) (ha : StepU s a t) : ReachableU t

/-- The teammate's "fix": the branch that raised `stale` was deleted with the bug. -/
inductive StepF : Store → Act → Store → Prop where
  | lease (s : Store) :
      StepF s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | write (s : Store) (k : Nat) (hk : k ∈ s.sent) :
      StepF s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

inductive ReachableF : Store → Prop where
  | start : ReachableF start
  | step (s t : Store) (a : Act) (hs : ReachableF s) (ha : StepF s a t) : ReachableF t

/-- Two leases, then the newer write: in the fenced storage. -/
def afterTwo : Store := { issued := 2, sent := [2, 1], fence := 2, accepted := [2], stale := false }

theorem afterTwo_reachable : Reachable afterTwo :=
  Reachable.step _ _ (Act.deliver 2)
    (Reachable.step _ _ Act.lease
      (Reachable.step _ _ Act.lease Reachable.start (Step.lease _)) (Step.lease _))
    (Step.accept _ 2 (by decide) (by decide))

/-- Two leases, the newer write, then the older one: in the old storage. -/
def lateU : Store := { issued := 2, sent := [2, 1], fence := 1, accepted := [1, 2], stale := true }

theorem lateU_reachable : ReachableU lateU :=
  ReachableU.step _ _ (Act.deliver 1)
    (ReachableU.step _ _ (Act.deliver 2)
      (ReachableU.step _ _ Act.lease
        (ReachableU.step _ _ Act.lease ReachableU.start (StepU.lease _)) (StepU.lease _))
      (StepU.accept _ 2 (by decide) (by decide)))
    (StepU.acceptOld _ 1 (by decide) (by decide))

/-- The same four events in the teammate's storage. -/
def lateF : Store := { issued := 2, sent := [2, 1], fence := 1, accepted := [1, 2], stale := false }

theorem lateF_reachable : ReachableF lateF :=
  ReachableF.step _ _ (Act.deliver 1)
    (ReachableF.step _ _ (Act.deliver 2)
      (ReachableF.step _ _ Act.lease
        (ReachableF.step _ _ Act.lease ReachableF.start (StepF.lease _)) (StepF.lease _))
      (StepF.write _ 2 (by decide)))
    (StepF.write _ 1 (by decide))

-- >>> GAP s1 (core): the storage holds no stale write, stated over what it keeps.
def NoStale (s : Store) : Prop :=
  ∀ j ∈ s.accepted, j ≤ s.fence
-- <<< GAP s1

theorem holds_fenced (t : Store) (h : Reachable t) : NoStale t := by
  -- >>> GAP g1 (core): induction on the run, then take each step apart.
  induction h with
  | start =>
    unfold NoStale
    decide
  | step s u a hs ha ih =>
    unfold NoStale at ih ⊢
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
  -- <<< GAP g1

theorem kills_unfenced : ∃ s, ReachableU s ∧ ¬ NoStale s := by
  -- >>> GAP g2 (core): name a reachable state where your statement is false.
  refine ⟨lateU, lateU_reachable, ?_⟩
  unfold NoStale
  decide
  -- <<< GAP g2

theorem kills_flagless : ∃ s, ReachableF s ∧ ¬ NoStale s := by
  -- >>> GAP g3 (core): name a reachable state where your statement is false.
  refine ⟨lateF, lateF_reachable, ?_⟩
  unfold NoStale
  decide
  -- <<< GAP g3

/-- For every `n`: `n`, then `n + 1`, accepted in that order, is not stale. -/
theorem holds_in_order (n : Nat) :
    NoStale { issued := n + 1, sent := [n + 1, n], fence := n + 1, accepted := [n + 1, n],
              stale := false } := by
  -- >>> GAP g4 (core): every accepted token is in a two-element list.
  unfold NoStale
  show ∀ j ∈ [n + 1, n], j ≤ n + 1
  intro j hj
  simp at hj
  omega
  -- <<< GAP g4

/-- For every `n` and older log `l`: `n` accepted after `n + 1` is stale, flag or no flag. -/
theorem kills_stale_under (n : Nat) (l : List Nat) :
    ¬ NoStale { issued := n + 1, sent := [n + 1, n], fence := n, accepted := n :: (n + 1) :: l,
                stale := false } := by
  -- >>> GAP g5 (core): find the accepted token your statement rejects.
  unfold NoStale
  show ¬ ∀ j ∈ n :: (n + 1) :: l, j ≤ n
  intro h
  have h1 := h (n + 1) (by simp)
  omega
  -- <<< GAP g5

/-- For every `n`: `n` accepted after `n + 2` is stale too. -/
theorem kills_skip_back (n : Nat) :
    ¬ NoStale { issued := n + 2, sent := [n + 2, n + 1, n], fence := n,
                accepted := [n, n + 2, n + 1], stale := false } := by
  -- >>> GAP g6 (core): find the accepted token your statement rejects.
  unfold NoStale
  show ¬ ∀ j ∈ [n, n + 2, n + 1], j ≤ n
  intro h
  have h1 := h (n + 2) (by simp)
  omega
  -- <<< GAP g6

/-- `holds_fenced` applied to a real run: two leases, then the newer write. -/
theorem holds_fenced_witness : NoStale afterTwo :=
  holds_fenced afterTwo afterTwo_reachable

end NoStale
