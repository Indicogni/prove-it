-- SPDX-License-Identifier: MIT
import Mathlib.Tactic.Ring
/-!
# MyProofs
Your first file of your own, with Mathlib. Replace the example with a result you care about, keep
one namespace per file named like the file, and check it with
`./prove check math/my-proofs/MyProofs.lean`.
-/
namespace MyProofs

/-- An example to replace: the square of a sum. -/
theorem sq_add (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

end MyProofs
