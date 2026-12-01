---
id: 10-05-ex1
tier: warm-up
minutes: 5
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Simp, then finish

Two claims about a retry schedule: the length of its log, and its total wait.

1. `length_append_nil_eq`: the hypothesis `h` counts the log with nothing appended, and the goal counts the log itself. They say the same thing in different words. Close the goal in one line that simplifies both `h` and the goal, then closes the goal with `h` (lesson 10-05).
2. `wait_two_more_le`: a schedule gets two more delays in front, and `totalWait` adds up its delays. The first line here is not the last, so by the lesson's rule it is a `simp only` that names what it rewrites with: here the definition `totalWait`. Before you run anything, write in `chapters/10-automation/NOTES.md`, at the end of the section "10-05", the goal you expect `simp only [totalWait]` to leave. Then write that line, put the cursor at the end of it, and compare the Infoview with your prediction. Finish the proof with the decider whose territory is what is left. The check refuses a bare `simp` in this item.
3. The two witnesses at the bottom of the file are supplied. Each applies one theorem to concrete values, so the check knows that the hypotheses can hold.

File: `chapters/10-automation/exercises/05-ex1-simp-then-finish/SimpThenFinish.lean`

Done when: `./prove check 10-05-ex1` prints "goal met: pass".
