-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingBuffer
Lesson 25-02's ring buffer, with its refinement proofs. The fast queue is an array, a `head` slot
and a `size`; the model is a `List`, oldest first. `view` turns a buffer into the list it stands
for, and `Inv` says which buffers are well formed. Each operation gets a square (`view_push`,
`view_pop`) and an invariant theorem (`push_inv`, `pop_inv`); `new_inv` shows an empty buffer
starts inside the invariant. `agree_all` glues them: every sequence of pushes and pops, from every
buffer that satisfies `Inv`. Which theorems need `Inv`, and which would hold without it?
The file says nothing about memory, time, or several threads using one buffer.
-/
namespace RingBuffer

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

/-! ## A few runs, on buffers that satisfy `Inv` -/

/-- Capacity 4: push 1, 2, 3, pop one, push 4 and 5. The last push wraps to slot 0. -/
def wrapped : RingBuf :=
  match ((((RingBuf.new 4).push 1).push 2).push 3).pop with
  | some (_, rb) => (rb.push 4).push 5
  | none => RingBuf.new 4

#guard wrapped.view == [2, 3, 4, 5]
#guard wrapped.head == 1 && wrapped.size == 4
#guard (wrapped.push 6).view == wrapped.view
#guard wrapped.pop.map (fun p => (p.1, p.2.view)) == some (2, [3, 4, 5])

-- The slot a push writes into a buffer of 8 slots, head 6, holding 4 items.
#eval wrapAdd 8 6 4 -- @at pushSlot

/-- A value of type `RingBuf` that no operation produces: `head` 5 in an empty array. -/
def junk : RingBuf := ⟨#[], 5, 0⟩

theorem junk_not_inv : ¬ junk.Inv := by
  simp [junk, RingBuf.Inv, RingBuf.cap]

/-! ## The arithmetic of slots -/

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

/-! ## The invariant: where it starts, and that each operation keeps it -/

/-- A new buffer with at least one slot satisfies `Inv`. -/
theorem new_inv (n : Nat) : (RingBuf.new (n + 1)).Inv := by
  simp [RingBuf.new, RingBuf.Inv, RingBuf.cap]

/-- `push` keeps the invariant. -/
theorem push_inv (rb : RingBuf) (x : Nat) (h : rb.Inv) : (rb.push x).Inv := by
  unfold RingBuf.push
  split
  · grind [RingBuf.Inv, RingBuf.cap]
  · exact h

/-- `pop` keeps the invariant: the buffer it returns satisfies `Inv`. -/
theorem pop_inv (rb : RingBuf) (h : rb.Inv) (a : Nat) (rb' : RingBuf)
    (hp : rb.pop = some (a, rb')) : rb'.Inv := by
  unfold RingBuf.pop at hp
  split at hp
  · contradiction
  · cases hp
    grind [RingBuf.Inv, RingBuf.cap, RingBuf.slot, wrapAdd]

/-! ## The squares -/

/-- For every buffer that satisfies `Inv`, and every `x`: pushing, then reading the queue, is
reading the queue, then pushing on the model. -/
theorem view_push (rb : RingBuf) (x : Nat) (h : rb.Inv) :
    (rb.push x).view = Model.push rb.cap rb.view x := by
  unfold RingBuf.push Model.push RingBuf.Inv RingBuf.cap at * -- @at vp1
  rw [view_length] -- @at vp2
  split -- @at vp3
  · simp [RingBuf.view, RingBuf.slot, RingBuf.cap, List.range_succ] -- @at vp4
    grind [wrapAdd_inj, wrapAdd_lt] -- @at vp5
  · rfl -- @at vp6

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

/-- An operation of a client of the queue. -/
inductive QOp where
  | push (x : Nat)
  | pop

/-- Run the buffer and the list side by side; `true` when every pop gives the same answer. -/
def agree (cap : Nat) : RingBuf → List Nat → List QOp → Bool
  | _, _, [] => true
  | rb, q, .push x :: ops => agree cap (rb.push x) (Model.push cap q x) ops
  | rb, q, .pop :: ops =>
    match rb.pop, Model.pop q with
    | none, none => agree cap rb q ops
    | some (a, rb'), some (b, q') => a == b && agree cap rb' q' ops
    | _, _ => false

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

end RingBuffer
