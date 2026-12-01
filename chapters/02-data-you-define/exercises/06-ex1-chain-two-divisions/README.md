---
id: 02-06-ex1
tier: warm-up
minutes: 5
lesson: 02-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Chain two divisions

`safeDiv a b` divides `a` by `b`, rounding down, and gives `none` when `b` is zero. Write `ratioOfRatios a b c d`: the result of `a / b`, divided by the result of `c / d`. If any of the three divisions has a zero divisor, the answer is `none`.

1. Read `safeDiv` in the file. It returns an `Option Nat`: `some` with the quotient, or `none`.
2. In the GAP, write a `do` block with three steps: divide `a` by `b` and name the result with `←`, divide `c` by `d` the same way, then divide the first result by the second. The last step is already an `Option Nat`, so it can be the last line as it is. Every division goes through `safeDiv`, and the chain goes through `do` and `←`: the item refuses `/` written directly, so the zero checks cannot be skipped, and it refuses `match`, so the chain is not written out by hand. The chain written with `Option.bind`, the form lesson 02-06 shows before `do`, is accepted too.
3. Delete the `-- GAP` marker at the end of the `sorry` line along with the `sorry`. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `ratioOfRatios` on five inputs and compare each answer with `==`: one chain where every division works (`some 4`), three where one divisor is zero, and one where rounding down happens at every step.

The file is `chapters/02-data-you-define/exercises/06-ex1-chain-two-divisions/RatioChain.lean`.

Done when: `./prove check 02-06-ex1` prints "goal met: pass".
