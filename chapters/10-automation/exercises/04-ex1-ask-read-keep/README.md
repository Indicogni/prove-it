---
id: 10-04-ex1
tier: warm-up
minutes: 5
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Ask, read, keep

Two goals, one workflow. Each goal is about a small definition in the file: `totalWait`, the sum of a schedule's delays, and `waitMs`, the wait before one retry. For each, ask `try?` for calls that close the goal, read its list, and keep a proof you can read.

1. Open `AskReadKeep.lean` in your editor. In the GAP of `totalWait_two`, replace `sorry -- GAP` by `try?` and read the list in the Infoview.
2. Read each call on the list with the three questions of lesson 10-04: has the course taught everything in it, does it name what the proof uses, and can you say why it works? Set aside each call that fails one. A `grind only [..]` call in which the course has taught every word is an acceptable shrink; so is a `simp only [..]` line followed by a decider. Keep one, delete `try?`, and run `./prove check 10-04-ex1`. `try?` itself is turned off in this check: the proof you hand in is the one you chose.
3. Do the same for `waitMs_late`.

Before you ask, you may try `omega`, `decide` or a bare `grind` on each goal: each fails, and its report says why (lessons 10-02 and 10-03).

If the check refuses a call you pasted, read the refusal: it names the part of the call the course has not taught. The checker does not refuse the `=` modifier or a `grind =>` script; that part of the reading is yours.

Working only in the terminal? `./prove check` does not print the list of `try?`; it is in the raw log, the file named on the last line of the check's output (`raw log: …`): search it for `Try these`.

Repo path: `chapters/10-automation/exercises/04-ex1-ask-read-keep/AskReadKeep.lean`

Done when: `./prove check 10-04-ex1` prints "goal met: pass".
