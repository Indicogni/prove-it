---
id: 26-03-st
tier: read-state
minutes: 18
lesson: 26-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the CTI

A teammate tried to prove "at most one holder" for the lock service of `26-03-ex2` by induction on `Reachable`, with the safety property as the claim. One case fails. Read the attempt, `chapters/26-state-machines/demos/LockNotInductive.lean`:

```sh
./prove check chapters/26-state-machines/demos/LockNotInductive.lean
./prove goals chapters/26-state-machines/demos/LockNotInductive.lean:<line>
```

The first command names the line of the `omega` that fails; give the second the line number of the `show` line just before it, and it prints the goals before and after that line. Or open the file in the editor, find the `omega` that Lean underlines, and put the cursor on the `show` line before it.

Write four answers in `ANSWERS.toml`, next to this README. The checker compares each answer with a protected one, ignoring extra spaces.

- `rule`: the rule whose case fails. Write its name, for example `ask`.
- `holders`: how many holders does every state that breaks that case have? Write a number.
- `fewest_grants`: what is the fewest grants on the network such a state can have? Write a number.
- `reachable`: can a run reach a state with those two counts? Write `yes` or `no`.

Then, in `NameTheCti.lean`, prove `cti_steps_out`: some state satisfies the claim and one `enter` takes it out of the claim. You choose the state.

## Part 2: a half that depends on the mode

Below `cti_steps_out`, the same file models a job runner that runs at most one job at a time. It is `active` or `paused`. A job starts only while the runner is active and a run token is left; finishing gives the token back. The runner pauses only when no job runs, and resumes at any time. While it is paused, the operator may reset the token pool to one token.

The invariant `RunnerInv` has two halves. The first is supplied: tokens plus running jobs is at most one. It is not inductive by itself: one rule breaks it from a state no run reaches. You write the second half, as `CutoverInv` in lesson 26-03 does, as an implication on the mode.

1. GAP `s2`: define `PausedIdle r`, what the paused mode says about the running jobs. Use the fields of `Runner`, the constructors of `Mode`, numbers, `=`, `≤` and the connectives.
2. GAP `g2`, `runner_inv_start`: the runner starts inside the invariant.
3. GAP `g3`, `runner_inv_step`: every step from any state inside the invariant stays inside. For each rule, decide which half it puts at stake, and whether a guard, a false premise or arithmetic settles it.
4. GAPs `g4` and `g5`: `holds_active` and `kills_paused` pin your half for every `n`. A half that leaves out the mode fails one of them.

`runner_inv_step_witness` is supplied and must keep passing.

Repo path: `chapters/26-state-machines/exercises/03-st-name-the-cti/`

Done when: `./prove check 26-03-st` prints "goal met: pass".
