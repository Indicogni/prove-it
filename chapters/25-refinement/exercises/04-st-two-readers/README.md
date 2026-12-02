---
id: 25-04-st
tier: read-state
minutes: 6
lesson: 25-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two readers

`chapters/25-refinement/demos/ShortPackets.lean` holds the checksum spec with the teammate's fast version attached by `@[implemented_by]`, as in lesson 25-04, and asks about two short packets the lesson never tried: `[5]`, one byte, and `[]`, no bytes. Open the file in the editor and put the cursor on the theorems, the two `#eval` lines and the `#print axioms` line, or read the outputs pinned in the `/-- … -/` comments above each `#guard_msgs`. To see the file's verdict in the terminal, run

```sh
./prove check chapters/25-refinement/demos/ShortPackets.lean
```

Answer five questions in `ANSWERS.toml`, in this folder:

1. `theorem_says`: the proved theorem `checksum_5` says `checksum [5]` equals which number?
2. `eval_prints`: what does `#eval checksum [5]` print?
3. `empty_prints`: what does `#eval checksum []` print?
4. `empty_agrees`: on `[]`, does the program print the value the proved theorem `checksum_empty` gives? Write `yes` or `no`.
5. `axioms`: which axioms does `#print axioms checksum_5` list? Write `none` if it lists none.

File: `chapters/25-refinement/exercises/04-st-two-readers/ANSWERS.toml`

Done when: `./prove check 25-04-st` prints "goal met".
