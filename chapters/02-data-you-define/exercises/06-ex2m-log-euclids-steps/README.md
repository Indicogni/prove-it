---
id: 02-06-ex2m
tier: core
minutes: 8
lesson: 02-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Log Euclid's steps

Euclid's algorithm finds the greatest common divisor of `a` and `b`: if `b` is `0`, the answer is `a`; otherwise it is the answer for the pair `(b, a % b)`, where `a % b` is the remainder of `a` divided by `b`. Write a version that keeps a log of every pair it visits. The log is the state of a `StateM (List (Nat × Nat))`.

1. Match on `fuel`, the step budget. The pattern `k + 1` fits every number above 0 and names the one before it `k`. With no fuel left (`0`), return `a` with `pure a`. That answer is a junk value, not a gcd: the budget ran out before `b` reached 0, and the result says nothing about it. The lesson shows such a case, and why 20 steps are enough for the inputs here; chapter 09 replaces fuel with a proof that the recursion ends.
2. In the step case (`k + 1`), open a `do` block. First add the pair `(a, b)` to the end of the log with `modify`, as `tick` in the lesson adds one to a count.
3. Then, if `b == 0`, return `a`; otherwise go on with `gcdSteps k b (a % b)`.
4. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks run `gcdSteps` with `.run` from a starting log and compare the pair (gcd, final log) with `==`: from (252, 105) and from (48, 18) with an empty log, from (9, 6) with a log that already holds one pair, and from (252, 105) with only two steps of fuel.

The file is `chapters/02-data-you-define/exercises/06-ex2m-log-euclids-steps/GcdLog.lean`. A code variant of the same skill is `02-06-ex2`; do either.

Done when: `./prove check 02-06-ex2m` prints "goal met: pass".
