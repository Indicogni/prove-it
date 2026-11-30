-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Double
Two functions for the Evaluation Stepper, both defined by structural recursion or none at all.
Fixture for the site generator.
-/
namespace Double

def double (n : Nat) : Nat := n + n

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

end Double
