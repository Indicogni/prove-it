-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Doubling
Core (math) for lesson 22-01. Two to the power `n`, computed by a while loop that doubles `p`
exactly `n` times. You write the loop in the tiny language. Four runs are locked: three that finish
and one whose budget is too small.
-/
namespace Doubling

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

/-! ## The loop -/

/-- The variables: the exponent `n`, a counter `i` and the running power `p`. -/
structure PowState where
  n : Nat
  i : Nat
  p : Nat
  deriving Repr, DecidableEq

/-- Set `i` to 0 and `p` to 1. Then, while `i < n`, double `p` and add one to `i`. After `k`
passes, what is `p`? -/
-- >>> GAP s1 (core): set i to 0 and p to 1, then a loop that doubles p while i < n.
def doubling : Cmd PowState :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, p := 1 })
    (Cmd.loop (fun s => s.i < s.n)
      (Cmd.assign fun s => { s with i := s.i + 1, p := s.p * 2 }))
-- <<< GAP s1

/-! ## Four runs -/

/-- Two to the power 0 is 1: the loop makes no pass. -/
theorem run_zero : exec 20 doubling { n := 0, i := 0, p := 0 }
    = some { n := 0, i := 0, p := 1 } := by
  -- >>> GAP g1 (core): run the program on this closed input.
  decide
  -- <<< GAP g1

/-- Two to the power 3 is 8, from a state left over from an earlier run. -/
theorem run_three : exec 20 doubling { n := 3, i := 5, p := 7 }
    = some { n := 3, i := 3, p := 8 } := by
  -- >>> GAP g2 (core): run the program on this closed input.
  decide
  -- <<< GAP g2

/-- Two to the power 10 is 1024. -/
theorem run_ten : exec 20 doubling { n := 10, i := 0, p := 0 }
    = some { n := 10, i := 10, p := 1024 } := by
  -- >>> GAP g3 (core): run the program on this closed input.
  decide
  -- <<< GAP g3

/-- A budget of 5 is too small for ten passes. -/
theorem run_short : exec 5 doubling { n := 10, i := 0, p := 0 } = none := by
  -- >>> GAP g4 (core): run the program on this closed input.
  decide
  -- <<< GAP g4

end Doubling
