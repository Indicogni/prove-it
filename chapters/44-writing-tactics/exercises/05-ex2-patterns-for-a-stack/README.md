---
id: 44-05-ex2
tier: core
minutes: 8
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Patterns for a stack

A stack is kept as a list: `push` puts an item on top, `pop` removes the top item, `size` counts the items. Two lemmas are proved for you: `size_push` (a push adds one item) and `pop_push` (a pop undoes a push). `grind` does not use either of them on its own, so the four stack facts below them fail with `grind`.

1. Fill the four proof GAPs with `grind` and run `./prove check 44-05-ex2`. Read what `grind` reports for one of them: which facts did it have, and which lemma did it never use?
2. In the `helpers` region, write one `grind_pattern` line for each lemma: the lemma's name, `=>`, and the term whose appearance should make `grind` use the lemma.
3. Run the check again. If a pattern is refused, read which variables it leaves undetermined.

The course's hidden checks call `grind` on stack facts the file does not state, so your patterns must fire on any stack built with `push` and `pop`, not only on these four goals. Proving the four facts another way does not get past them.

The file is `chapters/44-writing-tactics/exercises/05-ex2-patterns-for-a-stack/StackPatterns.lean`.

Done when: `./prove check 44-05-ex2` prints "goal met: pass".
