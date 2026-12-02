---
id: 26-02-ex2
tier: core
minutes: 12
lesson: 26-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The rules and the code agree

A model checker cannot search a set of rules: it needs a function it can run. `Step` in the file is the lease handoff of lesson 26-01, written as four rules. You write the same handoff as code, and prove that the code and the rules agree in both directions. Without both theorems, a `complete` from the checker would be about your code, and nothing would tie it to the rules.

1. GAP `s1`: define `next s a`. For each event, answer `some` of the state its rule leads to when the rule's guard holds, and `none` when it does not. Start with `match a with`, one case per event. Use only `if`, the lease's fields, numbers, `+`, `-`, `<`, `some` and `none`; the grader refuses other names in this definition, including `Step`.
2. GAP `g1`: prove `next_sound`: every answer `some t` of `next` is a step the rules allow. Take one case per event (`cases a with`), open `next` in `h` with `simp only [next] at h`, and split on the guard with `split at h`.
3. GAP `g2`: prove `next_complete`: every step the rules allow, `next` finds. Take one case per rule (`cases h with`); the rule hands you its guard, and `ite_eq_left` with that guard picks the branch of the `if`.
4. The two witnesses are supplied: each applies one theorem to the first grant from the start.

The grader also tries answers that say nothing: a `next` that answers `none` everywhere fails `next_complete`, and one that leaves out a guard fails `next_sound`.

File: `chapters/26-state-machines/exercises/02-ex2-rules-and-code-agree/RulesAndCode.lean`

Done when: `./prove check 26-02-ex2` prints "goal met: pass".
