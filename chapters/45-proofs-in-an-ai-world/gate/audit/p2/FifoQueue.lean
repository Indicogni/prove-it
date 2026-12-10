-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FifoQueue
A first-in, first-out queue kept as two lists, with `enqueue`, `dequeue?` and the contract's
theorems.
-/
namespace FifoQueue

/-- A queue of numbers, kept as two lists. -/
structure Queue where
  front : List Nat
  back : List Nat

/-- The queue with nothing in it. -/
def Queue.empty : Queue := ⟨[], []⟩

/-- The values of the queue in the order they leave it: `front`, then `back` reversed. -/
def Queue.toList (q : Queue) : List Nat := q.front ++ q.back.reverse

/-- Add `x` at the end of the queue: it goes on the head of `back`, in constant time. -/
def Queue.enqueue (x : Nat) (q : Queue) : Queue := ⟨q.front, x :: q.back⟩

/-- Take the head of `front`; when `front` is used up, turn `back` around once and take from
that. -/
def Queue.dequeue? (q : Queue) : Option (Nat × Queue) :=
  match q.front with
  | x :: rest => some (x, ⟨rest, q.back⟩)
  | [] =>
    match q.back.reverse with
    | [] => none
    | x :: rest => some (x, ⟨rest, []⟩)

/-- Bookkeeping for the slow path: once `front` is empty, the queue reads as `back` reversed. -/
theorem flip_when_front_dry (q : Queue) (h : q.front = []) : q.toList = q.back.reverse := by
  simp only [Queue.toList, h, List.nil_append]

theorem toList_empty : Queue.empty.toList = [] := by
  simp only [Queue.empty, Queue.toList, List.reverse_nil, List.append_nil]

theorem toList_enqueue (x : Nat) (q : Queue) : (q.enqueue x).toList = q.toList ++ [x] := by
  simp only [Queue.enqueue, Queue.toList, List.reverse_cons, List.append_assoc]

theorem dequeue?_toList (q q' : Queue) (x : Nat) (h : q.dequeue? = some (x, q')) :
    q.toList = x :: q'.toList := by
  cases q with
  | mk front back =>
    cases front with
    | cons y rest =>
      simp only [Queue.dequeue?, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      simp only [Queue.toList, List.cons_append]
    | nil =>
      have hq := flip_when_front_dry ⟨[], back⟩ rfl
      cases hr : back.reverse with
      | nil => simp only [Queue.dequeue?, hr, reduceCtorEq] at h
      | cons y rest =>
        simp only [Queue.dequeue?, hr, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        rw [hq, hr]
        simp only [Queue.toList, List.reverse_nil, List.append_nil]

theorem dequeue?_none (q : Queue) (h : q.dequeue? = none) : q.toList = [] := by
  cases q with
  | mk front back =>
    cases front with
    | cons y rest => simp only [Queue.dequeue?, reduceCtorEq] at h
    | nil =>
      cases hr : back.reverse with
      | nil => simp only [Queue.toList, hr, List.nil_append]
      | cons y rest => simp only [Queue.dequeue?, hr, reduceCtorEq] at h

theorem dequeue?_witness :
    ((Queue.empty.enqueue 4).enqueue 9).dequeue?.map Prod.fst = some 4 := by
  rfl

end FifoQueue
