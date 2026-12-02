-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingTrials
The chapter 25 hook. A fixed-capacity queue stored in an `Array` (a ring buffer) and the same
queue as a `List`. A small generator makes pseudo-random sequences of pushes and pops, and
`trials` counts the sequences on which the two give the same answer at every pop. Below the
tests: a square for each operation, then `agree_new`, a theorem about what `trials` runs, for every
sequence. What do the tests tell you that the theorems do not, and the other way round?
-/
namespace RingTrials

/-- `(i + n) % cap` with one comparison and no division. It agrees with `%` when `i < cap` and
`n ≤ cap`; outside that range it does not. -/
def wrapAdd (cap i n : Nat) : Nat :=
  if i + n < cap then i + n else i + n - cap

/-- A ring buffer: `size` items, oldest at slot `head`, in an array whose size is the capacity. -/
structure RingBuf where
  data : Array Nat
  head : Nat
  size : Nat
  deriving Repr

/-- The capacity is the size of the backing array. -/
def RingBuf.cap (rb : RingBuf) : Nat := rb.data.size

/-- An empty buffer of capacity `cap`, every slot holding `0`. -/
def RingBuf.new (cap : Nat) : RingBuf := ⟨Array.replicate cap 0, 0, 0⟩

/-- The representation invariant: `head` is a slot, and there are at most `cap` items. -/
def RingBuf.Inv (rb : RingBuf) : Prop := rb.head < rb.cap ∧ rb.size ≤ rb.cap

/-- The slot that holds the item `t` places after the oldest. -/
def RingBuf.slot (rb : RingBuf) (t : Nat) : Nat := wrapAdd rb.cap rb.head t

/-- The abstraction function: the queue the buffer stands for, oldest first. -/
def RingBuf.view (rb : RingBuf) : List Nat :=
  (List.range rb.size).map (fun t => rb.data[rb.slot t]!)

/-- Add `x` at the back. A full buffer refuses it and stays as it is. -/
def RingBuf.push (rb : RingBuf) (x : Nat) : RingBuf :=
  if rb.size < rb.cap then
    { rb with data := rb.data.set! (rb.slot rb.size) x, size := rb.size + 1 }
  else rb

/-- Take the item at the front, if there is one. The old slot is not cleared. -/
def RingBuf.pop (rb : RingBuf) : Option (Nat × RingBuf) :=
  if rb.size = 0 then none
  else some (rb.data[rb.head]!, { rb with head := rb.slot 1, size := rb.size - 1 })

/-- The model of `push`: a bounded queue as a list, oldest first. -/
def Model.push (cap : Nat) (q : List Nat) (x : Nat) : List Nat :=
  if q.length < cap then q ++ [x] else q

/-- The model of `pop`. -/
def Model.pop : List Nat → Option (Nat × List Nat)
  | [] => none
  | x :: rest => some (x, rest)

/-- One step of a pseudo-random generator (a linear congruential generator). -/
def nextSeed (s : Nat) : Nat := (s * 1103515245 + 12345) % 2147483648

/-- An operation of a test sequence. -/
inductive QOp where
  | push (x : Nat)
  | pop

/-- `n` operations, generated from a seed: about one pop for every two pushes. -/
def genOps (seed : Nat) : Nat → List QOp
  | 0 => []
  | n + 1 =>
    let s := nextSeed seed
    let op := if s / 65536 % 3 = 0 then QOp.pop else QOp.push (s / 65536 % 100)
    op :: genOps s n

/-- Run the buffer and the list side by side; `true` when every pop gives the same answer. -/
def agree (cap : Nat) : RingBuf → List Nat → List QOp → Bool
  | _, _, [] => true
  | rb, q, .push x :: ops => agree cap (rb.push x) (Model.push cap q x) ops
  | rb, q, .pop :: ops =>
    match rb.pop, Model.pop q with
    | none, none => agree cap rb q ops
    | some (a, rb'), some (b, q') => a == b && agree cap rb' q' ops
    | _, _ => false

/-- How many of the first `count` seeds give sequences of 30 operations on which the two agree.
Seed `i` runs at capacity `i % 7 + 1`. -/
def trials : Nat → Nat
  | 0 => 0
  | i + 1 => trials i + (if agree (i % 7 + 1) (RingBuf.new (i % 7 + 1)) [] (genOps i 30) then 1 else 0)

/-- info: 10000 -/
#guard_msgs in
#eval trials 10000

#eval trials 10000 -- @at trials

theorem view_length (rb : RingBuf) : rb.view.length = rb.size := by
  simp [RingBuf.view]

theorem wrapAdd_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : wrapAdd cap i n < cap := by
  unfold wrapAdd
  split <;> omega

theorem wrapAdd_inj (cap i a b : Nat) (ha : a < cap) (hb : b < cap)
    (h : wrapAdd cap i a = wrapAdd cap i b) : a = b := by
  unfold wrapAdd at h
  split at h <;> split at h <;> omega

theorem wrapAdd_zero (cap i : Nat) (hi : i < cap) : wrapAdd cap i 0 = i := by
  unfold wrapAdd
  split <;> omega

