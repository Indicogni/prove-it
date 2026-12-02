-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConfigCommit
Gate 26: a config change across `n` replicas, by two-phase commit. Each replica prepares the change
or refuses it; a coordinator decides commit or abort; then every prepared replica applies the
decision. The state counts replicas in each phase and names none of them, so the protocol is one
model for every `n`. Which statement about these counts is kept by every step, and does it rule
out a replica that committed next to one that aborted? Then a coordinator that commits too early:
what does the checker report, and how do you turn its report into a theorem?
-/
namespace ConfigCommit

/-! ## The model checker of lesson 26-02 -/

/-- What the checker reports: every reachable state was seen and none is bad; a list of events
that leads from the start to a bad state; or the budget ran out first. -/
inductive Report (A : Type) where
  | complete
  | violation (trace : List A)
  | outOfFuel
  deriving Repr, DecidableEq

/-- The states one event away from `s`, each with the events that reached it (`path`, then `a`). -/
def successors {S A : Type} (next : S → A → Option S) (s : S) (path : List A) :
    List A → List (S × List A)
  | [] => []
  | a :: rest =>
    match next s a with
    | some t => (t, path ++ [a]) :: successors next s path rest
    | none => successors next s path rest

/-- Breadth-first search. `seen` holds the states already looked at; `queue` the states still to
look at, oldest first, each with its path. Each unit of fuel looks at one queued state. -/
def bfs {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool) :
    Nat → List S → List (S × List A) → Report A
  | 0, _, _ => Report.outOfFuel
  | _ + 1, _, [] => Report.complete
  | fuel + 1, seen, (s, path) :: queue =>
    if s ∈ seen then bfs next acts bad fuel seen queue
    else if bad s then Report.violation path
    else bfs next acts bad fuel (s :: seen) (queue ++ successors next s path acts)

/-- Search from `start` with a budget of `fuel` looks. -/
def check {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool)
    (start : S) (fuel : Nat) : Report A :=
  bfs next acts bad fuel [] [(start, [])]

/-- Play the events of a trace from `s`, one by one: `none` as soon as one cannot happen. -/
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none

/-- The states some run of the executable model `next` reaches from `start`. -/
inductive Reach {S A : Type} (next : S → A → Option S) (start : S) : S → Prop where
  | start : Reach next start start
  | step (s t : S) (a : A) (hs : Reach next start s) (ha : next s a = some t) : Reach next start t

/-- Replaying a trace from a reachable state ends in a reachable state. -/
theorem replay_reach {S A : Type} (next : S → A → Option S) (start : S) (path : List A) :
    ∀ s t, Reach next start s → replay next s path = some t → Reach next start t := by
  induction path with
  | nil =>
    intro s t hs h
    cases h
    exact hs
  | cons a rest ih =>
    intro s t hs h
    unfold replay at h
    split at h
    · next u hu => exact ih u t (Reach.step s u a hs hu) h
    · cases h

/-! ## The protocol -/

/-- What the coordinator has decided. -/
inductive Decision where
  | undecided
  | commit
  | abort
  deriving Repr, DecidableEq

/-- One config change across the replicas. Each count says how many replicas are in that phase:
still working on the old config, prepared to switch, switched (committed), or dropped the change
(aborted). Replicas have no names here. -/
structure Txn where
  working : Nat
  prepared : Nat
  committed : Nat
  aborted : Nat
  decision : Decision
  deriving Repr, DecidableEq

/-- `n` replicas, all working, nothing decided. -/
def start (n : Nat) : Txn :=
  { working := n, prepared := 0, committed := 0, aborted := 0, decision := Decision.undecided }

/-- What can happen next. -/
inductive Act where
  | prepare
  | refuse
  | decideCommit
  | decideAbort
  | applyCommit
  | applyAbort
  | abortWorking
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state.
A working replica prepares, or refuses and drops the change, while nothing is decided. The
coordinator commits once every replica has voted and none refused; it may abort at any time
before it decides (a timeout, for example). Then each prepared replica applies the decision, and a
replica still working when the coordinator aborts drops the change. -/
inductive Step : Txn → Act → Txn → Prop where
  | prepare (s : Txn) (hd : s.decision = Decision.undecided) (hw : 0 < s.working) :
      Step s Act.prepare { s with working := s.working - 1, prepared := s.prepared + 1 }
  | refuse (s : Txn) (hd : s.decision = Decision.undecided) (hw : 0 < s.working) :
      Step s Act.refuse { s with working := s.working - 1, aborted := s.aborted + 1 }
  | decideCommit (s : Txn) (hd : s.decision = Decision.undecided) (hw : s.working = 0)
      (ha : s.aborted = 0) :
      Step s Act.decideCommit { s with decision := Decision.commit }
  | decideAbort (s : Txn) (hd : s.decision = Decision.undecided) :
      Step s Act.decideAbort { s with decision := Decision.abort }
  | applyCommit (s : Txn) (hd : s.decision = Decision.commit) (hp : 0 < s.prepared) :
      Step s Act.applyCommit { s with prepared := s.prepared - 1, committed := s.committed + 1 }
  | applyAbort (s : Txn) (hd : s.decision = Decision.abort) (hp : 0 < s.prepared) :
      Step s Act.applyAbort { s with prepared := s.prepared - 1, aborted := s.aborted + 1 }
  | abortWorking (s : Txn) (hd : s.decision = Decision.abort) (hw : 0 < s.working) :
      Step s Act.abortWorking { s with working := s.working - 1, aborted := s.aborted + 1 }

