-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NameTheCti
Read-the-state item for lesson 26-03. `demos/LockNotInductive.lean` tries to prove "at most one
holder" for the lock service by induction, and one case fails. Here you write down a state that
breaks that case and prove that it does. Part 2 is a job runner with a paused mode, whose invariant
needs a half that says something about one mode only.
-/
namespace NameTheCti

/-- The lock service as counts. `waiting` counts the requests the server has not answered;
`free` the copies of the lock at the server; `grants` the grants on the network; `holders` the
clients inside; `releases` the release messages on the network. Which client is which is left out. -/
structure Lock where
  waiting : Nat
  free : Nat
  grants : Nat
  holders : Nat
  releases : Nat
  deriving Repr, DecidableEq

/-- No request yet, and the lock at the server. -/
def start : Lock := { waiting := 0, free := 1, grants := 0, holders := 0, releases := 0 }

/-- What can happen next. -/
inductive Act where
  | ask
  | grant
  | enter
  | leave
  | arrive
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. A client may ask
at any time, so the number of requests has no bound. -/
inductive Step : Lock → Act → Lock → Prop where
  | ask (s : Lock) : Step s Act.ask { s with waiting := s.waiting + 1 }
  | grant (s : Lock) (hf : 0 < s.free) (hw : 0 < s.waiting) :
      Step s Act.grant
        { s with waiting := s.waiting - 1, free := s.free - 1, grants := s.grants + 1 }
  | enter (s : Lock) (h : 0 < s.grants) :
      Step s Act.enter { s with grants := s.grants - 1, holders := s.holders + 1 }
  | leave (s : Lock) (h : 0 < s.holders) :
      Step s Act.leave { s with holders := s.holders - 1, releases := s.releases + 1 }
  | arrive (s : Lock) (h : 0 < s.releases) :
      Step s Act.arrive { s with releases := s.releases - 1, free := s.free + 1 }

/-- The states some run can reach from `start`. -/
inductive Reachable : Lock → Prop where
  | start : Reachable start
  | step (s t : Lock) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The safety property: at most one client holds the lock. -/
def AtMostOneHolder (s : Lock) : Prop := s.holders ≤ 1

/-- Some state satisfies the claim, and one `enter` takes it out of the claim. -/
theorem cti_steps_out :
    ∃ s t, AtMostOneHolder s ∧ Step s Act.enter t ∧ ¬ AtMostOneHolder t := by
  -- >>> GAP g1 (read-state): name the state, then check each part.
  refine ⟨{ waiting := 0, free := 0, grants := 1, holders := 1, releases := 0 }, _, ?_,
    Step.enter _ (by decide), ?_⟩
  · unfold AtMostOneHolder
    decide
  · unfold AtMostOneHolder
    decide
  -- <<< GAP g1

/-! ## Part 2: an invariant that depends on a mode -/

/-- Whether the job runner starts jobs: `active` starts them; `paused` starts none, and while it is
paused the operator may reset its token pool. -/
inductive Mode where
  | active
  | paused
  deriving Repr, DecidableEq

/-- A runner that may run at most one job at a time, as counts: its mode, the run tokens left at
the scheduler, and the jobs running. -/
structure Runner where
  mode : Mode
  tokens : Nat
  running : Nat
  deriving Repr, DecidableEq

/-- Active, one token, nothing running. -/
def runnerStart : Runner := { mode := Mode.active, tokens := 1, running := 0 }

/-- One step of the runner. A job starts only while active and with a token, and finishing gives
the token back. The runner pauses only when no job runs, and resumes at any time. While paused, the
operator may reset the pool to one token. -/
inductive RunnerStep : Runner → Runner → Prop where
  | start (r : Runner) (ha : r.mode = Mode.active) (ht : 0 < r.tokens) :
      RunnerStep r { r with tokens := r.tokens - 1, running := r.running + 1 }
  | finish (r : Runner) (hr : 0 < r.running) :
      RunnerStep r { r with tokens := r.tokens + 1, running := r.running - 1 }
  | pause (r : Runner) (hr : r.running = 0) :
      RunnerStep r { r with mode := Mode.paused }
  | resume (r : Runner) (hp : r.mode = Mode.paused) :
      RunnerStep r { r with mode := Mode.active }
  | reset (r : Runner) (hp : r.mode = Mode.paused) :
      RunnerStep r { r with tokens := 1 }

-- >>> GAP s2 (read-state): what the paused mode says about the jobs, as an implication on the mode.
def PausedIdle (r : Runner) : Prop :=
  r.mode = Mode.paused → r.running = 0
-- <<< GAP s2

/-- The invariant: a bound on tokens and jobs, which is supplied, and your half about the mode.
The bound alone is not inductive: which rule breaks it, from which state? -/
def RunnerInv (r : Runner) : Prop := r.tokens + r.running ≤ 1 ∧ PausedIdle r

/-- The runner starts inside the invariant. -/
theorem runner_inv_start : RunnerInv runnerStart := by
  -- >>> GAP g2 (read-state): open both definitions and compute.
  unfold RunnerInv PausedIdle
  decide
  -- <<< GAP g2

/-- From any state inside the invariant, every step stays inside, reachable or not. -/
theorem runner_inv_step (r u : Runner) (h : RunnerInv r) (hs : RunnerStep r u) : RunnerInv u := by
  -- >>> GAP g3 (read-state): one case per rule; say which half each rule puts at stake.
  obtain ⟨hb, hp⟩ := h
  unfold PausedIdle at hp
  cases hs with
  | start ha ht =>
    constructor
    · show r.tokens - 1 + (r.running + 1) ≤ 1
      omega
    · show r.mode = Mode.paused → r.running + 1 = 0
      intro hm
      rw [ha] at hm
      cases hm
  | finish hr =>
    constructor
    · show r.tokens + 1 + (r.running - 1) ≤ 1
      omega
    · show r.mode = Mode.paused → r.running - 1 = 0
      intro hm
      have h0 := hp hm
      omega
  | pause hr =>
    exact ⟨hb, fun _ => hr⟩
  | resume hm =>
    constructor
    · exact hb
    · show Mode.active = Mode.paused → r.running = 0
      intro he
      cases he
  | reset hm =>
    constructor
    · show 1 + r.running ≤ 1
      have h0 := hp hm
      omega
    · exact hp
  -- <<< GAP g3

/-- For every `n`: an active runner with `n` jobs running satisfies your half. -/
theorem holds_active (n : Nat) : PausedIdle { mode := Mode.active, tokens := 0, running := n } := by
  -- >>> GAP g4 (read-state): what does your half say about an active runner?
  unfold PausedIdle
  intro he
  cases he
  -- <<< GAP g4

/-- For every `n`: a paused runner with a job running breaks your half. -/
theorem kills_paused (n : Nat) :
    ¬ PausedIdle { mode := Mode.paused, tokens := 0, running := n + 1 } := by
  -- >>> GAP g5 (read-state): what does your half say about a paused runner?
  unfold PausedIdle
  show ¬ (Mode.paused = Mode.paused → n + 1 = 0)
  intro h
  have h0 := h rfl
  omega
  -- <<< GAP g5

/-- `runner_inv_step` applied to a real step: the first job starts. -/
theorem runner_inv_step_witness :
    RunnerInv { runnerStart with tokens := 0, running := 1 } :=
  runner_inv_step runnerStart _ runner_inv_start (RunnerStep.start runnerStart rfl (by decide))

end NameTheCti
