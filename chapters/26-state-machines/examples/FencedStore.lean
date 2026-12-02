-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FencedStore
The storage of the lock service, protected by fencing tokens, and two safety properties stated over
what it keeps: the tokens of the writes it accepted, and its fence. Which one goes through by direct
induction, and what does the other one need first? The file leaves out the values that writes carry,
the clocks, and the storage's own crashes.
-/
namespace FencedStore

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [] }

/-- `lease`: the lock service issues the next token, and its holder sends a write under it.
`deliver k`: the network delivers a write sent under token `k`. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage: it accepts a write only if its token is at least the fence. A write
stays in `sent`, so the network may deliver it again, late, or never. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

/-- The states some run can reach from `start`. -/
inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-! ## Safety stated over the data -/

/-- No accepted write carries a token above the fence. -/
def NoStaleWrite (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.fence

/-- Every reachable state keeps the log below the fence. Which step changes the log? -/
theorem noStaleWrite_reachable (t : Store) (h : Reachable t) : NoStaleWrite t := by
  induction h with
  | start =>
    unfold NoStaleWrite
    decide
  | step s u a hs ha ih =>
    unfold NoStaleWrite at ih ⊢
    cases ha with
    | lease =>
      show ∀ j ∈ s.accepted, j ≤ s.fence -- @at n1
      exact ih
    | accept k hk hf =>
      show ∀ j ∈ k :: s.accepted, j ≤ k -- @at n2
      intro j hj
      rcases List.mem_cons.mp hj with h1 | h1 -- @at n3
      · omega
      · have hj' := ih j h1 -- @at n4
        omega

/-! ## Safety stated over the log alone -/

/-- The log is newest first: each token in it is at least every token accepted before it. A
property of the list alone, with no summary field. -/
def NewestFirst : List Nat → Prop
  | [] => True
  | k :: rest => (∀ j ∈ rest, j ≤ k) ∧ NewestFirst rest

/-- Every reachable state keeps its log newest first. Which earlier theorem does the accept case
lean on? -/
theorem newestFirst_reachable (t : Store) (h : Reachable t) : NewestFirst t.accepted := by
  induction h with
  | start => trivial
  | step s u a hs ha ih =>
    cases ha with
    | lease => exact ih
    | accept k hk hf =>
      show (∀ j ∈ s.accepted, j ≤ k) ∧ NewestFirst s.accepted -- @at f1
      constructor
      · intro j hj
        have hj' := noStaleWrite_reachable s hs j hj -- @at f2
        omega
      · exact ih

/-! ## The newest lease can always write -/

/-- The holder of the newest lease can still write: the fence is not above the newest token. -/
def LeaderNotFenced (s : Store) : Prop := s.fence ≤ s.issued

/-- The fence is not above the newest token, and no write in the network carries a token above
the newest one. -/
def TokensIssued (s : Store) : Prop := s.fence ≤ s.issued ∧ ∀ k ∈ s.sent, k ≤ s.issued

/-- The stronger statement holds in every reachable state. Where does the accept case find its
bound? -/
theorem tokensIssued_reachable (t : Store) (h : Reachable t) : TokensIssued t := by
  induction h with
  | start =>
    unfold TokensIssued
    decide
  | step s u a hs ha ih =>
    unfold TokensIssued at ih
    obtain ⟨hfi, hsent⟩ := ih -- @at t1
    cases ha with
    | lease =>
      show s.fence ≤ s.issued + 1 ∧ ∀ k ∈ (s.issued + 1) :: s.sent, k ≤ s.issued + 1
      constructor
      · show s.fence ≤ s.issued + 1 -- @at t2
        omega
      · show ∀ k ∈ (s.issued + 1) :: s.sent, k ≤ s.issued + 1 -- @at t3
        intro k hk
        rcases List.mem_cons.mp hk with h1 | h1
        · omega
        · have hk' := hsent k h1
          omega
    | accept k hk hf =>
      show k ≤ s.issued ∧ ∀ j ∈ s.sent, j ≤ s.issued
      constructor
      · show k ≤ s.issued -- @at t4
        exact hsent k hk
      · show ∀ j ∈ s.sent, j ≤ s.issued -- @at t5
        exact hsent

/-- The property you wanted, as a corollary of the stronger one. -/
theorem leader_not_fenced (t : Store) (h : Reachable t) : LeaderNotFenced t := by
  unfold LeaderNotFenced
  exact (tokensIssued_reachable t h).1

/-! ## The same shape in a sequence: the running maximum -/

/-- A reader that takes a sequence one value at a time: `m` is the largest value so far, and `seen`
lists the values read, newest first. -/
structure Running where
  m : Nat
  seen : List Nat
  deriving Repr, DecidableEq

/-- Nothing read yet. -/
def empty : Running := { m := 0, seen := [] }

/-- Reading `x`: a value at least `m` becomes the new maximum; a smaller one leaves `m` alone. -/
inductive Read : Running → Nat → Running → Prop where
  | larger (r : Running) (x : Nat) (h : r.m ≤ x) : Read r x { m := x, seen := x :: r.seen }
  | smaller (r : Running) (x : Nat) (h : x < r.m) : Read r x { r with seen := x :: r.seen }

/-- The states some sequence of reads reaches from `empty`. -/
inductive ReadFrom : Running → Prop where
  | empty : ReadFrom empty
  | read (r q : Running) (x : Nat) (hr : ReadFrom r) (hx : Read r x q) : ReadFrom q

/-- Every value read is at most the running maximum. -/
theorem seen_le_max (q : Running) (h : ReadFrom q) : ∀ v ∈ q.seen, v ≤ q.m := by
  induction h with
  | empty => decide
  | read r p x hr hx ih =>
    cases hx with
    | larger h =>
      show ∀ v ∈ x :: r.seen, v ≤ x -- @at m1
      intro v hv
      rcases List.mem_cons.mp hv with h1 | h1
      · omega
      · have hv' := ih v h1
        omega
    | smaller h =>
      show ∀ v ∈ x :: r.seen, v ≤ r.m -- @at m2
      intro v hv
      rcases List.mem_cons.mp hv with h1 | h1
      · omega
      · exact ih v h1

/-- The running maximum never goes down: a property of two moments, one read apart. -/
theorem max_monotone (r q : Running) (x : Nat) (hx : Read r x q) : r.m ≤ q.m := by
  cases hx with
  | larger h => exact h
  | smaller h => exact Nat.le_refl r.m

end FencedStore
