-- SPDX-License-Identifier: MIT
/-!
# MyProofs
Your first file of your own. Replace the example with a claim you care about, keep one namespace
per file named like the file, and check it with `./prove check my-proofs/MyProofs.lean`.
-/
namespace MyProofs

/-- An example to replace: doubling a number. -/
def double (n : Nat) : Nat := n + n

#guard double 21 == 42

theorem double_21 : double 21 = 42 := by decide

end MyProofs
