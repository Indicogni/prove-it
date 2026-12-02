-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.WP
/-!
# ContractPure
Lesson 22-05 (experimental), the `:::deeper` section on contracts. The contract of
`ContractCheck.pickTimeout`, on a plain function `Nat → Nat → Nat` instead of an `Id`-valued
one. Does Lean accept the clause?
-/
namespace ContractPure

open Std.WP

set_option experimental.intrinsic true
set_option experimental.vcgen true

/-- Use the larger of the client's and the server's timeout, in milliseconds. -/
def pickTimeout (client server : Nat) : Nat
  ensures r => r ≥ client ∧ r ≥ server
  := max client server

end ContractPure
