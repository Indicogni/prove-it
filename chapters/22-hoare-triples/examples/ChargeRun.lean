-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChargeRun
Lesson 22-01's worked file. The card payment of the chapter, written as a program in the tiny
language, and run by `exec` one statement at a time. Which state does each statement leave, and how
small can the budget be before the run cannot finish?
-/
namespace ChargeRun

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

/-! ## The three statements, one at a time -/

/-- The first statement of `charge`: 3 percent of the amount, rounded down. -/
def feeStep : Cmd Payment :=
  Cmd.assign fun s => { s with fee := s.amount * 3 / 100 }

/-- The second statement: the cap. -/
def capStep : Cmd Payment :=
  Cmd.ite (fun s => s.fee > 500) (Cmd.assign fun s => { s with fee := 500 }) Cmd.skip

/-- The third statement: the total. -/
def totalStep : Cmd Payment :=
  Cmd.assign fun s => { s with total := s.amount + s.fee }

/-- `charge` is the three statements in a row. Nothing runs here: both sides are the same tree. -/
theorem charge_is_three_steps : charge = Cmd.seq feeStep (Cmd.seq capStep totalStep) := rfl

/-- A large payment: 500 dollars. -/
def big : Payment := { amount := 50000, fee := 0, total := 0 }

/-! What does each statement leave behind? -/

#eval exec 10 feeStep big -- @at fee1

#eval exec 10 capStep { amount := 50000, fee := 1500, total := 0 } -- @at cap1

#eval exec 10 totalStep { amount := 50000, fee := 500, total := 0 } -- @at total1

#eval exec 10 charge big -- @at run10

/-! A small payment: 20 dollars. -/

#eval exec 10 charge { amount := 2000, fee := 0, total := 0 } -- @at small

-- A payment of 170 dollars (exercise 22-01-st).
#eval exec 10 charge { amount := 17000, fee := 0, total := 0 } -- @at mid

/-! How small can the budget be? -/

#eval exec 2 charge big -- @at fuel2

#eval exec 3 charge big -- @at fuel3

#eval exec 4 charge big -- @at fuel4

/-! `decide` can run a closed program inside a proof. Which of these two claims does it accept? -/

example : exec 4 charge big = some { amount := 50000, fee := 500, total := 50500 } := by
  decide

/--
error: Tactic `decide` proved that the proposition
  exec 2 charge big = some { amount := 50000, fee := 500, total := 50500 }
is false
-/
#guard_msgs in
example : exec 2 charge big = some { amount := 50000, fee := 500, total := 50500 } := by
  decide

end ChargeRun
