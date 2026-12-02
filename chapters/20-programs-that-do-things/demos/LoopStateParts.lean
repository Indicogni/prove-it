-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopStateParts
Which names does a loop carry from pass to pass? `summarizeSizes` declares two `let mut` names
but its loop reassigns only one (a bug: it never counts the requests). `indexOver` returns early
and also counts. What does `#print` put into the loop's state in each case?
-/
namespace LoopStateParts

/-- The number of requests and the total of their response sizes; the loop forgets to count. -/
def summarizeSizes (xs : Array Nat) : Nat × Nat := Id.run do
  let mut requests := 0
  let mut bytes := 0
  for x in xs do
    bytes := bytes + x
  return (requests, bytes)

/--
info: def LoopStateParts.summarizeSizes : Array Nat → Nat × Nat :=
fun xs =>
  (have requests := 0;
    have bytes := 0;
    do
    let __s ←
      forIn xs bytes fun x __s =>
          have bytes := __s;
          have bytes := bytes + x;
          pure (ForInStep.yield bytes)
    have bytes : Nat := __s
    pure (requests, bytes)).run
-/
#guard_msgs (whitespace := lax) in
#print summarizeSizes

/-- info: (0, 7) -/
#guard_msgs in
#eval summarizeSizes #[3, 4]

/-- The position of the first response size above `lim`, counting from 0, or `none`. -/
def indexOver (lim : Nat) (xs : Array Nat) : Option Nat := Id.run do
  let mut i := 0
  for x in xs do
    if x > lim then return some i
    i := i + 1
  return none

/--
info: def LoopStateParts.indexOver : Nat → Array Nat → Option Nat :=
fun lim xs =>
  (have i := 0;
    do
    let __s ←
      forIn xs (none, i) fun x __s =>
          have i := __s.snd;
          if x > lim then pure (ForInStep.done (some (some i), i))
          else
            have i := i + 1;
            pure (ForInStep.yield (none, i))
    have __r : Option (Option Nat) := __s.fst
    match __r with
      | some r => pure r
      | none => pure none).run
-/
#guard_msgs (whitespace := lax) in
#print indexOver

/-- info: some 1 -/
#guard_msgs in
#eval indexOver 100 #[3, 250, 7, 400]

end LoopStateParts
