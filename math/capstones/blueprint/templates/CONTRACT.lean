-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Order.Preorder.Finite
/-!
# CONTRACT (template), option (a)
Your contract: the statements you would hand to a teammate or a coding agent, with `sorry` in
place of every proof. Whoever fills it in may write any proof they like, so everything you want
from them must be in a statement, or in a line of this header.

How to use this template:
1. Copy it next to your other documents, for example to `math/my-proofs/capstone/CONTRACT.lean`.
2. Keep the two result statements exactly as they are: they are the brief's, and the agent's
   reply in `impl/agent-handoff/` answers them.
3. Decide whether your blueprint's nodes belong in the contract. If they do, add each node's
   statement, as you wrote it in your graded file, with `sorry` as its proof. `MEMO.md` asks you
   why you decided as you did.
4. Check that it elaborates: in the output of `./prove axioms <your copy>`, every theorem's
   axioms include `sorryAx` (beside standard axioms such as `propext`), and no other theorem
   appears.
5. Hand it off: `./prove ai-check math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean --against <your copy>`.
-/
namespace BlueprintContract

/-! ## Your blueprint's nodes (optional): one statement each, proof `sorry` -/

/-! ## The result, in two forms -/

/-- Above every number `n` there is a prime that leaves remainder 3 after division by 4. -/
theorem exists_prime_mod_four_eq_three_gt (n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3 := sorry

/-- The set of primes that leave remainder 3 after division by 4 is infinite. -/
theorem infinite_setOfPred_prime_mod_four_eq_three : {p : ℕ | p.Prime ∧ p % 4 = 3}.Infinite := sorry

end BlueprintContract
