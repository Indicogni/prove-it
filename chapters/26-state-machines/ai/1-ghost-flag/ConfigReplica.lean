-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConfigReplica
AI item 26-ai1. An assistant's model of a config-service replica and its proof of the contract
"a replica never rolls back to an older config version", copied unchanged from
`output/ConfigReplica.lean.txt`. Below them: a correct replica, and the statement and theorems you
write. Config contents, clocks and the network are left out: only version numbers matter here.
-/
namespace ConfigReplica

/-! ## The assistant's model, as delivered -/

/-- One replica of the config service: the newest version published, the version the replica
runs, the versions it applied (newest first), and a flag. -/
structure Replica where
  published : Nat
  current : Nat
  history : List Nat
  rolledBack : Bool
  deriving Repr, DecidableEq

/-- Nothing published, version 0 running, nothing applied, the flag down. -/
def start : Replica := { published := 0, current := 0, history := [], rolledBack := false }

/-- `publish`: a new version becomes available. `apply v`: the replica applies version `v` by
itself. `batch v`: a resync batch tells the replica to apply version `v`. -/
inductive Act where
  | publish
  | apply (v : Nat)
  | batch (v : Nat)
  deriving Repr, DecidableEq

/-- The assistant's replica. The old single-apply path raised `rolledBack` when it applied an
older version; the new one refuses older versions. The batch path is new. -/
inductive Step : Replica → Act → Replica → Prop where
  | publish (s : Replica) :
      Step s Act.publish { s with published := s.published + 1 }
  | apply (s : Replica) (v : Nat) (hv : v ≤ s.published) (hc : s.current ≤ v) :
      Step s (Act.apply v) { s with current := v, history := v :: s.history }
  | batch (s : Replica) (v : Nat) (hv : v ≤ s.published) :
      Step s (Act.batch v) { s with current := v, history := v :: s.history }

/-- The states some run of the assistant's replica reaches. -/
inductive Reachable : Replica → Prop where
  | start : Reachable start
  | step (s t : Replica) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The contract's "never roll back", as the assistant stated and proved it. -/
theorem never_rolls_back (t : Replica) (h : Reachable t) : t.rolledBack = false := by
  induction h with
  | start => rfl
  | step s u a hs ha ih =>
    cases ha with
    | publish => exact ih
    | apply v hv hc => exact ih
    | batch v hv => exact ih

/-! ## A correct replica, for comparison -/

/-- Both paths refuse a version older than the one running. -/
inductive StepC : Replica → Act → Replica → Prop where
  | publish (s : Replica) :
      StepC s Act.publish { s with published := s.published + 1 }
  | apply (s : Replica) (v : Nat) (hv : v ≤ s.published) (hc : s.current ≤ v) :
      StepC s (Act.apply v) { s with current := v, history := v :: s.history }
  | batch (s : Replica) (v : Nat) (hv : v ≤ s.published) (hc : s.current ≤ v) :
      StepC s (Act.batch v) { s with current := v, history := v :: s.history }

/-- The states some run of the correct replica reaches. -/
inductive ReachableC : Replica → Prop where
  | start : ReachableC start
  | step (s t : Replica) (a : Act) (hs : ReachableC s) (ha : StepC s a t) : ReachableC t

/-- Two versions published, version 2 applied: in the correct replica. -/
def onTwo : Replica := { published := 2, current := 2, history := [2], rolledBack := false }

theorem onTwo_reachable : ReachableC onTwo :=
  ReachableC.step _ _ (Act.apply 2)
    (ReachableC.step _ _ Act.publish
      (ReachableC.step _ _ Act.publish ReachableC.start (StepC.publish _)) (StepC.publish _))
    (StepC.apply _ 2 (by decide) (by decide))

/-! ## Your statement and your evidence -/

-- >>> GAP s1 (ai): the replica never rolled back, stated over the versions it applied.
def NoRollback (s : Replica) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- Your statement holds in every reachable state of the correct replica. -/
theorem holds_correct (t : Replica) (h : ReachableC t) : NoRollback t := by
  -- >>> GAP g1 (ai): induction on the run, then take each step apart.
  sorry -- GAP
  -- <<< GAP g1

/-- It fails in some reachable state of the assistant's replica. -/
theorem kills_assistant : ∃ s, Reachable s ∧ ¬ NoRollback s := by
  -- >>> GAP g2 (ai): find a run of the assistant's replica that rolls back, and its last state.
  sorry -- GAP
  -- <<< GAP g2

/-- For every `n`: versions `n` and then `n + 1`, applied in that order, are no rollback. -/
theorem holds_family (n : Nat) :
    NoRollback { published := n + 1, current := n + 1, history := [n + 1, n],
                 rolledBack := false } := by
  -- >>> GAP g3 (ai): every applied version is in a two-element list.
  sorry -- GAP
  -- <<< GAP g3

/-- For every `n`: `n` applied after `n + 1` is a rollback, even with the flag down. -/
theorem kills_family (n : Nat) :
    ¬ NoRollback { published := n + 1, current := n, history := [n, n + 1],
                   rolledBack := false } := by
  -- >>> GAP g4 (ai): find the applied version your statement rejects.
  sorry -- GAP
  -- <<< GAP g4

/-- For every `n`: `n` applied after `n + 2`, with `n + 1` before both, is a rollback, even with the
flag down. -/
theorem kills_skip_back (n : Nat) :
    ¬ NoRollback { published := n + 2, current := n, history := [n, n + 2, n + 1],
                   rolledBack := false } := by
  -- >>> GAP g5 (ai): find the applied version your statement rejects.
  sorry -- GAP
  -- <<< GAP g5

/-- For every `n` and every older history `l`: `n` applied after `n + 1` is a rollback, even with
the flag down, however long the history is. -/
theorem kills_rollback_under (n : Nat) (l : List Nat) :
    ¬ NoRollback { published := n + 1, current := n, history := n :: (n + 1) :: l,
                   rolledBack := false } := by
  -- >>> GAP g6 (ai): find the applied version your statement rejects.
  sorry -- GAP
  -- <<< GAP g6

/-- `holds_correct` applied to a real run of the correct replica. -/
theorem holds_correct_witness : NoRollback onTwo :=
  holds_correct onTwo onTwo_reachable

end ConfigReplica
