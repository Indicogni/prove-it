---
id: 12-05-ex1
tier: warm-up
minutes: 5
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Climb the ladder

The starter is a teammate's file. `zeroSort` returns as many zeros as its input has elements. The helper `zeroSort_length` says it keeps the length; its proof is `sorry`. The supplied theorem `zeroSort_append_length` uses the helper on two lists joined with `++`, and its own proof contains no `sorry`. Both statements are locked: the check compares each one with the statement the course agreed.

1. Run `./prove check 12-05-ex1`, then `./prove axioms chapters/12-honest-statements/exercises/05-ex1-climb-the-ladder/ZeroSortLength.lean`. Count the warnings in the first output. In the second, read the line of each theorem: which ones rest on `sorryAx`?
2. Prove the helper in GAP `g1`: replace `zeroSort` by its body, then let a tactic you know settle the length of a list of copies. Run both commands again and compare the two axiom lines with step 1.
3. Climb one rung more. Inside `g1`, change the helper's statement: add ` + 0` at the end, so that its right side reads `xs.length + 0`. The statement means the same thing, the proof still works, and the supplied theorem still builds. Run `./prove check 12-05-ex1` and read the line that names the statement lock: what did it compare, and why does it object? Then remove the ` + 0` again.

File: `chapters/12-honest-statements/exercises/05-ex1-climb-the-ladder/ZeroSortLength.lean`

Done when: `./prove check 12-05-ex1` prints "goal met: pass".
