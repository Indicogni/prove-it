---
id: 10-02-ex1
tier: warm-up
minutes: 5
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decide or omega

`DecideOrOmega.lean` holds four goals. Each one is closed by a single tactic, and the grader accepts exactly one tactic per proof. Before you type anything, sort the four by shape: which are closed questions (no variables), and which are arithmetic with variables?

1. `nine_dvd`: 9 divides 117 (`∣` is read "divides").
2. `mod_five_of_mod_ten`: every `n` whose last digit is 7 (remainder 7 when divided by 10) leaves remainder 2 when divided by 5.
3. `no_retry_404`: the retry policy does not retry a 404.
4. `double_lt`: if `x < y`, then `2 * x + 1 < 2 * y`.

Write one tactic in each GAP. If a tactic refuses, read its message before you try another: it names the reason.

Repo path: `chapters/10-automation/exercises/02-ex1-decide-or-omega/DecideOrOmega.lean`

Done when: `./prove check 10-02-ex1` prints "goal met: pass".
