---
id: 09-06-st
tier: read-state
minutes: 8
lesson: 09-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two axiom lists

An axiom list (lesson 03-03) says which axioms a declaration rests on, `sorryAx` included. Lesson 09-04, in the paragraph on axiom lists after `findFrom_sound`, explains the names you will see most and where they come from: `propext`, `Classical.choice` and `Quot.sound` are Lean's standard axioms and harmless, and some library code, `String.toNat?` for example, brings `Classical.choice` with it. What a list can warn you about is `sorryAx`, or an axiom someone declared. This item asks what such a list can tell you about a program. The file is `sortlines` once more, with `insertionSort_sorted` left as a GAP, so its proof is still `sorry`.

1. Run, from the repository root:

   ```sh
   ./prove axioms chapters/09-recursion-and-specs/exercises/06-st-two-axiom-lists/ShellAxioms.lean
   ```

   Read the list of every declaration: the theorems, the definitions, and `main`.
2. Answer questions 1 and 2 in `ANSWERS.toml` in the same folder.
3. Prove `insertionSort_sorted` in `ShellAxioms.lean`, run `./prove axioms` again, and answer question 3.
4. In `chapters/09-recursion-and-specs/NOTES.md` (written by `./prove notes 09`), under 09-06, write two or three sentences: what the list of `sortNumbers_sorted` tells you, what the list of `main` tells you, and what neither of them tells you about the program you run.

Done when: `./prove check 09-06-st` prints "goal met: pass".
