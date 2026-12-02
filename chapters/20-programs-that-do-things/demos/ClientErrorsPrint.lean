-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClientErrorsPrint
The loop of exercise 20-01-st, with its `#print` pinned, so that the exercise's answers are
checked against what Lean prints. A status code from 400 to 499 is a client error. Where does the
early `return` go in the printed loop?
-/
namespace ClientErrorsPrint

def firstClientError (codes : Array Nat) : Option Nat := Id.run do
  for c in codes do
    if 400 ≤ c ∧ c < 500 then return some c
  return none

set_option format.width 120 in
/--
info: def ClientErrorsPrint.firstClientError : Array Nat → Option Nat :=
fun codes =>
  (do
      let __s ←
        forIn codes (none, ()) fun c __s =>
            if 400 ≤ c ∧ c < 500 then pure (ForInStep.done (some (some c), ())) else pure (ForInStep.yield (none, ()))
      have __r : Option (Option Nat) × Unit := __s
      match __r.fst with
        | some r => pure r
        | none => pure none).run
-/
#guard_msgs in
#print firstClientError

/-- info: some 404 -/
#guard_msgs in
#eval firstClientError #[200, 404, 503, 429]

end ClientErrorsPrint
