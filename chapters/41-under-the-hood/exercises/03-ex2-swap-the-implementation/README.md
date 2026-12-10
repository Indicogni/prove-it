---
id: 41-03-ex2
tier: core
minutes: 9
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Swap the implementation

The refactor rule at work (code lens). `sumList` is the total of a list as a specification states it. `sumFast` computes the same total with a running total, the way a loop does. Prove, from a blank, and state the last theorem yourself:

1. `sumAcc_eq`: the loop, started at any running total `acc`, returns `acc` plus the specification's total. Start the induction with `acc` free to change (lesson 08-04).
2. `fast_eq_spec`: `sumFast = sumList`, an equation between two functions, not a statement about every list.
3. In the `helpers` region at the end of the file, state and prove a theorem named `transport`, with explicit arguments `P` and then `h`: any property `P` of `sumList` holds of `sumFast`, given `h`, a proof that it holds of `sumList`. Here `P` could be "is monotone", "agrees with a reference on these test inputs", or anything else; the proof cannot look inside it. A hidden check reads your statement and accepts it only if it says that.

The item admits only `propext` and `Quot.sound` in a footprint. Before you check, predict which of the two your proofs use, and where.

File: `chapters/41-under-the-hood/exercises/03-ex2-swap-the-implementation/SumAcc.lean`

Done when: `./prove check 41-03-ex2` prints "goal met: pass".
