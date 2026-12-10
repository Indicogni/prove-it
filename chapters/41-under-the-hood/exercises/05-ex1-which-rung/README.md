---
id: 41-05-ex1
tier: warm-up
minutes: 5
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which rung

The trust ladder of lesson 41-05 has six rungs, from the bottom up: `build` (no errors), `warnings`, `axioms` (`./prove axioms`, `#print axioms`), `statement-lock` and `replay` (both in `./prove check`), and `sandbox` (`./prove check --sandbox`, or CI). For each scenario below, write the **lowest** rung that shows the problem, or `none` if no rung does. Each problem is shown by the rung you name and by none below it.

1. `helper_sorry`: a helper's proof is `sorry`, and the main theorem, which has no warning of its own, uses the helper.
2. `declared_axiom`: a file declares `axiom fast_path : ∀ n : Nat, n * 0 = 0` and proves a theorem from it.
3. `easier_statement`: in an exercise, someone added a hypothesis to a locked theorem, which made it easier to prove, and proved it.
4. `kernel_skipped`: code in the file adds a theorem of `False` with the kernel check switched off, and a theorem `1 = 2` uses it.
5. `challenge_rewritten`: code that runs while the file is built overwrites the course's copy of the challenge with an easier statement.
6. `weak_statement`: the agreed statement says "the output is sorted" for a sort, and the proof is for a function that always returns the empty list.

Write each answer in `ANSWERS.toml`, next to this README, as one word from the list: `build`, `warnings`, `axioms`, `statement-lock`, `replay`, `sandbox`, `none`.

The file is `chapters/41-under-the-hood/exercises/05-ex1-which-rung/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 41-05-ex1` prints "goal met".
