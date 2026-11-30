---
id: 05-06-ex2
tier: core
minutes: 8
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A rule as an "or"

The share policy's edit rule says `editor → canEdit`: every editor can edit. Logicians also write such a rule as an "or": the user is not an editor, or the user can edit. `RuleAsOr.lean` asks you to prove that the two forms say the same thing, one direction per theorem.

1. `or_of_rule`: from the rule, prove `¬editor ∨ canEdit`. The split on `editor` is supplied. Fill one GAP in each case: choose the side of the "or" that the case gives you, then prove it.
2. `rule_of_or`: from `¬editor ∨ canEdit`, prove the rule. `intro hEditor` and the split of `h` are supplied; fill one GAP in each case. This direction needs no classical step.

Then compare the cost of the two directions:

```sh
./prove axioms chapters/05-connectives/exercises/06-ex2-rules-as-alternatives/RuleAsOr.lean
```

`or_of_rule` splits on `editor`, an arbitrary proposition, so its axiom list should name `Classical.choice`. `rule_of_or` only takes its hypothesis apart, so its list should be empty. If yours is not, look for a `by_cases` you did not need.

Repo path: `chapters/05-connectives/exercises/06-ex2-rules-as-alternatives/RuleAsOr.lean`

Done when: `./prove check 05-06-ex2` prints "goal met: pass".
