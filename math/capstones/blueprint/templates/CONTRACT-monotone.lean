-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Defs
import Mathlib.Tactic.Linarith
/-!
# CONTRACT (template), option (b)
Your contract: the definition and the statements you would hand to a teammate or a coding agent,
with `sorry` in place of every proof. Whoever fills it in may write any proof they like, so
everything you want from them must be in a statement, or in a line of this header.

How to use this template:
1. Copy it next to your other documents, for example to `math/my-proofs/capstone/CONTRACT.lean`.
2. Keep the definition of `TendsTo` and the two result statements exactly as they are: they are
   the brief's, and the agent's reply in `impl/agent-handoff-monotone/` answers them.
3. Decide whether your blueprint's nodes belong in the contract. If they do, add each node's
   statement, as you wrote it in your graded file, with `sorry` as its proof. `MEMO.md` asks you
   why you decided as you did.
4. Check that it elaborates: in the output of `./prove axioms <your copy>`, every theorem's
   axioms include `sorryAx` (beside standard axioms such as `propext`), and no other theorem
   appears.
5. Hand it off: `./prove ai-check math/capstones/blueprint/impl/agent-handoff-monotone/BoundedMonotone.lean --against <your copy>`.
-/
namespace BlueprintContract

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-! ## Your blueprint's nodes (optional): one statement each, proof `sorry` -/

/-! ## The result, in two forms -/

/-- A sequence that never goes down and is bounded above tends to the least upper bound of its
terms. -/
theorem tendsTo_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    TendsTo a (sSup (Set.range a)) := sorry

/-- The same result in Mathlib's language. -/
theorem tendsto_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    Filter.Tendsto a Filter.atTop (nhds (sSup (Set.range a))) := sorry

end BlueprintContract
