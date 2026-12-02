-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FreeShipping
Warm-up for lesson 22-01. A shop's checkout as a program in the tiny language: shipping is free
from 5000 cents up and costs 499 cents below that, and the total is the subtotal plus shipping.
You write the program; two runs of it are locked, and `decide` checks each one by running it.
-/
namespace FreeShipping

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

/-! ## The checkout -/

/-- A shopping cart at checkout, in cents. -/
structure Cart where
  subtotal : Nat
  shipping : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- Shipping is 0 when the subtotal is at least 5000 cents and 499 below that; then the total is
the subtotal plus shipping. Which statement decides the shipping, and which one comes after it? -/
-- >>> GAP s1 (warm-up): an ite on the subtotal that sets shipping, then an assign of the total.
def checkout : Cmd Cart :=
  Cmd.seq
    (Cmd.ite (fun s => s.subtotal ≥ 5000)
      (Cmd.assign fun s => { s with shipping := 0 })
      (Cmd.assign fun s => { s with shipping := 499 }))
    (Cmd.assign fun s => { s with total := s.subtotal + s.shipping })
-- <<< GAP s1

/-! ## Two runs -/

/-- A cart of 60 dollars ships free. -/
theorem run_big : exec 10 checkout { subtotal := 6000, shipping := 0, total := 0 }
    = some { subtotal := 6000, shipping := 0, total := 6000 } := by
  -- >>> GAP g1 (warm-up): run the program on this closed input.
  decide
  -- <<< GAP g1

/-- A cart of 12 dollars pays 499 cents for shipping. -/
theorem run_small : exec 10 checkout { subtotal := 1200, shipping := 0, total := 0 }
    = some { subtotal := 1200, shipping := 499, total := 1699 } := by
  -- >>> GAP g2 (warm-up): run the program on this closed input.
  decide
  -- <<< GAP g2

end FreeShipping