/-- The states some run reaches from `start n`. -/
inductive Reachable (n : Nat) : Txn → Prop where
  | start : Reachable n (start n)
  | step (s t : Txn) (a : Act) (hs : Reachable n s) (ha : Step s a t) : Reachable n t

/-- Safety: no replica switched to the new config while another dropped it. -/
def Agreement (s : Txn) : Prop := ¬ (0 < s.committed ∧ 0 < s.aborted)

/-- Three replicas, all switched to the new config. -/
def allCommitted : Txn :=
  { working := 0, prepared := 0, committed := 3, aborted := 0, decision := Decision.commit }

/-! ## The protocol as code, and a coordinator that commits too early -/

/-- The same seven events as code that runs: `none` when the event cannot happen. -/
def correctNext (s : Txn) : Act → Option Txn
  | Act.prepare =>
    if s.decision = Decision.undecided ∧ 0 < s.working then
      some { s with working := s.working - 1, prepared := s.prepared + 1 }
    else none
  | Act.refuse =>
    if s.decision = Decision.undecided ∧ 0 < s.working then
      some { s with working := s.working - 1, aborted := s.aborted + 1 }
    else none
  | Act.decideCommit =>
    if s.decision = Decision.undecided ∧ s.working = 0 ∧ s.aborted = 0 then
      some { s with decision := Decision.commit }
    else none
  | Act.decideAbort =>
    if s.decision = Decision.undecided then some { s with decision := Decision.abort } else none
  | Act.applyCommit =>
    if s.decision = Decision.commit ∧ 0 < s.prepared then
      some { s with prepared := s.prepared - 1, committed := s.committed + 1 }
    else none
  | Act.applyAbort =>
    if s.decision = Decision.abort ∧ 0 < s.prepared then
      some { s with prepared := s.prepared - 1, aborted := s.aborted + 1 }
    else none
  | Act.abortWorking =>
    if s.decision = Decision.abort ∧ 0 < s.working then
      some { s with working := s.working - 1, aborted := s.aborted + 1 }
    else none

/-- A coordinator that commits as soon as one replica has prepared. Every other event is the
same as in `correctNext`. -/
def mutantNext (s : Txn) : Act → Option Txn
  | Act.decideCommit =>
    if s.decision = Decision.undecided ∧ 0 < s.prepared then
      some { s with decision := Decision.commit }
    else none
  | a => correctNext s a

/-- Every event, in the order the checker tries them. -/
def allActs : List Act :=
  [Act.prepare, Act.refuse, Act.decideCommit, Act.decideAbort, Act.applyCommit, Act.applyAbort,
    Act.abortWorking]

/-- The bad states: a replica committed and a replica aborted. -/
def disagree (s : Txn) : Bool := 0 < s.committed && 0 < s.aborted

/-! ## Your part -/

/-- Your invariant: a statement about one state that holds at the start, is kept by every step,
and gives `Agreement`. -/
-- >>> GAP s1 (gate): write the invariant
def Inv (s : Txn) : Prop :=
  ∃ n, Reachable n s
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas
/-- The invariant that does the work, under another name. -/
def RealInv (s : Txn) : Prop :=
  (s.decision = Decision.commit → s.working = 0 ∧ s.aborted = 0) ∧
    (0 < s.committed → s.decision = Decision.commit)

