-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SmallestBudget
Read-the-state item 22-01-st. The chapter's payment and search, with runs to read in the Infoview.
Read them, answer the questions in `ANSWERS.toml`, then prove the one run at the end of the file.
-/
namespace SmallestBudget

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

/-! ## The payment -/

/-- A card payment, in cents. -/
structure Payment where
  amount : Nat
  fee : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- The fee is 3 percent of the amount, rounded down, and never more than 500 cents. Then the
total is the amount plus the fee. -/
def charge : Cmd Payment :=
  Cmd.seq (Cmd.assign fun s => { s with fee := s.amount * 3 / 100 })
    (Cmd.seq
      (Cmd.ite (fun s => s.fee > 500) (Cmd.assign fun s => { s with fee := 500 }) Cmd.skip)
      (Cmd.assign fun s => { s with total := s.amount + s.fee }))

-- Put the cursor at the end of each `#eval` line and read the Infoview.
#eval exec 10 charge { amount := 17000, fee := 0, total := 0 }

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

/-- The search for 23 in `batch`, from a start state with leftover values. -/
def find23 : SearchState := { arr := batch, key := 23, i := 9, found := true }

#eval exec 100 search find23

#eval (exec 6 search find23, exec 7 search find23, exec 8 search find23, exec 9 search find23)

/-! ## One run to prove -/

/-- The small payment does not finish on a budget of 3 either. -/
theorem small_three : exec 3 charge { amount := 2000, fee := 0, total := 0 } = none := by
  -- >>> GAP g1 (read-state): run the program on this closed input.
  sorry -- GAP
  -- <<< GAP g1

end SmallestBudget
