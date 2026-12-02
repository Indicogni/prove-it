-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlowCount
Core (code) for lesson 22-01. A monitoring job counts the requests in a batch whose latency, in
milliseconds, is above a limit. You write the count as a while loop in the tiny language. Four runs
are locked: three that finish and one whose budget is too small.
-/
namespace SlowCount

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

/-! ## The count -/

/-- The variables of the job: the batch of latencies, the limit, an index and the count so far. -/
structure Slow where
  arr : List Nat
  limit : Nat
  i : Nat
  count : Nat
  deriving Repr, DecidableEq

/-- Latencies of five requests, in milliseconds. -/
def latencies : List Nat := [120, 950, 500, 1300, 610]

/-- Set `i` and `count` to 0. Then, while `i` is below the length of `arr`: if the latency in cell
`i` is above `limit`, add one to `count`; then add one to `i`. Which statement goes inside the loop,
and which goes before it? -/
-- >>> GAP s1 (core): set i and count to 0, then a loop over the cells that counts the slow ones.
def countSlow : Cmd Slow :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, count := 0 })
    (Cmd.loop (fun s => s.i < s.arr.length)
      (Cmd.seq
        (Cmd.ite (fun s => readAt s.arr s.i > s.limit)
          (Cmd.assign fun s => { s with count := s.count + 1 })
          Cmd.skip)
        (Cmd.assign fun s => { s with i := s.i + 1 })))
-- <<< GAP s1

/-! ## Four runs -/

/-- Above 500 ms: 950, 1300 and 610. A latency of exactly 500 is not above the limit. -/
theorem run_batch : exec 20 countSlow { arr := latencies, limit := 500, i := 0, count := 0 }
    = some { arr := latencies, limit := 500, i := 5, count := 3 } := by
  -- >>> GAP g1 (core): run the program on this closed input.
  decide
  -- <<< GAP g1

/-- A stricter limit, and a state left over from an earlier batch: `i` and `count` start wrong. -/
theorem run_strict : exec 20 countSlow { arr := latencies, limit := 1000, i := 3, count := 8 }
    = some { arr := latencies, limit := 1000, i := 5, count := 1 } := by
  -- >>> GAP g2 (core): run the program on this closed input.
  decide
  -- <<< GAP g2

/-- An empty batch has no slow request. -/
theorem run_empty : exec 20 countSlow { arr := [], limit := 500, i := 2, count := 4 }
    = some { arr := [], limit := 500, i := 0, count := 0 } := by
  -- >>> GAP g3 (core): run the program on this closed input.
  decide
  -- <<< GAP g3

/-- A budget of 5 is too small for a loop over five cells. -/
theorem run_short : exec 5 countSlow { arr := latencies, limit := 500, i := 0, count := 0 }
    = none := by
  -- >>> GAP g4 (core): run the program on this closed input.
  decide
  -- <<< GAP g4

end SlowCount
