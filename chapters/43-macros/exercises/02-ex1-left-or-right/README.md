---
id: 43-02-ex1
tier: warm-up
minutes: 5
lesson: 43-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Left or right

`monus a b` is subtraction on `Nat` that stops at 0: `monus 3 5` is 0. The file supplies it as a named function. Give it an operator, then prove one fact about it.

1. In the command gap `s1`, declare the operator `-.` (read "monus", typed as the two characters `-` and `.`) for `monus`. It groups a chain to the left, as `-` does, and sits at the level of `-`, which {{lesson 43-02}} gives. Do not make it `local`: the course's hidden checks come after your namespace ends. They play the teammates who write statements with your operator, such as `chain_groups_left : 10 -. 4 -. 3 = 3`, a chain of two monuses, and others with a monus next to `+` and `*`. Each of those statements is true for one grouping only.
2. In the proof gap `g1`, prove `monus_self`: a number minus itself is 0. The locked statement writes `monus n n` by name, and the statement lock compares it, outside your file, with the course's text; your operator is for the statements other people write.

Your declaration runs while Lean reads the file, during your check too.

The file is `chapters/43-macros/exercises/02-ex1-left-or-right/Monus.lean`.

Done when: `./prove check 43-02-ex1` prints "goal met: pass".
