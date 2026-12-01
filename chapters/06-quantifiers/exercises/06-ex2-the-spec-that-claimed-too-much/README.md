---
id: 06-06-ex2
tier: core
minutes: 8
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The spec that claimed too much

A gateway gives each request a timeout from its cost: `timeoutFor r` is the cost `r` plus a 100 ms margin, but never more than 1000 ms. A request is covered when its cost is at most its timeout. A teammate wrote two claims about the rule, and each one comes with its negation. Exactly one statement of each pair is true. This is the workflow of lesson 06-06, and of Gate 06.

1. For each claim, write its negation with `¬` moved all the way in, in `chapters/06-quantifiers/NOTES.md` under 06-06 or on paper. Claim 1 is a `∀`; claim 2 is an `∃`.
2. Test a few values before you choose: work out `timeoutFor 500`, `timeoutFor 950` and `timeoutFor 2000` from the definition, or `#eval` them in a scratch file of your own. (A line added to this file outside the GAPs fails the check.)
3. For each pair, fill the GAP of the true statement and leave the other slot exactly as shipped, with its `sorry -- GAP` line.

`decide` cannot settle any of the four statements: each one ranges over every natural number. It can check a fact about one fixed number, such as `timeoutFor 900 = 1000`.

If you fill both slots of a pair, the check names the false one and asks you to restore its GAP marker.

Repo path: `chapters/06-quantifiers/exercises/06-ex2-the-spec-that-claimed-too-much/TooStrongSpec.lean`

Done when: `./prove check 06-06-ex2` prints "goal met: pass".
