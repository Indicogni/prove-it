<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 22: model answer

**The flaw.** The teammate's theorem is about the wrong program. Its statement says
`Triple (fun s => s.spent ≤ s.budget) spendLoopV1 (fun s => s.spent ≤ s.budget)`: last week's
loop, the one the PR keeps only for the rollback flag. The proof is correct, and the kernel checks
it; it proves a fact about `spendLoopV1`, and nothing about `spendLoop`, the loop the PR ships.

**How the check shows it.** The acceptance run `spend_witness` applies the theorem to a run of
the new loop: 1200, 800 and 250 cents against a budget of 1500, ending with 1450 spent and all
three charges looked at. Because the theorem is about `spendLoopV1`, Lean asks `decide` whether
that run is a run of `spendLoopV1`, and the proposition it reports false names `spendLoopV1`. It
is false because the old loop stops at the 800 with 1200 spent; the new one skips the 800 and
takes the 250.

**Why the fuel explanation is wrong.** When the budget runs out, `exec` returns `none`
(lesson 22-01). The proposition Lean reports false compares `exec 100 spendLoopV1 …` with a final
state; `spendLoopV1` finishes this batch within a budget of 100, in a different state. More fuel gives
the same final state (`exec_mono`, `demos/TinyLang.lean`), and the same failure.

**Why the old proof does not carry over.** The step of the old loop is one assignment, guarded
by a condition that already says the charge fits, so after `simp only [wp]` the goal is linear
arithmetic and `omega` closes it. The step of the new loop has a branch: `wp` of an `ite` is an
`if … then … else …`, and `omega` does not split it. Change only the header to `spendLoop`, and
the step fails with `omega`.

**The fix.** The statement about `spendLoop`, the same invariant, and one `split` in the step:

```lean
theorem spend_within_budget :
    Triple (fun s => s.spent ≤ s.budget) spendLoop (fun s => s.spent ≤ s.budget) := by
  apply loop_rule _ (fun s => s.spent ≤ s.budget) _
  · intro s h
    exact h
  · intro s hinv _
    simp only [wp]
    split
    · next hfit =>
      simpa using hfit
    · next _ =>
      exact hinv
  · intro s hinv _
    exact hinv
```

In the branch that adds the charge, the condition says the new `spent` fits; in the branch that
skips it, `spent` does not change. The loop condition is not needed in the step, and the failed
loop condition is not needed at the exit: the invariant is the postcondition. A hidden check
applies the fixed theorem as the ticket's contract, so a statement with another precondition or
postcondition fails there.

**The review comment (three sentences).**

> `spend_within_budget` is about `spendLoopV1`, so the PR proves last week's loop safe and says
> nothing about `spendLoop`, the loop it ships; the acceptance run fails because it applies the
> theorem to a run of the new loop, not because of fuel. The proof built because a proof about the
> wrong function is still a correct proof, and a file is checked against its own statements. When
> a refactor keeps the old definition, restate the theorem about the code that ships (here the
> step needs a `split` on the new branch), and read a failing acceptance run before raising its
> budget.

**Why the PR description did not help.** "The safety property did not change, and the proof
carried over" is true of `spendLoopV1`. "a budget of 100 is too small" explains a red check
without reading it: the reported proposition names the old loop and a final state, not `none`.
Only the statement says which program the theorem is about.
