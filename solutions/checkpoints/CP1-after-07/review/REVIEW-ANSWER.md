<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1 review: model answer

**The flaw.** The main proof rests on `quota_step`, and `quota_step` is false. At window 0 it
says `quota 0 = quota (0 - 1) + 3`. Subtraction on `Nat` stops at 0 (07-05), so `0 - 1` is 0 and
the claim is `4 = 7`. The `sorry` in the helper is what lets a false statement into the build: a
`sorry` proves anything, true or false (03-03). The theorem `seven_after_first` is true, but this
proof of it is not a proof.

**How the tools show it.** `./prove axioms` lists `sorryAx` for the helper, for the theorem and
for the witness, so "the build is green" only means the file elaborates (03-03). The second
warning is the linter's note that `hw` is never used. Without `hw` the statement says
`7 ≤ quota w` for every window, and at window 0 the quota is 4. A correct proof of this statement
cannot avoid `hw`; a proof that avoids it is resting on something false. Evaluating both sides of
`quota_step` at window 0 gives 4 and 7 (`#eval (quota 0, quota (0 - 1) + 3)` in a scratch file
prints the pair). Trying to prove the helper with `unfold quota` and `omega` fails.

**The fix.** Drop the helper and prove the theorem from the definition and `hw`:

```lean
theorem seven_after_first (w : Nat) (hw : ¬ w = 0) : 7 ≤ quota w := by
  unfold quota
  omega
```

`omega` reads `hw` from the context: with `w ≠ 0`, `3 * w + 4` is at least 7. Keeping a corrected
helper is also an honest fix in general, for example one that assumes `¬ w = 0`, or a helper
`7 ≤ quota w` under that hypothesis. At this checkpoint the check refuses both: a statement you
write cannot use `+`, `-`, `<` or `≤` yet (REVIEW.md says so), so dropping the helper is the fix
the check accepts today.

**The review comment (three sentences).**

> `quota_step` is false at window 0: `0 - 1` is 0 on `Nat`, so it claims `quota 0 = quota 0 + 3`,
> and the `sorry` you left in it lets that false step prove the theorem (`./prove axioms` lists
> `sorryAx` for the theorem and the witness). The other warning was the clue: the proof never
> used `hw`, but without `hw` the statement is false at window 0, so a proof that ignores it must
> be leaning on something false. Prove the theorem from `hw` directly (`unfold quota`, then
> `omega`), and treat "the definition read backwards" as a claim to test at its edge cases before
> it goes into a proof.

**Why the PR description did not help.** "Which is how the limiter is configured" describes the
recurrence for windows 1 and up; the helper states it for every window. "There is nothing to it"
and "the build is green" invite you to skip both warnings, the helper's `sorry` and the unused
`hw`, and the description never mentions either: the evidence was in the report, not in the
description.