theorem wrapAdd_succ (cap i t : Nat) (hi : i < cap) (ht : t + 1 < cap) :
    wrapAdd cap (wrapAdd cap i 1) t = wrapAdd cap i (t + 1) := by
  unfold wrapAdd
  split <;> split <;> split <;> omega

/-- For every buffer that satisfies `Inv`, and every `x`: pushing, then reading the queue, is
reading the queue, then pushing on the model. -/
theorem view_push (rb : RingBuf) (x : Nat) (h : rb.Inv) :
    (rb.push x).view = Model.push rb.cap rb.view x := by
  unfold RingBuf.push Model.push RingBuf.Inv RingBuf.cap at *
  rw [view_length]
  split
  · simp [RingBuf.view, RingBuf.slot, RingBuf.cap, List.range_succ]
    grind [wrapAdd_inj, wrapAdd_lt]
  · rfl

/-- For every buffer that satisfies `Inv`: popping, then reading the queue, is reading the queue,
then popping on the model. -/
theorem view_pop (rb : RingBuf) (h : rb.Inv) :
    rb.pop.map (fun p => (p.1, p.2.view)) = Model.pop rb.view := by
  unfold RingBuf.pop RingBuf.Inv RingBuf.cap at *
  split
  · next h0 => simp [RingBuf.view, h0, Model.pop]
  · next h0 =>
    obtain ⟨n, hn⟩ : ∃ n, rb.size = n + 1 := ⟨rb.size - 1, by omega⟩
    simp [RingBuf.view, hn, List.range_succ_eq_map, Model.pop, RingBuf.slot, RingBuf.cap]
    grind [wrapAdd_zero, wrapAdd_succ, wrapAdd_lt]

/-! ## Gluing the squares: every sequence, inside the invariant -/

/-- Pushing never changes the capacity: `set!` keeps the array's size. -/
theorem push_cap (rb : RingBuf) (x : Nat) : (rb.push x).cap = rb.cap := by
  unfold RingBuf.push
  split <;> simp [RingBuf.cap]

/-- Popping never changes the capacity. -/
theorem pop_cap (rb : RingBuf) (a : Nat) (rb' : RingBuf) (hp : rb.pop = some (a, rb')) :
    rb'.cap = rb.cap := by
  unfold RingBuf.pop at hp
  split at hp
  · contradiction
  · cases hp
    rfl

theorem pop_inv (rb : RingBuf) (h : rb.Inv) (a : Nat) (rb' : RingBuf)
    (hp : rb.pop = some (a, rb')) : rb'.Inv := by
  unfold RingBuf.pop at hp
  split at hp
  · contradiction
  · cases hp
    grind [RingBuf.Inv, RingBuf.cap, RingBuf.slot, wrapAdd]

theorem push_inv (rb : RingBuf) (x : Nat) (h : rb.Inv) : (rb.push x).Inv := by
  unfold RingBuf.push
  split
  · grind [RingBuf.Inv, RingBuf.cap]
  · exact h

/-- A new buffer with at least one slot satisfies `Inv`. -/
theorem new_inv (n : Nat) : (RingBuf.new (n + 1)).Inv := by
  simp [RingBuf.new, RingBuf.Inv, RingBuf.cap]

/-- A pop either finds the buffer empty or returns an item and a buffer. -/
theorem pop_cases (rb : RingBuf) : rb.pop = none ∨ ∃ a rb', rb.pop = some (a, rb') := by
  unfold RingBuf.pop
  split
  · exact Or.inl rfl
  · exact Or.inr ⟨_, _, rfl⟩

/-- Every sequence of pushes and pops, from every buffer that satisfies `Inv`: the buffer and the
list queue it stands for give the same answer at every pop. -/
theorem agree_all (ops : List QOp) (rb : RingBuf) (h : rb.Inv) :
    agree rb.cap rb rb.view ops = true := by
  induction ops generalizing rb with
  | nil => rfl
  | cons op ops ih =>
    cases op with
    | push x =>
      simp only [agree]
      rw [← view_push rb x h, ← push_cap rb x]
      exact ih (rb.push x) (push_inv rb x h)
    | pop =>
      have hv := view_pop rb h
      simp only [agree]
      rcases pop_cases rb with hp | ⟨a, rb', hp⟩
      · rw [hp] at hv
        rw [hp, ← hv]
        exact ih rb h
      · rw [hp] at hv
        rw [hp, ← hv]
        simp only [Option.map, beq_self_eq_true, Bool.true_and]
        rw [← pop_cap rb a rb' hp]
        exact ih rb' (pop_inv rb h a rb' hp)

/-- What `trials` runs: a new buffer with at least one slot and the empty list agree on every
sequence of pushes and pops. -/
theorem agree_new (n : Nat) (ops : List QOp) :
    agree (n + 1) (RingBuf.new (n + 1)) [] ops = true := by
  have h := agree_all ops (RingBuf.new (n + 1)) (new_inv n)
  simpa [RingBuf.cap, RingBuf.new, RingBuf.view] using h

end RingTrials
