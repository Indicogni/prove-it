-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidLoop
Euclid's algorithm as a while loop in the tiny language: while `b` is not zero, replace the pair
`(a, b)` by `(b, a % b)`, in one assignment. What is left in `a` when the loop stops, and does it
agree with the library's `Nat.gcd`?
-/
namespace EuclidLoop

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

/-! ## Euclid's loop -/

/-- Three variables: the pair `a`, `b`, and `t`, a spare cell for the swap. -/
structure Euclid where
  a : Nat
  b : Nat
  deriving Repr, DecidableEq

/-- While `b ≠ 0`: `(a, b) := (b, a % b)`, both read from the state before the pass. -/
def euclid : Cmd Euclid :=
  Cmd.loop (fun s => s.b ≠ 0)
    (Cmd.assign fun s => { s with a := s.b, b := s.a % s.b })

#eval exec 100 euclid { a := 1071, b := 462 } -- @at run

#eval Nat.gcd 1071 462 -- @at gcd

end EuclidLoop
