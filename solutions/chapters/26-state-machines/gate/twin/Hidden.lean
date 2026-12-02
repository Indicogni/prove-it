-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TokenRing.Hidden
open TokenRing

/-- Witness: `ringInv_step` applied to the first step of a ring of three writers: the holder
passes the token on. -/
-- @lesson 26-03
theorem ringInv_step_witness :
    RingInv { idle := 3, holders := 0, inCS := 0, inFlight := 1, mode := Mode.running } :=
  ringInv_step (start 2) _ Act.pass (ringInv_start 2) (Step.pass (start 2) (by decide))

/-- Witness: `ringInv_safe` applied at the start of a ring of four writers. -/
-- @lesson 26-03
theorem ringInv_safe_witness : MutualExclusion (start 3) :=
  ringInv_safe (start 3) (ringInv_start 3)

/-- Three writers: the holder passes the token, the network loses it, the monitor times out and
makes a new one for an idle writer, and that writer enters. Built rule by rule. -/
-- @lesson 26-01
theorem regenerated_reachable :
    Reachable 2 { idle := 2, holders := 0, inCS := 1, inFlight := 0, mode := Mode.running } :=
  Reachable.step _ _ Act.enter
    (Reachable.step _ _ Act.regenerate
      (Reachable.step _ _ Act.timeout
        (Reachable.step _ _ Act.lose
          (Reachable.step _ _ Act.pass Reachable.start (Step.pass (start 2) (by decide)))
          (Step.lose _ (by decide)))
        (Step.timeout _ rfl rfl))
      (Step.regenerate _ rfl (by decide)))
    (Step.enter _ (by decide))

/-- Witness: `mutual_exclusion` applied to the reachable state after a lost token was replaced. -/
-- @lesson 26-03
theorem mutual_exclusion_witness :
    MutualExclusion { idle := 2, holders := 0, inCS := 1, inFlight := 0, mode := Mode.running } :=
  mutual_exclusion 2 _ regenerated_reachable

/-- `ringInv_one_appending` is about a state that some run reaches: one writer appends. -/
-- @lesson 26-03
theorem one_appending_safe : MutualExclusion oneAppending :=
  ringInv_safe oneAppending ringInv_one_appending

/-- The counterexample to induction for `MutualExclusion` alone: one writer appends while another
holds a copy of the token. Your invariant rules it out, because `enter` leads from it to two
writers appending. -/
-- @lesson 26-03
theorem cti_excluded :
    ¬ RingInv { idle := 1, holders := 1, inCS := 1, inFlight := 0, mode := Mode.running } :=
  fun h =>
    absurd (ringInv_safe _ (ringInv_step _ _ Act.enter h (Step.enter _ (by decide))))
      (by unfold MutualExclusion; decide)

/-- The counterexample to induction for "at most one copy" alone: the monitor recovers while a
writer still holds the token. Your invariant rules it out: `regenerate` makes a second copy, and
two `enter` steps put two writers in the log. -/
-- @lesson 26-03
theorem recovery_cti_excluded :
    ¬ RingInv { idle := 2, holders := 1, inCS := 0, inFlight := 0, mode := Mode.recovering } :=
  fun h =>
    have h1 := ringInv_step _ _ Act.regenerate h (Step.regenerate _ rfl (by decide))
    have h2 := ringInv_step _ _ Act.enter h1 (Step.enter _ (by decide))
    have h3 := ringInv_step _ _ Act.enter h2 (Step.enter _ (by decide))
    absurd (ringInv_safe _ h3) (by unfold MutualExclusion; decide)

/-- A lost token: no copy is left anywhere. Your invariant must allow it, since a run reaches it. -/
-- @lesson 26-03
theorem ringInv_token_lost :
    RingInv { idle := 3, holders := 0, inCS := 0, inFlight := 0, mode := Mode.running } :=
  ringInv_step _ _ Act.lose ringInv_step_witness (Step.lose _ (by decide))

/-- Recovery: the monitor has timed out, and no copy is left. A run reaches it. -/
-- @lesson 26-03
theorem ringInv_recovering :
    RingInv { idle := 3, holders := 0, inCS := 0, inFlight := 0, mode := Mode.recovering } :=
  ringInv_step _ _ Act.timeout ringInv_token_lost (Step.timeout _ rfl rfl)

-- The correct ring, three writers: the checker sees every reachable state and none is bad.
-- @lesson 26-02
#guard check correctNext allActs twoAppending (start 2) 200 == Report.complete

-- The impatient writer, three writers: the checker reports a trace.
-- @lesson 26-02
#guard check mutantNext allActs twoAppending (start 2) 200 ==
  Report.violation [Act.enter, Act.regenerate, Act.enter]

end TokenRing.Hidden
