-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CutoverPhase
A blue-green cutover: a service moves its traffic from the old version to the new one. While it
drains, it takes no new requests; it switches once the old version has finished its last one.
The safety property says that once the new version has served a request, the old version serves
none. What must an invariant say in each phase for the induction to go through?
-/
namespace CutoverPhase

/-- Which version takes requests: the old one, none while the old one drains, or the new one. -/
inductive Phase where
  | old
  | draining
  | new
  deriving Repr, DecidableEq

/-- The phase, the requests the old version is still serving, and the requests the new version
has served. -/
structure Cutover where
  phase : Phase
  oldBusy : Nat
  newServed : Nat
  deriving Repr, DecidableEq

/-- The old version takes the traffic, and nothing is in progress. -/
def start : Cutover := { phase := Phase.old, oldBusy := 0, newServed := 0 }

/-- What can happen next. -/
inductive Act where
  | request
  | finish
  | drain
  | switch
  deriving Repr, DecidableEq

/-- One step. A request goes to the version that takes traffic in the current phase; the old
version finishes its requests in any phase; the operator starts draining, and switches once the
old version is idle. -/
inductive Step : Cutover → Act → Cutover → Prop where
  | requestOld (s : Cutover) (hp : s.phase = Phase.old) :
      Step s Act.request { s with oldBusy := s.oldBusy + 1 }
  | requestNew (s : Cutover) (hp : s.phase = Phase.new) :
      Step s Act.request { s with newServed := s.newServed + 1 }
  | finish (s : Cutover) (hb : 0 < s.oldBusy) :
      Step s Act.finish { s with oldBusy := s.oldBusy - 1 }
  | drain (s : Cutover) (hp : s.phase = Phase.old) :
      Step s Act.drain { s with phase := Phase.draining }
  | switch (s : Cutover) (hp : s.phase = Phase.draining) (hb : s.oldBusy = 0) :
      Step s Act.switch { s with phase := Phase.new }

/-- The states some run reaches from `start`. -/
inductive Reachable : Cutover → Prop where
  | start : Reachable start
  | step (s t : Cutover) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- Safety: once the new version has served a request, the old version serves none. -/
def OneVersion (s : Cutover) : Prop := 0 < s.newServed → s.oldBusy = 0

/-- A state in the old phase in which the new version has served a request. No run reaches it. -/
def mixed : Cutover := { phase := Phase.old, oldBusy := 0, newServed := 1 }

/-- `OneVersion` alone is not inductive: `mixed` satisfies it, and one request breaks it. -/
theorem mixed_steps_out : OneVersion mixed ∧ ∃ t, Step mixed Act.request t ∧ ¬ OneVersion t := by
  refine ⟨?_, _, Step.requestOld mixed rfl, ?_⟩
  · unfold OneVersion
    decide
  · unfold OneVersion
    decide

/-- The invariant says something different in each phase: in the new phase the old version is
idle, and the new version has served only in the new phase. -/
def CutoverInv (s : Cutover) : Prop :=
  (s.phase = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed → s.phase = Phase.new)

/-- From any state that satisfies the invariant, every step keeps it. -/
theorem cutover_step (s t : Cutover) (a : Act) (h : CutoverInv s) (ha : Step s a t) :
    CutoverInv t := by
  obtain ⟨h1, h2⟩ := h
  cases ha with
  | requestOld hp =>
    show (s.phase = Phase.new → s.oldBusy + 1 = 0) ∧ (0 < s.newServed → s.phase = Phase.new) -- @at p3
    simp_all -- @at p4
  | requestNew hp =>
    show (s.phase = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed + 1 → s.phase = Phase.new)
    exact ⟨h1, fun _ => hp⟩
  | finish hb =>
    show (s.phase = Phase.new → s.oldBusy - 1 = 0) ∧ (0 < s.newServed → s.phase = Phase.new)
    refine ⟨fun hn => ?_, h2⟩
    have h0 := h1 hn
    omega
  | drain hp =>
    show (Phase.draining = Phase.new → s.oldBusy = 0) ∧
      (0 < s.newServed → Phase.draining = Phase.new) -- @at p1
    simp_all -- @at p2
  | switch hp hb =>
    show (Phase.new = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed → Phase.new = Phase.new)
    exact ⟨fun _ => hb, fun _ => rfl⟩

/-- The invariant gives safety. -/
theorem cutover_safe (s : Cutover) (h : CutoverInv s) : OneVersion s := by
  obtain ⟨h1, h2⟩ := h
  intro hn
  exact h1 (h2 hn)

/-- Safety in every reachable state. -/
theorem one_version (t : Cutover) (h : Reachable t) : OneVersion t := by
  apply cutover_safe
  induction h with
  | start => unfold CutoverInv; decide
  | step s u a hs ha ih => exact cutover_step s u a ih ha

end CutoverPhase
