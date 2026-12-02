-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotsInRange
Warm-up for lesson 25-02. The ring buffer of the lesson, with its abstraction function `view`, its
invariant `Inv` and the square for `push`. Prove three facts: one slot past the head, then `t` more,
is `t + 1` past the head; a new buffer stands for the empty queue; and one push into a buffer with
no items stands for the one-item queue. The file says nothing about `pop` itself, memory or threads.
-/
namespace SlotsInRange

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

/-- An empty buffer of capacity `cap`, every slot holding `0`. -/
def RingBuf.new (cap : Nat) : RingBuf := ⟨Array.replicate cap 0, 0, 0⟩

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

/-- The model of `push`: a bounded queue as a list, oldest first. -/
def Model.push (cap : Nat) (q : List Nat) (x : Nat) : List Nat :=
  if q.length < cap then q ++ [x] else q

/-- One past slot `i`, then `t` more, is `t + 1` places after `i`: the slot arithmetic of `pop`,
which moves `head` on by one slot. -/
-- >>> GAP g1 (warm-up): unfold wrapAdd, split every comparison, close every case.
theorem wrapAdd_succ (cap i t : Nat) (hi : i < cap) (ht : t + 1 < cap) :
    wrapAdd cap (wrapAdd cap i 1) t = wrapAdd cap i (t + 1) := by
  unfold wrapAdd
  split <;> split <;> split <;> omega
-- <<< GAP g1

/-- Two offsets below the capacity that land on the same slot are the same offset. -/
theorem wrapAdd_inj (cap i a b : Nat) (ha : a < cap) (hb : b < cap)
    (h : wrapAdd cap i a = wrapAdd cap i b) : a = b := by
  unfold wrapAdd at h
  split at h <;> split at h <;> omega

theorem view_length (rb : RingBuf) : rb.view.length = rb.size := by
  simp [RingBuf.view]

theorem wrapAdd_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : wrapAdd cap i n < cap := by
  unfold wrapAdd
  split <;> omega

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

/-- A new buffer with at least one slot satisfies `Inv`. -/
theorem new_inv (n : Nat) : (RingBuf.new (n + 1)).Inv := by
  simp [RingBuf.new, RingBuf.Inv, RingBuf.cap]

/-- The start of the refinement: a new buffer stands for the empty queue. -/
-- >>> GAP g2 (warm-up): the view of a buffer with no items.
theorem view_new (n : Nat) : (RingBuf.new (n + 1)).view = [] := by
  rfl
-- <<< GAP g2

/-- One square, applied: on every buffer that satisfies `Inv` and holds no items, one push
stands for the one-item queue. -/
-- >>> GAP g3 (warm-up): rewrite with the square for push, then compute the model's push.
theorem view_push_empty (rb : RingBuf) (x : Nat) (h : rb.Inv) (h0 : rb.size = 0) :
    (rb.push x).view = [x] := by
  rw [view_push rb x h]
  have hv : rb.view = [] := by simp [RingBuf.view, h0]
  rw [hv]
  unfold RingBuf.Inv at h
  simp [Model.push]
  omega
-- <<< GAP g3

/-- Witness for `wrapAdd_succ`: head at slot 7 of 8 slots, so the slot one past it wraps to slot 0.
`7 < 8` and `2 + 1 < 8` both hold, so the theorem's hypotheses can all be true at once. -/
theorem wrapAdd_succ_witness : wrapAdd 8 (wrapAdd 8 7 1) 2 = wrapAdd 8 7 3 :=
  wrapAdd_succ 8 7 2 (by decide) (by decide)

/-- Witness for `view_push_empty`: a new buffer of one slot satisfies `Inv` and holds no items, so
the theorem's hypotheses can all be true at once. -/
theorem view_push_empty_witness : ((RingBuf.new 1).push 5).view = [5] :=
  view_push_empty (RingBuf.new 1) 5 (new_inv 0) rfl

end SlotsInRange
