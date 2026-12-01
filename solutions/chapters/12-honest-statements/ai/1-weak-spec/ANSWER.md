<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-ai1 · Answer

**Verdict: flawed.** Tag: `spec-incomplete`. Revealed by: mutation (here, a kill you prove by hand).

The proof is correct; the statement is too weak for the request. The evidence:

- The file builds: `./prove check 12-ai1` prints "elaborated: no errors" on the starter, so the kernel accepted `sortScores_correct` and its two helper lemmas.
- Read as a sentence, `sortScores_correct` says: the output is sorted, every input value is somewhere in the output, and every output value is somewhere in the input. "Exactly the input's values" in the message means only that the two lists hold the same *set* of values. Nothing in the statement counts how often a value occurs, and nothing compares the lengths. Those are the second and third clauses of `SortsTo` (12-01).
- `drops_repeat` shows that `sortScores [2, 1, 2]` is `[1, 2]`: the repeated score is gone. `insertNoDup` skips a value that is already there, which the message calls a bonus.
- `claim_holds_on_sample` shows that the assistant's statement holds for that output, and `not_sortsTo` shows that `SortsTo [2, 1, 2]` fails for it. Together they are a kill: an output that is not the input sorted passes the statement. `sortScores` behaves like `dedupSort` from the sort family of 12-01, and the statement would accept `dedupSort` for the same reason.

The proofs: `drops_repeat` is `decide`; `claim_holds_on_sample` is `unfold Sorted`, then `decide` (or `exact sortScores_correct [2, 1, 2]`, which says the same thing); `not_sortsTo` is `unfold SortsTo Sorted`, then `decide`. Without the `unfold`, `decide` stops at "failed to synthesize `Decidable …`", because it cannot see inside a definition (12-01).

So the claim "proved correct" is true of the stated theorem and false of the request. A sort of scores that loses a repeated score loses a player's result. The fix is a stronger statement, `SortsTo xs (sortScores xs)` for every `xs`, and a sort that keeps repeats; the assistant's helper lemmas do not prove it, because it is false for this `sortScores`.
