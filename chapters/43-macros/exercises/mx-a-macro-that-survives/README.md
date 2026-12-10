---
id: 43-mx
tier: mixed
minutes: 15
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A macro that survives a library change

A tactic macro is a proof script with a name. Whatever its body depends on, every proof that uses it depends on too. Lesson 42-01 showed what a bare `simp` depends on: the set of lemmas tagged `@[simp]`, which a library may change in its next version without changing a single statement. A macro whose body calls a bare `simp` carries that dependency into every proof that calls it, where nobody sees it.

1. Write the tactic `len_close` in region `s1` of the file below. It proves facts about the lengths of lists built with `++` (append) and `::` (put one value in front): it rewrites each length into lengths of smaller lists and then finishes with linear arithmetic. Its body must name every lemma it rewrites with. Find the names with `simp?` on the theorems (lesson 42-01): it prints the lemmas `simp` used, and the ones you need are about `List.length`. Write them out; the item refuses `simp`, `simp?`, `simp_all` and `grind` anywhere in your regions, inside your quotation too, because each of them depends on a tagged set of lemmas.
2. Prove `append_cons_length`, `three_lists` and `pad_length`, each with your tactic alone.
3. Run the check. The course's hidden checks run `len_close` on length facts you have not seen. One of them is short enough that the rewriting step proves it on its own, before the arithmetic step runs: make sure your tactic does not fail when there is nothing left to do (lesson 10-04).

Macros run while Lean reads a file: the tactic you write runs each time your file is checked.

File: `chapters/43-macros/exercises/mx-a-macro-that-survives/LenClose.lean`

Done when: `./prove check 43-mx` prints "goal met: pass".
