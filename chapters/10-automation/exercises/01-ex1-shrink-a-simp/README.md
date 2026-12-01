---
id: 10-01-ex1
tier: warm-up
minutes: 5
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Shrink a simp

A retry schedule is a list of delays, and `totalWait` adds them up. Close each GAP with one `simp only` call that you get from `simp?` and then shrink.

1. In `totalWait_pair`, replace `sorry` by `simp? [totalWait]` and read the suggestion in the Infoview (the brackets let `simp` unfold `totalWait`).
2. Paste the suggestion in place of `simp?`. If Lean warns that an argument is unused, or the course has not introduced a lemma in it, delete that lemma. Keep the smallest list that still closes the goal.
3. Do the same for `totalWait_zero_cons`. Its suggestion needs a different arithmetic lemma; read it, do not copy the first answer.

A bare `simp`, `simp?` and `simp_all` are turned off here: the exercise is to end with a call you can read. The check asks for one `simp only` call in each theorem; `rfl` or a chain of `rw` steps also prove these goals, and the check refuses them because they skip the skill. The check cannot tell whether your list is the smallest one: Lean's warning about an unused argument, and your own reading, decide that.

Working only in the terminal? `./prove check` refuses `simp?` and does not print its suggestion. The suggestion is in the raw log, the file named on the last line of the check's output (`raw log: …`): search it for `Try this`.

Repo path: `chapters/10-automation/exercises/01-ex1-shrink-a-simp/ShrinkSimp.lean`

Done when: `./prove check 10-01-ex1` prints "goal met: pass".
