-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45 twin, package 3: the contract handed to the agent. A contract is a Lean file of
definitions and statements with `sorry` in place of the bodies the agent writes and of every
proof. This is course text: it is what was agreed.

An undo history is a stack: the last action pushed is the first one undone. The stack keeps
its items in a list, newest first. The agent writes `push` and `pop?` and proves the four
theorems.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace UndoStackContract

/-- An undo history: the actions, newest first. -/
structure Stack where
  items : List Nat

/-- How many actions the history holds. -/
def Stack.size (s : Stack) : Nat := s.items.length

/-- Record action `x` as the newest. -/
def Stack.push (x : Nat) (s : Stack) : Stack := sorry

/-- Undo: the newest action, with the history that is left; `none` when the history is empty. -/
def Stack.pop? (s : Stack) : Option (Nat × Stack) := sorry

/-- Undo right after recording `x` gives back `x` and the history before it. -/
theorem pop?_push (x : Nat) (s : Stack) : (s.push x).pop? = some (x, s) := sorry

/-- Recording an action makes the history one longer. -/
theorem size_push (x : Nat) (s : Stack) : (s.push x).size = s.size + 1 := sorry

/-- Undo takes exactly one action off the history. -/
theorem size_pop? (s s' : Stack) (x : Nat) (h : s.pop? = some (x, s')) : s.size = s'.size + 1 :=
  sorry

/-- Undo says `none` only when the history is empty. -/
theorem pop?_none (s : Stack) (h : s.pop? = none) : s.size = 0 := sorry

/-- Witness: after recording 3 on an empty history, undo hands back 3. -/
theorem pop?_witness : ((Stack.mk []).push 3).pop?.map Prod.fst = some 3 := sorry

end UndoStackContract
