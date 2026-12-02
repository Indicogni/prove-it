-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopExits
Two ways to leave a `for` loop early. `firstOver` returns the first response size above a limit,
with `return` inside the loop. `checkPorts` reads config fields as port numbers and stops at the
first field that is not a number from 1 to 65535, with `throw` in the `Except` monad. Neither
touches the outside world. How does a `return` inside a loop become a value the rest of the
function can read?
-/
namespace LoopExits

def firstOver (lim : Nat) (xs : Array Nat) : Option Nat := Id.run do
  for x in xs do
    if x > lim then return some x
  return none

/-- info: some 250 -/
#guard_msgs in
#eval firstOver 100 #[3, 250, 7, 400]

/-- info: none -/
#guard_msgs in
#eval firstOver 1000 #[3, 250, 7, 400]

set_option format.width 120 in
/--
info: def LoopExits.firstOver : Nat → Array Nat → Option Nat :=
fun lim xs =>
  (do
      let __s ←
        forIn xs (none, ()) fun x __s =>
            if x > lim then pure (ForInStep.done (some (some x), ())) else pure (ForInStep.yield (none, ()))
      have __r : Option (Option Nat) × Unit := __s
      match __r.fst with
        | some r => pure r
        | none => pure none).run
-/
#guard_msgs in
#print firstOver

def checkPorts (fields : List String) : Except String Unit := do
  for s in fields do
    match s.toNat? with
    | some p =>
      if p = 0 ∨ p ≥ 65536 then throw ("port out of range: " ++ s)
    | none => throw ("not a number: " ++ s)
  return ()

/-- info: Except.error "port out of range: 70000" -/
#guard_msgs in
#eval checkPorts ["80", "443", "70000", "x1"]

/-- info: Except.error "not a number: x1" -/
#guard_msgs in
#eval checkPorts ["80", "x1", "70000"]

/-- info: Except.ok () -/
#guard_msgs in
#eval checkPorts ["80", "443"]

end LoopExits
