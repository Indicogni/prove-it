---
id: 32-02-st
tier: read-state
minutes: 6
lesson: 32-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What tauto saw

A teammate states a rule of the share policy as an equation of sets: the owners and editors, minus the suspended users, are the owners who are not suspended together with the editors who are not suspended. They open the equation with one tactic and hand the rest to `tauto`, which fails. Read the attempt, `math/chapters/32-sets-and-functions/demos/TautoAfterExt.lean`.

Open it in the editor and put the cursor at the end of the `ext u` line, then at the end of the `tauto` line. Read the goal `tauto` was given, as the error prints it. From the terminal, `./prove goals <file>:<line>`, with the line number your editor shows, prints the goal before and after the step on that line.

1. In `ANSWERS.toml`, next to this README, answer the two questions: the tactic line after which the goal is no longer an equation of sets (copy the tactic), and the full name of the membership lemma that turns membership in a difference `\` into connectives.
2. Prove `active_editors` in `ActiveEditors.lean`. The statement is locked; `tauto` may finish the proof once it can see the connectives. `simp only [...]` with the membership lemmas you name is allowed; plain `simp` is not. `aesop`, `simp` and the search tactics are turned off.

Repo path: `math/chapters/32-sets-and-functions/exercises/02-st-what-tauto-saw/`

Done when: `./prove check 32-02-st` prints "goal met: pass".
