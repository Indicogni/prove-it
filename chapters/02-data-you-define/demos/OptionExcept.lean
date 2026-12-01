-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OptionExcept
A port number read from a config line can be missing, malformed or out of range. Each step below
returns a value that says "here is the result" or "this went wrong, and why". What does the chain
return when the second step fails: does the third step still run?
-/
namespace OptionExcept

/-- Read a port number, or say why it is not one. -/
def parsePort (s : String) : Except String Nat :=
  match s.toNat? with
  | some n => if n < 65536 then Except.ok n else Except.error s!"port {n} is out of range"
  | none => Except.error s!"not a number: {s}"

/-- Split `key=value` into its two sides, or say why the line has another shape. -/
def splitKV (line : String) : Except String (String × String) :=
  match line.splitOn "=" with
  | [k, v] => Except.ok (k, v)
  | _ => Except.error s!"expected key=value: {line}"

/-- Both steps, chained with `do`: the second runs only if the first succeeded. -/
def parseLine (line : String) : Except String (String × Nat) := do
  let (k, v) ← splitKV line
  let n ← parsePort v
  return (k, n)

/-- The same chain, written with `>>=` instead of `do`. -/
def parseLineBind (line : String) : Except String (String × Nat) :=
  splitKV line >>= fun (k, v) => parsePort v >>= fun n => pure (k, n)

/-- info: Except.ok ("port", 8080) -/
#guard_msgs in
#eval parseLine "port=8080"

/-- info: Except.error "expected key=value: port8080" -/
#guard_msgs in
#eval parseLine "port8080"

/-- info: Except.error "not a number: 80x" -/
#guard_msgs in
#eval parseLine "port=80x"

/-- info: Except.error "port 70000 is out of range" -/
#guard_msgs in
#eval parseLine "port=70000"

/-- info: Except.error "not a number: 80x" -/
#guard_msgs in
#eval parseLineBind "port=80x"

/-- Divide, or give `none` when the divisor is zero. -/
def safeDiv (a b : Nat) : Option Nat := if b == 0 then none else some (a / b)

/-- Two divisions in a row; the second needs the first's result. -/
def twoSteps (a b c : Nat) : Option Nat := do
  let x ← safeDiv a b
  let y ← safeDiv x c
  return x + y

/-- info: some 30 -/
#guard_msgs in
#eval twoSteps 100 5 2

/-- info: none -/
#guard_msgs in
#eval twoSteps 100 0 2

/-- info: none -/
#guard_msgs in
#eval twoSteps 100 5 0

/-- info: Option.bind : Option Nat → (Nat → Option Nat) → Option Nat -/
#guard_msgs in
#check (Option.bind : Option Nat → (Nat → Option Nat) → Option Nat)

/-- info: instMonadOption -/
#guard_msgs in
#synth Monad Option

/-- info: Except.instMonad -/
#guard_msgs in
#synth Monad (Except String)

/-- `throw e` is a step that stops the chain on purpose, with the error `e`. Inside `do`, an `if`
with no `else` runs its step only when the test holds; otherwise the block goes on. -/
def needPositive (n : Nat) : Except String Nat := do
  if n == 0 then throw "zero is not allowed"
  return n

/-- info: Except.error "zero is not allowed" -/
#guard_msgs in
#eval needPositive 0

/-- info: Except.ok 7 -/
#guard_msgs in
#eval needPositive 7

/-- A `do` block with no effect at all, run with `Id.run`. -/
def noEffects : Nat := Id.run do
  let x := 3
  let y := x * 2
  return x + y

/-- info: 9 -/
#guard_msgs in
#eval noEffects

#eval noEffects -- @at noEffects

end OptionExcept
