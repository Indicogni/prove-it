---
id: 25-03-st
tier: read-state
minutes: 6
lesson: 25-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The stuck hypothesis

Before a write log goes to disk, each entry gets a log sequence number, counting up from a starting number `next`. A teammate proves that stamping keeps every entry, `(stamp next log).length = log.length`, by `induction log with`, and `omega` fails in the step. The attempt is `chapters/25-refinement/demos/StampStuck.lean`; the failing line carries the anchor `stuck`. Find its line number with `grep -n '@at stuck' chapters/25-refinement/demos/StampStuck.lean`, then read the proof state and the error there:

```sh
./prove goals chapters/25-refinement/demos/StampStuck.lean:<line>
./prove check chapters/25-refinement/demos/StampStuck.lean
```

Or open the file and put the cursor on that `omega`. The `where` block of the error names the numbers `omega` treats as unknowns; one of them is the length of a stamped log.

1. In `ANSWERS.toml`, next to this README, answer `ih_about`: which stamped log does `ih` talk about? Write the `stamp …` expression as the Infoview prints it, without the parentheses around it and without `.length`.
2. Answer `variable`: the stamped log in the `where` block and the one in `ih` differ in one argument of `stamp`, which the induction fixed before it started. Which variable of the statement is it? Write its name.
3. Answer `needed_value`: what value does the goal need that argument to have? Write it as the Infoview prints it, without parentheses.
4. Answer `option`: which word, added to the `induction` line, makes `ih` hold for every value of that variable? Write the one word.

Repo path: `chapters/25-refinement/exercises/03-st-the-stuck-hypothesis/`

Done when: `./prove check 25-03-st` prints "goal met".
