---
id: 43-02-ex2
tier: core
minutes: 8
lesson: 43-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The test implication

Property tests join a condition and a check with an arrow read "implies". `implies a b` is that implication for Booleans: false only when `a` is true and `b` is false. Give it the operator test authors write, then prove the law that makes chains of conditions work.

1. In the command gap `s1`, declare the operator `==>` (read "implies", typed as the three characters `=`, `=`, `>`) for `implies`. The course's hidden checks play the test authors who will write with it, and they need two things. A chain `a ==> b ==> c` must mean "if `a`, then if `b`, then `c`"; one of them is `curry_with_operator : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c)`. And a condition built with `&&` or `||` must stay whole: `a && b ==> c` is `(a && b) ==> c`. Choose the associativity and the level that read every such line as intended, using the table of {{lesson 43-02}}, and justify both choices in EXPLAIN IT. Do not make it `local`: the hidden checks come after your namespace ends.
2. In the proof gap `g1`, prove `curry_law` for every value of `a`, `b` and `c`. The locked statement writes `implies` by name, and the statement lock compares it, outside your file, with the course's text; your operator is for the statements other people write.
3. Before you check, predict what the grader says if you declare `==>` left-associative. Then try it.

Your declaration runs while Lean reads the file, during your check too.

The file is `chapters/43-macros/exercises/02-ex2-the-test-implication/Implies.lean`. A math variant of the same skill is `43-02-ex2m`; do either.

Done when: `./prove check 43-02-ex2` prints "goal met: pass".
