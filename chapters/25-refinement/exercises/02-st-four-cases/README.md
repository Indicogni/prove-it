---
id: 25-02-st
tier: read-state
minutes: 6
lesson: 25-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Four cases

`wrapAdd_inj` says that two offsets below the capacity which land on the same slot are the same offset. Its proof in `chapters/25-refinement/examples/WrapAddProofs.lean` unfolds `wrapAdd` in `h`, splits both comparisons in one line (anchor `i2`), and closes each case with `omega` (anchors `i3` to `i6`). Read the proof state at each anchor. Lesson 25-02's IN YOUR EDITOR section shows the state right after `i2`, all four cases at once. In the editor, put the cursor at the end of the `i2` line, then on each `omega` line. In the terminal, find the line of each `omega` with

```sh
grep -n '@at i[3-6]' chapters/25-refinement/examples/WrapAddProofs.lean
```

and print the state there, one case per line:

```sh
./prove goals chapters/25-refinement/examples/WrapAddProofs.lean:<line>
```

Each case is named after the two branches it took: `isTrue` when the comparison `i + … < cap` held, `isFalse` when it did not. The first word is the branch of `a`'s side of `h`, the second the branch of `b`'s side.

Answer four questions in `ANSWERS.toml`, in this folder:

1. `goals_after_split`: how many goals are open right after the step at `i2`? Write a number.
2. `bound_in_mixed_case`: in the case `isTrue.isFalse`, `omega` needs one of `ha` and `hb` besides `h` and the two comparisons. Which one? Give its name.
3. `no_bound_case`: name one case in which `omega` needs neither `ha` nor `hb`.
4. `mixed_case_happens`: in the case `isTrue.isFalse`, can every hypothesis hold at once, for some numbers `cap`, `i`, `a` and `b`? Answer `yes` or `no`.

File: `chapters/25-refinement/exercises/02-st-four-cases/ANSWERS.toml`

Done when: `./prove check 25-02-st` prints "goal met".
