-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TokenRing
Gate 26, twin: mutual exclusion on a token ring. `n + 1` writers share one append-only audit
log, and only the writer that holds the token may append. A writer passes the token to the next
one by a message; the network may lose that message. A monitor that sees no token anywhere
times out and goes into recovery, and in recovery it makes a new token. The state counts writers
and copies of the token, names none of them, and records the monitor's mode. Which statement
about these counts is kept by every step, and does it keep two writers from appending at once?
Then a writer that makes its own token after waiting too long: what does the
checker report, and how do you turn its report into a theorem?
-/
namespace TokenRing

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

/-- The monitor's mode: watching the ring, or recovering a lost token. -/
inductive Mode where
  | running
  | recovering
  deriving Repr, DecidableEq

/-- The ring. `idle` counts writers without the token; `holders` counts copies of the token held
by a writer that is not appending; `inCS` counts writers appending to the log (each holds a copy
of the token); `inFlight` counts copies of the token on the wire; `mode` is the monitor's mode.
Writers have no names here. -/
structure Ring where
  idle : Nat
  holders : Nat
  inCS : Nat
  inFlight : Nat
  mode : Mode
  deriving Repr, DecidableEq

/-- `n + 1` writers: one holds the token, `n` are idle, and the monitor is watching. -/
def start (n : Nat) : Ring :=
  { idle := n, holders := 1, inCS := 0, inFlight := 0, mode := Mode.running }

/-- What can happen next. -/
inductive Act where
  | pass
  | receive
  | enter
  | exit
  | lose
  | timeout
  | regenerate
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state.
A holder passes the token on and becomes idle; an idle writer receives a token from the wire; a
holder enters the critical section and appends; it leaves and holds the token again; the network
loses a token on the wire. The monitor times out and starts recovering only once no copy of the
token is left anywhere; while recovering, it makes a new token for an idle writer and goes back to
watching. This monitor is an idealised failure detector: its `timeout` guard reads every copy of
the token in the ring, which no real node can observe (lessons 26-00 and 26-01). A real ring cannot
tell a lost token from a slow one; it puts an epoch on each new token and fences holders of older
epochs, as the storage of lesson 26-04 fences old leases. `mutantNext` is what a real timeout does
without epochs. -/
inductive Step : Ring → Act → Ring → Prop where
  | pass (s : Ring) (h : 0 < s.holders) :
      Step s Act.pass
        { s with holders := s.holders - 1, idle := s.idle + 1, inFlight := s.inFlight + 1 }
  | receive (s : Ring) (hf : 0 < s.inFlight) (hi : 0 < s.idle) :
      Step s Act.receive
        { s with inFlight := s.inFlight - 1, idle := s.idle - 1, holders := s.holders + 1 }
  | enter (s : Ring) (h : 0 < s.holders) :
      Step s Act.enter { s with holders := s.holders - 1, inCS := s.inCS + 1 }
  | exit (s : Ring) (h : 0 < s.inCS) :
      Step s Act.exit { s with inCS := s.inCS - 1, holders := s.holders + 1 }
  | lose (s : Ring) (h : 0 < s.inFlight) :
      Step s Act.lose { s with inFlight := s.inFlight - 1 }
  | timeout (s : Ring) (hm : s.mode = Mode.running) (hn : s.holders + s.inCS + s.inFlight = 0) :
      Step s Act.timeout { s with mode := Mode.recovering }
  | regenerate (s : Ring) (hm : s.mode = Mode.recovering) (hi : 0 < s.idle) :
      Step s Act.regenerate
        { s with idle := s.idle - 1, holders := s.holders + 1, mode := Mode.running }

/-- The states some run reaches from `start n`. -/
inductive Reachable (n : Nat) : Ring → Prop where
  | start : Reachable n (start n)
  | step (s t : Ring) (a : Act) (hs : Reachable n s) (ha : Step s a t) : Reachable n t

/-- Safety: at most one writer appends to the log at a time. -/
def MutualExclusion (s : Ring) : Prop := s.inCS ≤ 1

/-- Three writers: one appends, two are idle. -/
def oneAppending : Ring :=
  { idle := 2, holders := 0, inCS := 1, inFlight := 0, mode := Mode.running }

/-! ## The protocol as code, and a writer that makes its own token -/

/-- The same seven events as code that runs: `none` when the event cannot happen. -/
def correctNext (s : Ring) : Act → Option Ring
  | Act.pass =>
    if 0 < s.holders then
      some { s with holders := s.holders - 1, idle := s.idle + 1, inFlight := s.inFlight + 1 }
    else none
  | Act.receive =>
    if 0 < s.inFlight ∧ 0 < s.idle then
      some { s with inFlight := s.inFlight - 1, idle := s.idle - 1, holders := s.holders + 1 }
    else none
  | Act.enter =>
    if 0 < s.holders then some { s with holders := s.holders - 1, inCS := s.inCS + 1 } else none
  | Act.exit =>
    if 0 < s.inCS then some { s with inCS := s.inCS - 1, holders := s.holders + 1 } else none
  | Act.lose => if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1 } else none
  | Act.timeout =>
    if s.mode = Mode.running ∧ s.holders + s.inCS + s.inFlight = 0 then
      some { s with mode := Mode.recovering }
    else none
  | Act.regenerate =>
    if s.mode = Mode.recovering ∧ 0 < s.idle then
      some { s with idle := s.idle - 1, holders := s.holders + 1, mode := Mode.running }
    else none

