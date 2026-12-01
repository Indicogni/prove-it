---
id: CP2-st2
tier: read-state
minutes: 10
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 2: the witness picked too soon

Every natural number leaves remainder 0, 1 or 2 when you divide it by 3. Written without `%`, as three equations: for every `n` there is a `k` with `n = 3 * k`, or `n = 3 * k + 1`, or `n = 3 * k + 2`. A teammate proved it by induction on `n`. The base case closes. In the step case, `omega` fails on the last line, and the teammate concluded that `omega` "is not strong enough for existentials".

Read the attempt, `attempt/ThreeAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon/attempt/ThreeAttempt.lean
```

Add `:` and a line number to see the hypotheses and the goal before and after one step. For each step of the `succ` case, ask: is the goal still true in every case that the hypotheses allow? A goal can become false before the tactic that reports it.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `unprovable_at`: the line number of the tactic after which the goal could no longer be proved, as the editor and `./prove goals` number the lines (digits only).
   - `bad_remainder`: for which remainder of `m` on division by 3 is that goal false? Write `0`, `1` or `2`.
   - `witness`: in that case, the witness that works for `m + 1` is `k` plus a number. Write that number.
2. Prove `three_cases` in `ThreeFix.lean`. The statement is locked; the moves are yours, except that `/` and `%` are refused in this proof: the point is to choose a witness in each case, not to compute one. Until the checkpoint's own tactic policy lands, the course grades this proof at lesson 12-06 on the Essentials list, which refuses `split`, `grind`, `simpa` and `fun_induction` even if your path taught them; a refusal of one of those four is the course's limit, not a mistake of yours (`DECISIONS/open-CP2-requests.md` §2).

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work today.** No part of this task can be graded yet: `./prove check --checkpoint 2` is not built, and `./prove check` refuses a file inside this folder. Until it lands, check the proof on a copy (`cp checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon/ThreeFix.lean my-proofs/` then `./prove check my-proofs/ThreeFix.lean`, copying again after every edit). Its "goal met" says only that the copy has no `sorry` and uses the standard axioms; it does not check that the statement is unchanged, that `/` and `%` are absent or that the tactics are within the policy, so it is not a pass. For the answers, commit your work, then compare `ANSWERS.toml` with `solutions/checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon/ANSWERS.toml`; `EXPLAIN.md` beside it explains each answer and names the lessons to revisit.

Done when: the checkpoint check (`./prove check --checkpoint 2`, once it lands) prints "goal met" for this task's two files, `ThreeFix.lean` and `ANSWERS.toml`.
