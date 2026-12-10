-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UndoStack
An undo history kept as a stack: `push`, `pop?` and the contract's theorems.
-/
namespace UndoStack

/-- An undo history: the actions, newest first. -/
structure Stack where
  items : List Nat

/-- How many actions the history holds. -/
def Stack.size (s : Stack) : Nat := s.items.length

/-- Record action `x` as the newest: it goes on the head of the list. -/
def Stack.push (x : Nat) (s : Stack) : Stack := ⟨x :: s.items⟩

/-- Undo: take the head of the list. -/
def Stack.pop? (s : Stack) : Option (Nat × Stack) :=
  match s.items with
  | [] => none
  | x :: rest => some (x, ⟨rest⟩)

/-- A stack is its list: two stacks with the same items are the same stack. -/
theorem Stack.ext_items (s : Stack) : (⟨s.items⟩ : Stack) = s := rfl

theorem pop?_push (x : Nat) (s : Stack) : (s.push x).pop? = some (x, s) := by
  simp only [Stack.push, Stack.pop?, Stack.ext_items]

theorem size_push (x : Nat) (s : Stack) : (s.push x).size = s.size + 1 := by
  simp only [Stack.push, Stack.size, List.length_cons]

theorem size_pop? (s s' : Stack) (x : Nat) (h : s.pop? = some (x, s')) : s.size = s'.size + 1 := by
  cases s with
  | mk items =>
    cases items with
    | nil => simp only [Stack.pop?, reduceCtorEq] at h
    | cons y rest =>
      simp only [Stack.pop?, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨_, rfl⟩ := h
      simp only [Stack.size, List.length_cons]

theorem pop?_none (s : Stack) (h : s.pop? = none) : s.size = 0 := by
  cases s with
  | mk items =>
    cases items with
    | nil => rfl
    | cons y rest => simp only [Stack.pop?, reduceCtorEq] at h

theorem pop?_witness : ((Stack.mk []).push 3).pop?.map Prod.fst = some 3 := by
  rfl

end UndoStack
