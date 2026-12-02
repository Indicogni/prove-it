<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The goals described below were read with `./prove goals` on attempt/RetryAttempt.lean (2026-12-02). They are described in prose (AUTHORING §3.2), and become generated facts once `dev facts` covers checkpoint attempts (DECISIONS/open-CP2-requests.md §5). -->
# States task 1: what the states show

**When a goal became false.** Before line 144 the only goal is the triple, and the triple is true (the fix proves it). Line 144, `apply loop_rule _ (fun s => s.tries ≤ s.limit ∧ s.waited ≤ 250 * s.tries) _`, replaces it by the three obligations for that invariant, and one of them is false already: the finish. It asks that every state meeting the invariant, with `tries < limit` failed, has `tries = limit` and `waited = 250 * limit`. Take `tries = 1`, `limit = 1`, `waited = 0`: the invariant holds (1 ≤ 1, and 0 ≤ 250), the condition fails, and `waited = 250` is false. No tactic can prove a false goal, so the proof was lost at line 144, the choice of invariant; the `omega` on the finish line only reports it. Its report, `250*a - b ≥ 1` with `a` the attempts and `b` the time slept, says exactly this: less sleep than 250 ms per attempt. So `false_after` is 144. The start and the step are true for this invariant, which is why two of the three closed and the teammate thought the claim might be wrong.

**What the invariant leaves out.** Can a run reach `tries = 1` with `waited = 0`? No: a run starts with both at 0 and adds 1 and 250 together, so `waited` is always exactly `250 * tries`. The teammate's invariant keeps one side of that equation, `waited ≤ 250 * tries`, a bound that sounds like the promise of a timeout. The finish needs the other side, `250 * s.tries ≤ s.waited` (or the equation itself). That is `missing`. With it, the finish closes: the failed condition and `tries ≤ limit` give `tries = limit`, and the two sides of the wait give `waited = 250 * limit`. The fix uses

```lean
apply loop_rule _ (fun s => s.tries ≤ s.limit ∧ s.waited = 250 * s.tries) _
```

and each of the three obligations closes with `omega`, after `simp only [wp]` in the step.

**Which reason.** The claim is true and the code does what it should; the proof carried too little through the loop. That is reason (c), what the proof carries is too weak (lesson 11-01), as against states task 2, where the statement itself was false. A failed `omega` on a loop's finish tells you that the invariant and the failed condition do not give the postcondition. It does not tell you whether the claim is false; to find out, ask whether a real run can reach the state in `omega`'s report.

**The pattern.** Lesson 22-03's upload invariant failed at the exit because it left out a bound on its counter, `offset ≤ size`. This invariant has the bound and still fails at the exit: a postcondition that pins a second field needs the invariant to pin that field as tightly, and an inequality in the invariant gives an inequality at the exit, never an equation. An invariant that every run keeps is not enough; it must also be strong enough that, with the failed condition, it gives the postcondition. Lessons: 22-03 (the three obligations, the condition is not the invariant), 22-02 (`wp` of an assignment), 11-01 (the four reasons).
