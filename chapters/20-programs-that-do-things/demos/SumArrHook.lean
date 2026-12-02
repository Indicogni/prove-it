-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumArrHook
The chapter's hook: a loop that adds up the response sizes in an array, written with `let mut`
and `for`. It runs like a loop in any language. `mut` looks like mutation; what does a proof see
when it looks at `sumArr`?
-/
namespace SumArrHook

def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s

/-- info: 12 -/
#guard_msgs in
#eval sumArr #[3, 4, 5]

/--
info: def SumArrHook.sumArr : Array Nat → Nat :=
fun a =>
  (have s := 0;
    do
    let __s ←
      forIn a s fun x __s =>
          have s := __s;
          have s := s + x;
          pure (ForInStep.yield s)
    have s : Nat := __s
    pure s).run
-/
#guard_msgs in
#print sumArr

end SumArrHook
