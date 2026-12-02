-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ConfigCommit.Hidden
open ConfigCommit

/-- Witness: `inv_step` applied to the first step of a run with two replicas, from the start. -/
-- @lesson 26-03
theorem inv_step_witness :
    Inv { working := 1, prepared := 1, committed := 0, aborted := 0,
          decision := Decision.undecided } :=
  inv_step (start 2) _ Act.prepare (inv_start 2) (Step.prepare (start 2) rfl (by decide))

/-- Witness: `inv_agreement` applied at the start of a run with three replicas. -/
-- @lesson 26-03
theorem inv_agreement_witness : Agreement (start 3) :=
  inv_agreement (start 3) (inv_start 3)

/-- Three replicas: two prepare, one refuses, the coordinator aborts, and both prepared replicas
drop the change. A state with three aborted replicas, built rule by rule. -/
-- @lesson 26-01
theorem all_aborted_reachable :
    Reachable 3 { working := 0, prepared := 0, committed := 0, aborted := 3,
                  decision := Decision.abort } :=
  Reachable.step _ _ Act.applyAbort
    (Reachable.step _ _ Act.applyAbort
      (Reachable.step _ _ Act.decideAbort
        (Reachable.step _ _ Act.refuse
          (Reachable.step _ _ Act.prepare
            (Reachable.step _ _ Act.prepare (Reachable.start)
              (Step.prepare (start 3) rfl (by decide)))
            (Step.prepare _ rfl (by decide)))
          (Step.refuse _ rfl (by decide)))
        (Step.decideAbort _ rfl))
      (Step.applyAbort _ rfl (by decide)))
    (Step.applyAbort _ rfl (by decide))

/-- Witness: `agreement` applied to the reachable state where all three replicas aborted. -/
-- @lesson 26-03
theorem agreement_witness :
    Agreement { working := 0, prepared := 0, committed := 0, aborted := 3,
                decision := Decision.abort } :=
  agreement 3 _ all_aborted_reachable

/-- Three replicas: all prepare, the coordinator commits, and all three switch. -/
-- @lesson 26-01
theorem all_committed_reachable : Reachable 3 allCommitted :=
  Reachable.step _ _ Act.applyCommit
    (Reachable.step _ _ Act.applyCommit
      (Reachable.step _ _ Act.applyCommit
        (Reachable.step _ _ Act.decideCommit
          (Reachable.step _ _ Act.prepare
            (Reachable.step _ _ Act.prepare
              (Reachable.step _ _ Act.prepare (Reachable.start)
                (Step.prepare (start 3) rfl (by decide)))
              (Step.prepare _ rfl (by decide)))
            (Step.prepare _ rfl (by decide)))
          (Step.decideCommit _ rfl rfl rfl))
        (Step.applyCommit _ rfl (by decide)))
      (Step.applyCommit _ rfl (by decide)))
    (Step.applyCommit _ rfl (by decide))

/-- `inv_all_committed` is about a state that some run reaches: all three replicas committed. -/
-- @lesson 26-03
theorem all_committed_agrees : Agreement allCommitted :=
  inv_agreement allCommitted inv_all_committed

/-- The counterexample to induction for `Agreement` alone: commit decided, one replica prepared,
one aborted, none committed. Your invariant rules it out, because `applyCommit` leads from it to
a state that disagrees. -/
-- @lesson 26-03
theorem cti_excluded :
    ¬ Inv { working := 0, prepared := 1, committed := 0, aborted := 1,
            decision := Decision.commit } :=
  fun h =>
    inv_agreement _ (inv_step _ _ Act.applyCommit h (Step.applyCommit _ rfl (by decide)))
      ⟨by decide, by decide⟩

-- The correct protocol, two replicas: the checker sees every reachable state and none disagrees.
-- @lesson 26-02
#guard check correctNext allActs disagree (start 2) 200 == Report.complete

-- The early-commit coordinator, two replicas: the checker reports a trace.
-- @lesson 26-02
#guard check mutantNext allActs disagree (start 2) 200 ==
  Report.violation [Act.prepare, Act.refuse, Act.decideCommit, Act.applyCommit]

end ConfigCommit.Hidden