/-- An idle writer that has waited too long makes its own token, whether or not one still
exists, and whatever the monitor's mode. Every other event is the same as in `correctNext`. -/
def mutantNext (s : Ring) : Act → Option Ring
  | Act.regenerate =>
    if 0 < s.idle then
      some { s with idle := s.idle - 1, holders := s.holders + 1, mode := Mode.running }
    else none
  | a => correctNext s a

/-- Every event, in the order the checker tries them. -/
def allActs : List Act :=
  [Act.pass, Act.receive, Act.enter, Act.exit, Act.lose, Act.timeout, Act.regenerate]

/-- The bad states: two or more writers append at once. -/
def twoAppending (s : Ring) : Bool := 2 ≤ s.inCS

/-! ## Your part -/

/-- Your invariant: a statement about one state that holds at the start, is kept by every step,
and gives `MutualExclusion`. -/
-- >>> GAP s1 (gate): write the invariant
def RingInv (s : Ring) : Prop :=
  s.holders + s.inCS + s.inFlight ≤ 1 ∧
    (s.mode = Mode.recovering → s.holders + s.inCS + s.inFlight = 0)
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas
-- <<< GAP helpers

theorem ringInv_start (n : Nat) : RingInv (start n) := by
  -- >>> GAP g1 (gate): prove that the invariant holds at the start
  show 1 + 0 + 0 ≤ 1 ∧ (Mode.running = Mode.recovering → 1 + 0 + 0 = 0)
  simp
  -- <<< GAP g1

theorem ringInv_one_appending : RingInv oneAppending := by
  -- >>> GAP g6 (gate): prove that the invariant holds when one writer appends
  show 0 + 1 + 0 ≤ 1 ∧ (Mode.running = Mode.recovering → 0 + 1 + 0 = 0)
  simp
  -- <<< GAP g6

theorem ringInv_step (s t : Ring) (a : Act) (h : RingInv s) (ha : Step s a t) : RingInv t := by
  -- >>> GAP g2 (gate): prove that every step from a state that satisfies it keeps it
  obtain ⟨h1, h2⟩ := h
  cases ha with
  | pass hp =>
    show s.holders - 1 + s.inCS + (s.inFlight + 1) ≤ 1 ∧
      (s.mode = Mode.recovering → s.holders - 1 + s.inCS + (s.inFlight + 1) = 0)
    refine ⟨by omega, fun hm => ?_⟩
    have h0 := h2 hm
    omega
  | receive hf hi =>
    show s.holders + 1 + s.inCS + (s.inFlight - 1) ≤ 1 ∧
      (s.mode = Mode.recovering → s.holders + 1 + s.inCS + (s.inFlight - 1) = 0)
    refine ⟨by omega, fun hm => ?_⟩
    have h0 := h2 hm
    omega
  | enter he =>
    show s.holders - 1 + (s.inCS + 1) + s.inFlight ≤ 1 ∧
      (s.mode = Mode.recovering → s.holders - 1 + (s.inCS + 1) + s.inFlight = 0)
    refine ⟨by omega, fun hm => ?_⟩
    have h0 := h2 hm
    omega
  | exit hx =>
    show s.holders + 1 + (s.inCS - 1) + s.inFlight ≤ 1 ∧
      (s.mode = Mode.recovering → s.holders + 1 + (s.inCS - 1) + s.inFlight = 0)
    refine ⟨by omega, fun hm => ?_⟩
    have h0 := h2 hm
    omega
  | lose hl =>
    show s.holders + s.inCS + (s.inFlight - 1) ≤ 1 ∧
      (s.mode = Mode.recovering → s.holders + s.inCS + (s.inFlight - 1) = 0)
    refine ⟨by omega, fun hm => ?_⟩
    have h0 := h2 hm
    omega
  | timeout hm hn =>
    -- The guard says no copy is left, so recovery starts with none.
    show s.holders + s.inCS + s.inFlight ≤ 1 ∧
      (Mode.recovering = Mode.recovering → s.holders + s.inCS + s.inFlight = 0)
    exact ⟨h1, fun _ => hn⟩
  | regenerate hm hi =>
    -- In recovery no copy is left, so the new token is the only one.
    show s.holders + 1 + s.inCS + s.inFlight ≤ 1 ∧
      (Mode.running = Mode.recovering → s.holders + 1 + s.inCS + s.inFlight = 0)
    have h0 := h2 hm
    refine ⟨by omega, fun hr => ?_⟩
    cases hr
  -- <<< GAP g2

theorem ringInv_safe (s : Ring) (h : RingInv s) : MutualExclusion s := by
  -- >>> GAP g3 (gate): prove that the invariant gives MutualExclusion
  obtain ⟨h1, _⟩ := h
  unfold MutualExclusion
  omega
  -- <<< GAP g3

theorem mutual_exclusion (n : Nat) (hn : 0 < n) (t : Ring) (h : Reachable n t) :
    MutualExclusion t := by
  -- >>> GAP g4 (gate): prove MutualExclusion in every reachable state, for any n
  have hi : RingInv t := by
    induction h with
    | start => exact ringInv_start n
    | step s u a hs ha ih => exact ringInv_step s u a ih ha
  exact ringInv_safe t hi
  -- <<< GAP g4

theorem mutant_breaks : ∃ s, Reach mutantNext (start 2) s ∧ twoAppending s = true := by
  -- >>> GAP g5 (gate): a run of the impatient writer with 3 writers has two appending
  refine ⟨{ idle := 1, holders := 0, inCS := 2, inFlight := 0, mode := Mode.running }, ?_, ?_⟩
  · exact replay_reach mutantNext (start 2) [Act.enter, Act.regenerate, Act.enter] (start 2) _
      Reach.start (by decide)
  · decide
  -- <<< GAP g5

end TokenRing
