---
id: 11-05-st
tier: read-state
minutes: 8
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The bad state

An airport shuttle leaves for the first time at minute 2, then every 5 minutes: `departure n` is the minute of departure number `n`, counting from 0. A teammate claims that it never leaves at minute 10, and tries a proof by induction in `chapters/11-stuck/demos/ShuttleStuck.lean`. It stops at `omega` in the step. Print the proof states:

```sh
./prove goals chapters/11-stuck/demos/ShuttleStuck.lean
```

Or put the cursor on the `omega` line in the editor and read the Infoview. `omega` reports "No usable constraints found" and suggests unfolding definitions. Unfolding is not the problem here: read the stuck goal yourself, as lesson 11-05 read the tracker's.

Write four answers in `ANSWERS.toml`. The checker compares each answer with the protected one, ignoring extra spaces; case counts.

1. `bad_value`: the hypothesis `ih` allows some values of `departure k` that break the stuck goal. There is exactly one. Write it as a number.
2. `reached`: does any departure happen at that minute? Write `yes` or `no`, in lowercase.
3. `kind`: which kind of stuck is this, from lesson 11-01? Write one letter: `a` (a bug in the code), `b` (a false statement), `c` (what the proof carries, an induction hypothesis or invariant, is too weak) or `d` (a missing lemma).
4. `repair`: which statement, proved first, makes the induction go through and gives the claim in one more step? Write the capital letter of your choice.

The choices for question 4:

- A: `departure n = 5 * n + 2`
- B: `departure n ≠ 10 ∧ departure n ≠ 5` (rule out the value from question 1 as well)
- C: `2 ≤ departure n`

Repo path: `chapters/11-stuck/exercises/05-st-the-bad-state/ANSWERS.toml`

Done when: `./prove check 11-05-st` prints "goal met".
