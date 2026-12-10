---
id: rep-16
tier: rep
minutes: 10
lesson: 23-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-16: bv_decide finds the bug

**The skill.** `bv_decide` turns a claim about fixed-width numbers into a SAT problem. When the claim is false, the solver's answer is a counterexample: the exact values that break it (lesson 23-02). That is a debugging tool before it is a proof tool. Its proofs of true claims carry an extra axiom that a graded file does not accept (lesson 23-03, the next lesson, says more), so the habit is: let `bv_decide` find the values, then pin them in a theorem that `decide` checks with the standard axioms. On paper: a counterexample found by search, then checked by hand.

**The task.** `SensorPercent.lean` defines `toPercent raw = raw * 100 / 4095` at 16 bits.

1. In a scratch file of your own (not this one: only the GAP is yours here), with `import Std.Tactic.BVDecide` at the top, copy `toPercent` and ask `bv_decide` about the claim "a larger reading never shows a smaller percentage":

   ```lean
   example : ∀ a b : UInt16, a ≤ b → b ≤ 4095 → toPercent a ≤ toPercent b := by
     unfold toPercent
     bv_decide
   ```

   Read the assignment it reports.
2. In GAP `g1`, prove `toPercent_not_monotone` with that pair: `exact ⟨a-value, b-value, by decide⟩`.
3. Before you check, compute `a * 100` for your pair by hand and say why the larger reading shows less.

Any pair that breaks the claim passes; the solver's pair is one of many. The grader checks the theorem, not how you found the pair: running `bv_decide` in the first step is the part of the rep you hold yourself to.

File: `drills/reps/16-bv-decide-finds-the-bug/SensorPercent.lean`

Done when: `./prove check rep-16` prints "goal met: pass".
