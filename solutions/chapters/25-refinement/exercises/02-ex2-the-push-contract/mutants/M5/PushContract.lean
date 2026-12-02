-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PushContract
Core exercise for lesson 25-02. The ring buffer of the lesson, its abstraction function `view`,
its representation invariant `Inv`, and the square for `push` (`view_push`, proved). You write
`spec push`, the contract every correct `push` must meet, and prove it for `RingBuf.push`. The
check then runs your statement on wrong versions of `push`: it must be false for each of them.
The file says nothing about `pop`, memory, or several threads sharing one buffer.
-/
namespace PushContract

/-- `(i + n) % cap` with one comparison and no division, for `i < cap` and `n ≤ cap`. -/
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

/-- The representation invariant: `head` is a slot, and there are at most `cap` items. -/
def RingBuf.Inv (rb : RingBuf) : Prop := rb.head < rb.cap ∧ rb.size ≤ rb.cap

/-- `Inv` can be decided, so the check can evaluate a statement that uses it. -/
instance (rb : RingBuf) : Decidable rb.Inv := by
  unfold RingBuf.Inv
  exact inferInstance

/-- The slot that holds the item `t` places after the oldest. -/
def RingBuf.slot (rb : RingBuf) (t : Nat) : Nat := wrapAdd rb.cap rb.head t

/-- The abstraction function: the queue the buffer stands for, oldest first. -/
def RingBuf.view (rb : RingBuf) : List Nat :=
  (List.range rb.size).map (fun t => rb.data[rb.slot t]!)

/-- Add `x` at the back. A full buffer refuses it and stays as it is. -/
def RingBuf.push (rb : RingBuf) (x : Nat) : RingBuf :=
  if rb.size = 0 then
    { rb with data := rb.data.set! (rb.slot 0) x, head := rb.head + rb.cap, size := 1 }
  else if rb.size < rb.cap then
    { rb with data := rb.data.set! (rb.slot rb.size) x, size := rb.size + 1 }
  else rb

/-- The model of `push`: a bounded queue as a list, oldest first. -/
def Model.push (cap : Nat) (q : List Nat) (x : Nat) : List Nat :=
  if q.length < cap then q ++ [x] else q

/-- A few (buffer, item) pairs to try a statement on with `./prove mutate`. Every buffer here
satisfies `Inv`. The check uses its own list. -/
def inputs : List (RingBuf × Nat) :=
  [(⟨#[0, 0, 0], 0, 0⟩, 5), (⟨#[30, 99, 10], 2, 2⟩, 5), (⟨#[1, 2, 3], 1, 3⟩, 4)]

theorem view_length (rb : RingBuf) : rb.view.length = rb.size := by
  simp [RingBuf.view]

theorem wrapAdd_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : wrapAdd cap i n < cap := by
  unfold wrapAdd
  split <;> omega

theorem wrapAdd_inj (cap i a b : Nat) (ha : a < cap) (hb : b < cap)
    (h : wrapAdd cap i a = wrapAdd cap i b) : a = b := by
  unfold wrapAdd at h
  split at h <;> split at h <;> omega

/-- The square for `push`: on every buffer that satisfies `Inv`, pushing and then reading the
queue is reading the queue and then pushing on the model. -/
theorem view_push (rb : RingBuf) (x : Nat) (h : rb.Inv) :
    (rb.push x).view = Model.push rb.cap rb.view x := by
  unfold RingBuf.push Model.push RingBuf.Inv RingBuf.cap at *
  rw [view_length]
  split
  · simp [RingBuf.view, RingBuf.slot, RingBuf.cap, List.range_succ]
    grind [wrapAdd_inj, wrapAdd_lt]
  · rfl

-- >>> GAP s1 (core): for every buffer p.1 that satisfies Inv and every item p.2, push keeps Inv and its view is the model's push.
def spec (push : RingBuf → Nat → RingBuf) : Prop :=
  ∀ p : RingBuf × Nat, p.1.Inv →
    (push p.1 p.2).Inv ∧ (push p.1 p.2).view = Model.push p.1.cap p.1.view p.2
-- <<< GAP s1

-- >>> GAP g1 (core): RingBuf.push meets your statement.
theorem spec_ref : spec RingBuf.push := by
  intro p h
  constructor
  · unfold RingBuf.push
    split
    · grind [RingBuf.Inv, RingBuf.cap]
    · exact h
  · exact view_push p.1 p.2 h
-- <<< GAP g1

end PushContract
