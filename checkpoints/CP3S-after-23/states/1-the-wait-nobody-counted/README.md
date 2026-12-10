---
id: CP3S-st1
tier: read-state
minutes: 25
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 1: the wait nobody counted

An HTTP client library retries a failed request a fixed number of times, and sleeps a fixed backoff of 250 ms before each attempt. `retryAll` is the retry loop in the tiny language of chapter 22, for a request that fails every time, with the request itself left out: `tries` is the number of attempts made, `limit` the number allowed, `waited` the milliseconds slept so far. Each pass adds 1 to `tries` and 250 to `waited`, while `tries < limit`.

**Terms used here.** An *HTTP client library* is code a program calls to send requests to a server over the web and read the replies; a request can fail, and the library can try it again. A *backoff* is a wait the client chooses before it tries again, so that a server in trouble gets time to recover. `ms` is milliseconds.

The library's documentation promises callers a bound they can plan around. The teammate's claim: started with no attempt made and nothing slept, a call that gives up has made every attempt allowed and has slept exactly 250 ms for each, `tries = limit` and `waited = 250 * limit`. They applied the loop rule with the invariant "the attempts stay within the limit, and the wait stays within 250 ms per attempt", `s.tries ≤ s.limit ∧ s.waited ≤ 250 * s.tries`. Two of the three obligations closed. On the third, `omega` refused, and the teammate now wonders whether the claim is false.

Read the attempt, `attempt/RetryAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP3S-after-23/states/1-the-wait-nobody-counted/attempt/RetryAttempt.lean
```

That prints the list of steps, the copied language of chapter 22 first, so the proof of `retryAll_waits` comes last. To see the hypotheses and the goals before and after one step, add `:` and its line number to the path. In the editor, put the cursor at the end of each line of `retryAll_waits` in turn instead. Recall from lesson 22-03 what each obligation asks: `start` (the precondition gives the invariant), `step` (a pass keeps it while the condition holds) and `finish` (the invariant and the failed condition give the postcondition).

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `false_after`: the line number of the tactic after which one of the open goals was already false, as the editor and `./prove goals` number the lines (digits only). A goal is false when some state meets its hypotheses and not its conclusion; the tactic that fails on it is not always the step that made it false.
   - `missing`: the fact about the state that every real run of `retryAll` keeps and the teammate's invariant leaves out, one comparison between two fields of `s`. `omega`'s report gives a state that meets the invariant and the failed condition; ask whether a run can reach it.
   - `reason`: which of the four reasons a proof is stuck (lesson 11-01) it is: (a) a bug in the code, (b) a false statement, (c) what the proof carries is too weak, (d) a missing lemma. Write the letter.
2. Prove `retryAll_waits` in `RetryFix.lean`. The statement is locked; the invariant is yours. The witness under it, a call allowed 3 attempts, is supplied.
3. The library's next release doubles the backoff: 250 ms before the first attempt, 500 ms before the second, 1000 ms before the third. That release ships as Lean code, `backoffWait` in `RetryFix.lean`: a `for` loop over the attempt numbers `List.range limit`, which is the list `[0, 1, …, limit - 1]`. Prove `backoffWait_total`, that a call that gives up after `limit` attempts has slept `250 * 2 ^ limit` less 250 ms (`^` is read "to the power"). The statement is locked; put any lemma you state on the way in the `helpers` region above `retryAll_waits`.

The task covers lessons 22-02, 22-03, 11-01 and 20-05. No hints for this part: the lessons are open, `HINTS.md` is not. Library search is allowed in this task, as in lesson 11-03: your proofs may name any library fact you find with `exact?`, `#check` or the documentation, not only the facts the lessons introduced. You can do the three steps in any order; until `RetryFix.lean` has both its proofs, the check reports that file in its starter state.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP3S-after-23/states/1-the-wait-nobody-counted` (or `./prove check CP3S-st1`). It grades `RetryFix.lean` (no `sorry`, the standard axioms, the two statements unchanged, the witness proved, the tactics within the CP3-S policy) and compares `ANSWERS.toml` with the protected answers; a wrong answer names the lesson to revisit and where to look, never the answer. After a pass, `solutions/checkpoints/CP3S-after-23/states/1-the-wait-nobody-counted/EXPLAIN.md` explains each answer.

The triple says nothing about the request, about whether the loop stops (lesson 22-03), about a request that succeeds before the last attempt, or about a backoff that grows from one attempt to the next. `backoffWait_total` covers the growing backoff, for the Lean loop only: it says nothing about the tiny-language model, about a request that succeeds early, or about a cap on the backoff, which a client in production usually has.

Done when: the checkpoint check (`./prove check --checkpoint 3S`, or the one-task command above) prints "goal met" for this task's two files, `RetryFix.lean` and `ANSWERS.toml`.
