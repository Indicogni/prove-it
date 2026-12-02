-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ToyRsa
The toy RSA key: a public modulus `toyN`, a public exponent `toyE` and a private exponent
`toyD`. Encryption raises a message to `toyE` and keeps the remainder modulo `toyN`; decryption
does the same with `toyD`. Does decryption give every message back, including a message that shares
a factor with the modulus? The numbers are tiny on purpose: this key protects nothing.
-/
namespace ToyRsa

/-- The public modulus, the product of the primes `59` and `509`. -/
def toyN : ℕ := 30031

/-- The public exponent. -/
def toyE : ℕ := 5

/-- The private exponent, from the extended remainder loop of lesson 33-02 (`Nat.gcdA 5 29464`). -/
def toyD : ℕ := 5893

/-- Encryption: the remainder of `m ^ toyE` on division by `toyN`. -/
def encrypt (m : ℕ) : ℕ := m ^ toyE % toyN

/-- Decryption: the remainder of `c ^ toyD` on division by `toyN`. -/
def decrypt (c : ℕ) : ℕ := c ^ toyD % toyN

/-- The modulus, factored. -/
example : 30031 = 59 * 509 := by norm_num

/-- One less than each prime, multiplied. -/
example : (59 - 1) * (509 - 1) = 29464 := by norm_num

/-- The two exponents multiply to one more than that product. -/
example : 5 * 5893 = 29464 + 1 := by norm_num

#eval encrypt 1234 -- @at enc1234

#eval decrypt (encrypt 1234) -- @at dec1234

#eval encrypt 177 -- @at enc177

#eval encrypt 177 % 59 -- @at enc177mod59

#eval decrypt (encrypt 177) -- @at dec177

#eval decrypt (encrypt 30031) -- @at decN

#guard (List.range 2000).all (fun m => decrypt (encrypt m) == m)

end ToyRsa
