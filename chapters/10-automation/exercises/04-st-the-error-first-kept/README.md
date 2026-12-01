---
id: 10-04-st
tier: read-state
minutes: 6
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The error `first` kept

A teammate wanted one line that closes "subtract one, add one back" with whichever closer works, and wrote `first | omega | decide`. Lean refused. Read the attempt, `chapters/10-automation/demos/FirstLastError.lean`, and its output:

```sh
./prove check chapters/10-automation/demos/FirstLastError.lean
```

Answer in `ANSWERS.toml`, one answer per table, between the quotes:

1. `[shown_error]`: which tactic wrote the message Lean shows? Give the tactic's name.
2. `[reorder]`: write the `first` line, with the same two tactics, that would show the other tactic's report instead (one line, alternatives separated by `|`).
3. `[false_at]`: the claim is false for one value of `x`. Which value? (Lesson 10-02 found it.)

A wrong answer is reported by its question, never with the right answer. Then check your second answer for real: copy the attempt into a scratch file, change the line, and read the new error.

Repo path: `chapters/10-automation/exercises/04-st-the-error-first-kept/ANSWERS.toml`

Done when: `./prove check 10-04-st` prints "goal met: every answer matches the protected answers".
