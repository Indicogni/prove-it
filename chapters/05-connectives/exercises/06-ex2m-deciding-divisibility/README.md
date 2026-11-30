---
id: 05-06-ex2m
tier: core
minutes: 8
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Deciding divisibility

For an arbitrary proposition, "`P` or not `P`" needs a classical axiom. For "`a` divides `b`" on natural numbers it does not, because whether `a ∣ b` (read "a divides b") holds can be computed. This exercise is graded with `axioms = "constructive"`: the check fails if any proof depends on `Classical.choice`.

1. `dvd_or_not_dvd`: prove `a ∣ b ∨ ¬ a ∣ b`. The split `by_cases h : a ∣ b` is supplied. Fill one GAP in each case: `h` proves one side of the "or"; choose that side.
2. `not_dvd_of_not_both`: from `h : ¬(a ∣ b ∧ a ∣ c)` and `hab : a ∣ b`, prove `¬ a ∣ c`. The goal is a negation, so the first line, `intro hac`, is supplied; the GAP must reach `False`.

A proof of the second theorem that splits with `Classical.em (a ∣ c)` fails here, with a message that names `Classical.choice`: `Classical.em` works for every proposition, so it cannot use the decision procedure for divisibility, and it always brings in the axiom. `by_cases` on `a ∣ b`, in the first theorem, uses that decision procedure instead. The message also names `by_cases` among the moves that bring the axiom in; that holds only for a proposition with no decision procedure, which is why `by_cases` on `a ∣ b` passes here. Check with:

```sh
./prove axioms chapters/05-connectives/exercises/06-ex2m-deciding-divisibility/DecidedDivisibility.lean
```

Repo path: `chapters/05-connectives/exercises/06-ex2m-deciding-divisibility/DecidedDivisibility.lean`

Done when: `./prove check 05-06-ex2m` prints "goal met: pass".
