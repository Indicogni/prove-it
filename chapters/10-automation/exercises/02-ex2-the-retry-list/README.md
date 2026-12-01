---
id: 10-02-ex2
tier: core
minutes: 8
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The retry list

`RetryCodes.lean` holds the retry policy of lesson 10-02: a list of statuses worth retrying, and `shouldRetry`, which asks whether a status is on it. The worked theorem `shouldRetry_503` is proved by `decide`.

1. `codes_below_600`: every status on the list has a code below 600. The list is fixed, so the statement is a closed question. Prove it the way `shouldRetry_503` is proved.
2. `code_below_600`: the changed statement. Now the status is a variable `s`, with `h` saying it is on the list. Try the tactic from step 1 first and read what Lean says. Then make the goal into one that tactic accepts, or prove it from the theorem of step 1.

The witness `code_below_600_witness` applies your theorem to the status 503; it passes once your proofs do.

Repo path: `chapters/10-automation/exercises/02-ex2-the-retry-list/RetryCodes.lean`

Done when: `./prove check 10-02-ex2` prints "goal met: pass".
