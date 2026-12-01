---
id: 08-06-ex1
tier: warm-up
minutes: 5
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build and refute

`Ev` has two rules: `Ev.zero` proves `Ev 0`, and `Ev.add_two n h` turns a proof `h : Ev n` into a proof of `Ev (n + 2)`.

1. `ev_ten`: the first `apply Ev.add_two` is supplied; read the goal it leaves. Keep applying the rule that can conclude the goal until the goal is `Ev 0`, then close it with the other rule. Watch the number in the goal after each line.
2. `not_ev_three`: `intro h` is supplied, so you hold `h : Ev 3` and must prove `False`. Ask which rule built `h` with `cases h with`, name what the kept rule hands you, and read the state: the proof you now hold is about a smaller number. Ask the same question about it.

The check refuses `contradiction`, `trivial` and `nomatch` here, because each of them does the asking for you, and it asks for `cases` in `not_ev_three`.

The file is `chapters/08-induction/exercises/06-ex1-build-and-refute/EvBuild.lean`.

Done when: `./prove check 08-06-ex1` prints "goal met: pass".
