---
id: rep-11
tier: rep
minutes: 10
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=rep-NN in the title is the rep\'s ID, not a count -->
# rep-11: find the library lemma

**The skill.** Most small facts are already in the library, under a name you can guess (lesson 11-03). The ladder: guess from the naming convention (the operation, then what is said about it: `List.length_replicate`, `List.reverse_reverse`, `Nat.min_le_right`); check the guess with `#check` in your editor; if the guess fails, ask `exact?` and read the name it prints. Then write the name in your proof and delete the search. On paper, this is citing a known result by name instead of proving it again.

**The task.** `BufferFacts.lean` has three theorems, each closed by one library lemma. Write each proof as a term, with no `by` (the grader checks that), and leave no search tactic in the file: `exact?`, `apply?`, `rw?` and `simp?` are refused there, and so are `simp`, `omega`, `decide` and `grind`. A lemma whose arguments Lean can infer may need none; if `#check` shows them in braces `{}`, they are implicit.

File: `drills/reps/11-find-the-library-lemma/BufferFacts.lean`

Done when: `./prove check rep-11` prints "goal met: pass".
