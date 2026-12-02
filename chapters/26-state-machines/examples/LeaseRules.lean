-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaseRules
The lease handoff of the lock service as a transition system: a state, four rules for `Step`, and
`Reachable` built from `start` one step at a time. How do you build a proof that a run reaches a
state, how do you take a step apart, and what does a list of events add?
-/
namespace LeaseRules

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

/-- A grant on its way: no copy at the server, one in flight, no leader. Which rule comes last? -/
theorem grant_reachable : Reachable { server := 0, inFlight := 1, leaders := 0 } := by
  apply Reachable.step start _ Act.grant -- @at b1
  · exact Reachable.start -- @at b2
  · exact Step.grant start (by decide) -- @at b3

/-- The same derivation, written as one term. Read it from the inside out. -/
theorem grant_reachable_term : Reachable { server := 0, inFlight := 1, leaders := 0 } :=
  Reachable.step start _ Act.grant Reachable.start (Step.grant start (by decide))

/-- The network loses the grant. Where is the lease now? -/
theorem lost_reachable : Reachable { server := 0, inFlight := 0, leaders := 0 } :=
  Reachable.step _ _ Act.drop grant_reachable (Step.drop _ (by decide))

/-- A delivery adds one leader. The event is fixed: how many rules can have built `ha`? -/
theorem deliver_adds_leader (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha -- @at c1
  rfl -- @at c2

/-- The same proof, naming the guard. -/
theorem deliver_adds_leader' (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha with
  | deliver hd =>
    show s.leaders + 1 = s.leaders + 1 -- @at c3
    rfl

/-- Every event needs a copy of the lease somewhere. The event is a variable now. -/
theorem step_needs_a_copy (s t : Lease) (a : Act) (ha : Step s a t) :
    0 < s.server + s.inFlight + s.leaders := by
  cases ha -- @at v1
  case grant hg => omega -- @at v2
  case deliver hd => omega
  case release hl => omega
  case drop hd => omega

/-- A run: starting in the first state, the events of the list happen one after another, each
allowed by `Step`, and the last one ends in the third state. -/
inductive Run : Lease → List Act → Lease → Prop where
  | nil (s : Lease) : Run s [] s
  | cons (s u t : Lease) (a : Act) (rest : List Act) (h1 : Step s a u) (h2 : Run u rest t) :
      Run s (a :: rest) t

/-- A run from a reachable state ends in a reachable state. -/
theorem run_reachable (s t : Lease) (acts : List Act) (h : Run s acts t) (hs : Reachable s) :
    Reachable t := by
  induction h with
  | nil s =>
    exact hs -- @at r1
  | cons s u t a rest h1 h2 ih =>
    exact ih (Reachable.step s u a hs h1) -- @at r2

/-- One more event at the end of a run. -/
theorem run_snoc (s u t : Lease) (a : Act) (acts : List Act) (h : Run s acts u)
    (ha : Step u a t) : Run s (acts ++ [a]) t := by
  induction h with
  | nil s => exact Run.cons s t t a [] ha (Run.nil t)
  | cons s v w b rest h1 h2 ih => exact Run.cons s v t b (rest ++ [a]) h1 (ih ha)

/-- The converse of `run_reachable`: every reachable state has a run from `start`. -/
theorem reachable_run (t : Lease) (h : Reachable t) : ∃ acts, Run start acts t := by
  induction h with
  | start => exact ⟨[], Run.nil start⟩
  | step s u a hs ha ih =>
    obtain ⟨acts, hr⟩ := ih
    exact ⟨acts ++ [a], run_snoc start s u a acts hr ha⟩

/-- The lost grant again, from a list of events this time. -/
theorem lost_by_run : Reachable { server := 0, inFlight := 0, leaders := 0 } :=
  run_reachable start _ [Act.grant, Act.drop]
    (Run.cons _ _ _ Act.grant _ (Step.grant start (by decide))
      (Run.cons _ _ _ Act.drop _ (Step.drop _ (by decide)) (Run.nil _)))
    Reachable.start

/-- Every number in the list is positive: a `Prop` written by recursion on the list, not as rules. -/
def AllPos : List Nat → Prop
  | [] => True
  | x :: rest => 0 < x ∧ AllPos rest

/-- `AllPos [3, 1, 2]` computes to `0 < 3 ∧ 0 < 1 ∧ 0 < 2 ∧ True`. -/
theorem allPos_three : AllPos [3, 1, 2] := ⟨by decide, by decide, by decide, trivial⟩

/-- A counter that starts at 0 and moves up by four or by six. -/
inductive Jump : Nat → Nat → Prop where
  | four (n : Nat) : Jump n (n + 4)
  | six (n : Nat) : Jump n (n + 6)

/-- The numbers the counter can hit. -/
inductive Hit : Nat → Prop where
  | start : Hit 0
  | step (m n : Nat) (hm : Hit m) (hj : Jump m n) : Hit n

/-- Ten: which jumps, in which order? -/
theorem hit_ten : Hit 10 :=
  Hit.step 4 10 (Hit.step 0 4 Hit.start (Jump.four 0)) (Jump.six 4)

/-- Every number the counter hits is even. -/
theorem hit_even (n : Nat) (h : Hit n) : n % 2 = 0 := by
  induction h with
  | start => rfl
  | step m k hm hj ih =>
    cases hj with
    | four =>
      omega -- @at e1
    | six =>
      omega -- @at e2

/-- Seven is never hit. -/
theorem not_hit_seven : ¬ Hit 7 := by
  intro h
  have h7 := hit_even 7 h
  omega

end LeaseRules
