-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassifyEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Each answer that says what Lean does is
a declaration or a check here, numbered by question; the two `bv_decide` answers are in
`ClassifyBvEvidence.lean`, whose axiom list is not the standard one. A move that fails is shown with
`fail_if_success` (it succeeds only when the move fails), so the file builds and still records the
failure. Checked by `./prove check` with `ClassifyEvidence.check.toml` (`expect = "pass"`).
-/
namespace ClassifyEvidence

/-! ## Q1: the same subtraction truncates on `Nat` and wraps on `UInt64` -/
example : (5 : Nat) - 7 = 0 := by decide
example : (5 : UInt64) - 7 = 0xFFFF_FFFF_FFFF_FFFE := by decide
example : (0xFFFF_FFFF_FFFF_FFFE : UInt64).toNat = 18446744073709551614 := by decide

/-! ## Q3: `a + b < a` can hold for words, never for natural numbers -/
example : (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 1 < 0xFFFF_FFFF_FFFF_FFFF := by decide
example (a b : Nat) (h : a + b < a) : False := by omega

/-! ## Q4: `none` from `exec` means the budget ran out, not that the program runs forever -/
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

/-- A counter that counts up to `limit`. -/
def countUp (limit : Nat) : Cmd Nat :=
  Cmd.loop (fun n => n < limit) (Cmd.assign fun n => n + 1)

example : exec 8 (countUp 10) 0 = none := by decide
example : exec 12 (countUp 10) 0 = some 10 := by decide

/-! ## Q5: `∈` on a key type that derives only `BEq` has no decision procedure -/
structure KeyB where
  id : Nat
  deriving BEq

structure KeyD where
  id : Nat
  deriving DecidableEq

example : ∀ u ∈ [KeyD.mk 1], u ∈ [KeyD.mk 1, KeyD.mk 2] := by decide
example : (∀ u ∈ [KeyB.mk 1], u ∈ [KeyB.mk 1, KeyB.mk 2]) = (∀ u ∈ [KeyB.mk 1], u ∈ [KeyB.mk 1, KeyB.mk 2]) := by
  fail_if_success decide
  rfl

/-! ## Q6: `Fin 8` wraps modulo 8 in both directions -/
example : (6 : Fin 8) + 3 = 1 := by decide
example : (2 : Fin 8) - 5 = 5 := by decide

/-! ## Q8: `decide` evaluates a claim about every byte; about every 64-bit word it runs too deep -/
def checksum : List UInt8 → UInt8
  | [] => 0
  | b :: bs => b + checksum bs

example : ∀ b : UInt8, checksum [b] = b := by decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ∀ w : UInt64, w + 0 = w := by decide

/-! ## Q9: the field `total` rules out a canary share above 10000 -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

example (sp : Split) (h : sp.canary = 12000) : False := by
  have := sp.total
  omega

/-! ## Q10: a `for` loop over an array is accepted as a plain `def`, and runs once per element -/
def totalBytes (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    s := s + x
  return s

#guard totalBytes #[200, 404, 1500] == 2104

end ClassifyEvidence
