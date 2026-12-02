---
id: 25-01-ex2
tier: core
minutes: 8
lesson: 25-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The byte meter

A web server keeps a meter of response sizes: every response adds its size in bytes to a list, newest first. Dashboards never read the list. They read the total, `Meter.total`, which is the abstraction function here: many lists stand for the same total. `record m n` is the operation. Write the square for `record`, seen through the total, so that every wrong `record` fails it.

1. In GAP `s1`, write `spec f`: for every pair `p` of a meter `p.1` and a size `p.2`, viewing `f p.1 p.2` through `Meter.total` gives the total of `p.1` plus `p.2`. Write `∀ p : Meter × Nat, …`, the pair form of lesson 25-01 (`view_delete_pair`): so that the check can try your statement on sample inputs, one (meter, size) pair at a time, the two arguments are bundled into one pair `p`.
2. In GAP `g1`, prove `spec record`. Start with `intro p`, then unfold the definitions with `simp only`, and finish the arithmetic with `omega`.
3. Run `./prove check 25-01-ex2`. It tries your statement on wrong versions of `record` that a teammate might write and on versions made by small changes to its code. If one survives, the check names it: strengthen the statement, not the proof.

Your statement may use `Meter`, `Meter.total`, pairs, logic and arithmetic, and nothing else. A statement that rebuilds the list (`(f p.1 p.2).samples = …`) or recomputes the sum by its own means is refused: the point is to say what the operation does to the view, not how the code does it.

File: `chapters/25-refinement/exercises/01-ex2-the-byte-meter/ByteMeter.lean`

Done when: `./prove check 25-01-ex2` prints "goal met: pass".
