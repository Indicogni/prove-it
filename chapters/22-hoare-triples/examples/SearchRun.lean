-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SearchRun
Lesson 22-01's loop. The chapter's search, a while loop over a batch of request IDs, run by `exec`.
Where does the index stop for a key in the batch, and for a key that is not there? How much budget
does a run need when the loop makes many passes?
-/
namespace SearchRun

/-! ## Block L (22-01): the language and what its programs mean -/

/-- Cell `i` of a list of numbers. Past the end it reads `0`, the default `xs[i]!` returns there,
without the panic message `xs[i]!` prints. -/
def readAt : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, i + 1 => readAt xs i

/-- The statements of the tiny language, over a state type `σ` (a record with one field per
variable). Expressions and conditions are Lean functions of the state; the statements around
them are data.

* `skip` does nothing.
* `assign f` replaces the state `s` by `f s`; `fun s => { s with x := e }` assigns `e` to `x`.
* `seq c₁ c₂` runs `c₁`, then `c₂`.
* `ite t c₁ c₂` runs `c₁` if `t` holds, otherwise `c₂`.
* `loop t c` runs `c` again and again while `t` holds: a while loop. -/
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)
  deriving Inhabited

/-- Run `c` from `s` with a budget of `fuel`. Each statement keeps one unit and hands the rest to
each of its parts, so the budget bounds nesting depth (for a loop, the number of passes), not
time or cost. `none` means the budget ran out, not that the program failed. -/
def exec {σ : Type} : Nat → Cmd σ → σ → Option σ
  | 0, _, _ => none
  | _ + 1, Cmd.skip, s => some s
  | _ + 1, Cmd.assign f, s => some (f s)
  | fuel + 1, Cmd.seq c₁ c₂, s =>
    match exec fuel c₁ s with
    | some s₁ => exec fuel c₂ s₁
    | none => none
  | fuel + 1, Cmd.ite t c₁ c₂, s => if t s then exec fuel c₁ s else exec fuel c₂ s
  | fuel + 1, Cmd.loop t c, s =>
    if t s then
      match exec fuel c s with
      | some s₁ => exec fuel (Cmd.loop t c) s₁
      | none => none
    else some s

/-! ## The search -/

/-- The memory of a search: the array, the key, an index and a flag. -/
structure SearchState where
  arr : List Nat
  key : Nat
  i : Nat
  found : Bool
  deriving Repr, DecidableEq

/-- Look for `key` in `arr`, one cell at a time, and stop at the first match. -/
def search : Cmd SearchState :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, found := false })
    (Cmd.loop (fun s => s.i < s.arr.length ∧ s.found = false)
      (Cmd.ite (fun s => readAt s.arr s.i = s.key)
        (Cmd.assign fun s => { s with found := true })
        (Cmd.assign fun s => { s with i := s.i + 1 })))

/-- A batch of request IDs. -/
def batch : List Nat := [4, 8, 15, 16, 23, 42]

/-! Where does the index stop? -/

#eval exec 100 search { arr := batch, key := 23, i := 0, found := false } -- @at key23

-- The search for 23 with the budgets 6 to 9 (exercise 22-01-st).
#eval (List.range 4).map fun k => exec (k + 6) search { arr := batch, key := 23, i := 9, found := true } -- @at budget23

#eval exec 100 search { arr := batch, key := 4, i := 0, found := false } -- @at key4

/-! A key that is not in the batch makes the loop pass over every cell. How much budget is
enough? -/

#eval exec 8 search { arr := batch, key := 5, i := 0, found := false } -- @at miss8

#eval exec 9 search { arr := batch, key := 5, i := 0, found := false } -- @at miss9

/-! A cell past the end reads as `0`. -/

#eval readAt batch 2 -- @at cell2

#eval readAt batch 6 -- @at cell6

end SearchRun