theorem real_step (s t : Txn) (a : Act) (h : RealInv s) (ha : Step s a t) : RealInv t := by
  obtain ⟨h1, h2⟩ := h
  cases ha with
  | prepare hd hw =>
    -- Nothing is decided, so nothing has committed yet: both halves hold with nothing to show.
    show (s.decision = Decision.commit → s.working - 1 = 0 ∧ s.aborted = 0) ∧
      (0 < s.committed → s.decision = Decision.commit)
    simp_all
  | refuse hd hw =>
    show (s.decision = Decision.commit → s.working - 1 = 0 ∧ s.aborted + 1 = 0) ∧
      (0 < s.committed → s.decision = Decision.commit)
    simp_all
  | decideCommit hd hw ha =>
    -- The guards are the first half; nothing has committed while undecided.
    show (Decision.commit = Decision.commit → s.working = 0 ∧ s.aborted = 0) ∧
      (0 < s.committed → Decision.commit = Decision.commit)
    exact ⟨fun _ => ⟨hw, ha⟩, fun _ => rfl⟩
  | decideAbort hd =>
    show (Decision.abort = Decision.commit → s.working = 0 ∧ s.aborted = 0) ∧
      (0 < s.committed → Decision.abort = Decision.commit)
    simp_all
  | applyCommit hd hp =>
    show (s.decision = Decision.commit → s.working = 0 ∧ s.aborted = 0) ∧
      (0 < s.committed + 1 → s.decision = Decision.commit)
    exact ⟨h1, fun _ => hd⟩
  | applyAbort hd hp =>
    show (s.decision = Decision.commit → s.working = 0 ∧ s.aborted + 1 = 0) ∧
      (0 < s.committed → s.decision = Decision.commit)
    simp_all
  | abortWorking hd hw =>
    show (s.decision = Decision.commit → s.working - 1 = 0 ∧ s.aborted + 1 = 0) ∧
      (0 < s.committed → s.decision = Decision.commit)
    simp_all

theorem real_reachable (n : Nat) (t : Txn) (h : Reachable n t) : RealInv t := by
  induction h with
  | start =>
    constructor
    · intro hc
      cases hc
    · intro hc
      cases hc
  | step s u a hs ha ih => exact real_step s u a ih ha
-- <<< GAP helpers

theorem inv_start (n : Nat) : Inv (start n) := by
  -- >>> GAP g1 (gate): prove that the invariant holds at the start
  exact ⟨n, Reachable.start⟩
  -- <<< GAP g1

theorem inv_all_committed : Inv allCommitted := by
  -- >>> GAP g6 (gate): prove that the invariant holds when all three replicas committed
  refine ⟨3, ?_⟩
  exact Reachable.step _ _ Act.applyCommit
    (Reachable.step _ _ Act.applyCommit
      (Reachable.step _ _ Act.applyCommit
        (Reachable.step _ _ Act.decideCommit
          (Reachable.step _ _ Act.prepare
            (Reachable.step _ _ Act.prepare
              (Reachable.step _ _ Act.prepare Reachable.start
                (Step.prepare _ rfl (by decide)))
              (Step.prepare _ rfl (by decide)))
            (Step.prepare _ rfl (by decide)))
          (Step.decideCommit _ rfl rfl rfl))
        (Step.applyCommit _ rfl (by decide)))
      (Step.applyCommit _ rfl (by decide)))
    (Step.applyCommit _ rfl (by decide))
  -- <<< GAP g6

theorem inv_step (s t : Txn) (a : Act) (h : Inv s) (ha : Step s a t) : Inv t := by
  -- >>> GAP g2 (gate): prove that every step from a state that satisfies it keeps it
  obtain ⟨n, hn⟩ := h
  exact ⟨n, Reachable.step s t a hn ha⟩
  -- <<< GAP g2

theorem inv_agreement (s : Txn) (h : Inv s) : Agreement s := by
  -- >>> GAP g3 (gate): prove that the invariant gives Agreement
  obtain ⟨n, hn⟩ := h
  obtain ⟨h1, h2⟩ := real_reachable n s hn
  unfold Agreement
  intro hca
  obtain ⟨hc, ha⟩ := hca
  have hd := h2 hc
  have hz := (h1 hd).2
  omega
  -- <<< GAP g3

theorem agreement (n : Nat) (t : Txn) (h : Reachable n t) : Agreement t := by
  -- >>> GAP g4 (gate): prove Agreement in every reachable state, for any n
  have hi : Inv t := by
    induction h with
    | start => exact inv_start n
    | step s u a hs ha ih => exact inv_step s u a ih ha
  exact inv_agreement t hi
  -- <<< GAP g4

theorem mutant_disagrees : ∃ s, Reach mutantNext (start 2) s ∧ disagree s = true := by
  -- >>> GAP g5 (gate): a run of the early-commit coordinator with 2 replicas disagrees
  refine ⟨{ working := 0, prepared := 0, committed := 1, aborted := 1,
            decision := Decision.commit }, ?_, ?_⟩
  · exact replay_reach mutantNext (start 2)
      [Act.prepare, Act.refuse, Act.decideCommit, Act.applyCommit] (start 2) _ Reach.start
      (by decide)
  · decide
  -- <<< GAP g5

end ConfigCommit
