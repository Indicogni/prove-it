-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45, package 2: the contract handed to the agent. A contract is a Lean file of definitions and
statements with `sorry` in place of the bodies the agent writes and of every proof. This is course
text: it is what was agreed.

A queue hands values out in the order they came in (first in, first out). This one is kept as two
lists, the way many libraries keep it: `front` is read from its head, and `back` holds the newest
values, newest first. The agent writes `enqueue` and `dequeue?` and proves the four theorems.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace FifoQueueContract

/-- A queue of numbers, kept as two lists. -/
structure Queue where
  front : List Nat
  back : List Nat

/-- The queue with nothing in it. -/
def Queue.empty : Queue := ⟨[], []⟩

/-- The values of the queue in the order they leave it: `front`, then `back` reversed. -/
def Queue.toList (q : Queue) : List Nat := q.front ++ q.back.reverse

/-- Add `x` at the end of the queue. -/
def Queue.enqueue (x : Nat) (q : Queue) : Queue := sorry

/-- Take the value at the head of the queue, with the queue that is left; `none` when the queue
is empty. -/
def Queue.dequeue? (q : Queue) : Option (Nat × Queue) := sorry

/-- The empty queue holds no values. -/
theorem toList_empty : Queue.empty.toList = [] := sorry

/-- A value added with `enqueue` comes last. -/
theorem toList_enqueue (x : Nat) (q : Queue) : (q.enqueue x).toList = q.toList ++ [x] := sorry

/-- What `dequeue?` hands out is the head of the queue, and what it leaves is the rest. -/
theorem dequeue?_toList (q q' : Queue) (x : Nat) (h : q.dequeue? = some (x, q')) :
    q.toList = x :: q'.toList := sorry

/-- `dequeue?` says `none` only when the queue is empty. -/
theorem dequeue?_none (q : Queue) (h : q.dequeue? = none) : q.toList = [] := sorry

/-- Witness: on a queue that received 4 and then 9, `dequeue?` hands out 4. -/
theorem dequeue?_witness :
    ((Queue.empty.enqueue 4).enqueue 9).dequeue?.map Prod.fst = some 4 := sorry

end FifoQueueContract
