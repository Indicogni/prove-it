-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunMutantsEvidence
Maintainer evidence for 26-01-ex2 (kills item): two wrong definitions of `Run` that the first four
locked theorems accept and the two kills added in fixer round 2 refuse. `RunFirst` checks only
the first event; `RunNoEnd` ignores the end state after the last event. For each, the four old
theorems are proved, and the negation of the new kill is proved, so the kill fails on it.
-/
namespace RunMutantsEvidence

/-- Where the one lease is. Each field counts the copies of the lease in one place. -/
structure Lease where
  server : Nat
  inFlight : Nat
  leaders : Nat
  deriving Repr, DecidableEq

/-- The lock service starts with the lease at the server. -/
def start : Lease := { server := 1, inFlight := 0, leaders := 0 }

/-- What can happen next. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Lease → Act → Lease → Prop where
  | grant (s : Lease) (h : 0 < s.server) :
      Step s Act.grant { s with server := s.server - 1, inFlight := s.inFlight + 1 }
  | deliver (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.deliver { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
  | release (s : Lease) (h : 0 < s.leaders) :
      Step s Act.release { s with server := s.server + 1, leaders := s.leaders - 1 }
  | drop (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.drop { s with inFlight := s.inFlight - 1 }

/-- The states some run can reach from `start`. -/
inductive Reachable : Lease → Prop where
  | start : Reachable start
  | step (s t : Lease) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- `n` rounds of the handoff: grant, deliver, release, `n` times. -/
def cycle : Nat → List Act
  | 0 => []
  | n + 1 => Act.grant :: Act.deliver :: Act.release :: cycle n

/-- Mutant 1: only the first event is checked; the rest of the list and the end state are ignored. -/
def RunFirst (s : Lease) (acts : List Act) (t : Lease) : Prop :=
  match acts with
  | [] => s = t
  | a :: _ => ∃ u, Step s a u

/-- Mutant 2: every event is checked, but after the last one the end state is ignored. -/
def RunNoEnd (s : Lease) (acts : List Act) (t : Lease) : Prop :=
  match acts with
  | [] => s = t
  | a :: rest => ∃ u, Step s a u ∧ (rest = [] ∨ RunNoEnd u rest t)

theorem first_holds_two :
    RunFirst start [Act.grant, Act.deliver] { server := 0, inFlight := 0, leaders := 1 } :=
  ⟨_, Step.grant start (by decide)⟩

theorem first_kills_stay : ¬ RunFirst start [] { server := 0, inFlight := 0, leaders := 1 } := by
  unfold RunFirst
  decide

theorem first_holds_cycle (n : Nat) : RunFirst start (cycle n) start := by
  cases n with
  | zero => rfl
  | succ k => exact ⟨_, Step.grant start (by decide)⟩

theorem first_kills_wrong_event (u : Lease) : ¬ RunFirst start [Act.deliver] u := by
  intro h
  obtain ⟨v, hv⟩ := h
  cases hv with
  | deliver hd => simp [start] at hd

/-- `kills_bad_second` fails on mutant 1: grant then release is accepted for some end state. -/
theorem first_breaks_kills_bad_second : ¬ ∀ u, ¬ RunFirst start [Act.grant, Act.release] u :=
  fun h => h start ⟨_, Step.grant start (by decide)⟩

theorem noEnd_holds_two :
    RunNoEnd start [Act.grant, Act.deliver] { server := 0, inFlight := 0, leaders := 1 } :=
  ⟨_, Step.grant start (by decide), Or.inr ⟨_, Step.deliver _ (by decide), Or.inl rfl⟩⟩

theorem noEnd_kills_stay : ¬ RunNoEnd start [] { server := 0, inFlight := 0, leaders := 1 } := by
  unfold RunNoEnd
  decide

theorem noEnd_holds_cycle (n : Nat) : RunNoEnd start (cycle n) start := by
  induction n with
  | zero => rfl
  | succ k ih =>
    refine ⟨_, Step.grant start (by decide), Or.inr ⟨_, Step.deliver _ (by decide),
      Or.inr ⟨_, Step.release _ (by decide), ?_⟩⟩⟩
    cases k with
    | zero => exact Or.inl rfl
    | succ m => exact Or.inr ih

theorem noEnd_kills_wrong_event (u : Lease) : ¬ RunNoEnd start [Act.deliver] u := by
  intro h
  obtain ⟨v, hv, _⟩ := h
  cases hv with
  | deliver hd => simp [start] at hd

theorem noEnd_kills_bad_second (u : Lease) : ¬ RunNoEnd start [Act.grant, Act.release] u := by
  intro h
  obtain ⟨v, hv, hr⟩ := h
  cases hv
  rcases hr with hr | hr
  · cases hr
  · obtain ⟨w, hw, _⟩ := hr
    cases hw with
    | release hl => simp [start] at hl

/-- `kills_wrong_end` fails on mutant 2: one grant from `start` is accepted as ending in `start`. -/
theorem noEnd_breaks_kills_wrong_end : ¬ ¬ RunNoEnd start [Act.grant] start :=
  fun h => h ⟨_, Step.grant start (by decide), Or.inl rfl⟩

end RunMutantsEvidence
