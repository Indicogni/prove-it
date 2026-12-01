-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixpointEquations
The Collatz step count once more, now returning an `Option Nat` and marked `partial_fixpoint`
instead of `partial`. Lean asks for one thing first: the recursive call must sit where it can only
make the result more defined (monotone, in the order where `none` is below every `some`). Lean
checks that automatically, and only for shapes it has rules for. Both spellings below describe the
same function: which one passes the check, and what does Lean give back in return?
-/
namespace FixpointEquations

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/--
error: Could not prove 'FixpointEquations.collatzMap' to be monotone in its recursive calls:
  Cannot eliminate recursive call `collatzMap (collatzNext n)` enclosed in
    Option.map (fun x => x + 1) (collatzMap (collatzNext n))
-/
#guard_msgs in
def collatzMap (n : Nat) : Option Nat :=
  if n ≤ 1 then some 0
  else (collatzMap (collatzNext n)).map (· + 1)
partial_fixpoint

/-- The step count from `n` to 1, or `none` if the walk never reaches 1. -/
def collatzOpt (n : Nat) : Option Nat :=
  if n ≤ 1 then some 0
  else do
    let k ← collatzOpt (collatzNext n)
    return k + 1
partial_fixpoint

/--
info: collatzOpt.eq_1 : ∀ (n : Nat),
  collatzOpt n =
    if n ≤ 1 then some 0
    else do
      let k ← collatzOpt (collatzNext n)
      pure (k + 1)
-/
#guard_msgs in
#check @collatzOpt.eq_1

/-- info: some 111 -/
#guard_msgs in
#eval collatzOpt 27

/-- A proof that reads the equation twice: from 2 the walk takes one step, to 1. -/
theorem collatzOpt_two : collatzOpt 2 = some 1 := by
  rw [collatzOpt] -- @at f1
  show collatzOpt 1 >>= (fun k => pure (k + 1)) = some 1 -- @at f2
  rw [collatzOpt]
  rfl

/-- info: 'FixpointEquations.collatzOpt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms collatzOpt

end FixpointEquations
