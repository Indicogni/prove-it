-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.WP
/-!
# ContractCheck
Lesson 22-05 (experimental), the `:::deeper` section on contracts. A definition can carry an
`ensures` clause; Lean then tries to prove it with `vcgen` while it elaborates the definition.
Three tries: a correct clause, a wrong one and a weak one. Which ones does Lean accept? The fourth
try, a clause on a plain function, is `ContractPure`.
-/
namespace ContractCheck

open Std.WP

/--
warning: The `ensures` clause is part of the experimental intrinsic verification syntax; `set_option experimental.intrinsic true` acknowledges its experimental status and silences this warning.
---
warning: The `vcgen` tactic is an experimental drop-in replacement for `mvcgen` that will eventually replace it; `set_option experimental.vcgen true` acknowledges its experimental status and silences this warning.
-/
#guard_msgs in
/-- Use the larger of the client's and the server's timeout, in milliseconds. -/
def pickTimeout (client server : Nat) : Id Nat
  ensures r => r ≥ client ∧ r ≥ server
  := do
  if client ≤ server then return server else return client

set_option experimental.intrinsic true
set_option experimental.vcgen true

/-- info: ContractCheck.pickTimeout.spec (client server : Nat) :
  ⦃ Lean.Order.top ⦄ pickTimeout client server ⦃ fun r => r ≥ client ∧ r ≥ server ⦄ -/
#guard_msgs in
#check pickTimeout.spec

/--
error: unproved verification conditions for the contract of `pickTimeoutWrong`; discharge them in a `where finally | spec => ...` section of the definition
case vc2
client server : Nat
h✝ : client ≤ server
⊢ server ≤ client

case vc3
client server : Nat
h✝ : ¬client ≤ server
⊢ client ≤ server
-/
#guard_msgs in
/-- A teammate's version: it returns the smaller timeout. -/
def pickTimeoutWrong (client server : Nat) : Id Nat
  ensures r => r ≥ client ∧ r ≥ server
  := do
  if client ≤ server then return client else return server

/-- A clause that every result meets: zero is accepted. -/
def pickTimeoutWeak (client server : Nat) : Id Nat
  ensures r => r ≥ 0
  := do
  return 0

end ContractCheck
