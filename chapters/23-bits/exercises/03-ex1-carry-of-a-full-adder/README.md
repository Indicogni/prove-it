---
id: 23-03-ex1
tier: warm-up
minutes: 5
lesson: 23-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The carry of a full adder

A 64-bit adder is a chain of full adders, one per column, and `bv_decide`'s bit-level formula is built from the same circuit. A full adder takes two bits `a` and `b` and the carry `c` from the column to its right. It gives a sum bit, supplied as `sumBit`, and a carry out for the column to its left. You write the carry, `carryBit`, and check that the column adds: the sum bit plus twice the carry is the number of inputs that are `true`.

1. On paper, fill in the eight rows of the truth table: for each choice of `a`, `b`, `c`, count how many are 1. The carry is 1 exactly when that count does not fit in one bit.
2. In GAP s1, replace `sorry` with a `Bool` expression in `a`, `b` and `c`. Write the carry with `&&`, `||` and `!`; `if`, `^^` and `!=` (read "differs from", true when its two sides differ) work too. A `match` on the three bits is refused in this item.
3. In GAP g1, prove `full_adder`. Its statement has no free variables after `∀ a b c : Bool`, and there are eight rows: use the tactic that checks a closed claim by evaluating it.
4. Delete the `-- GAP` marker on each line you replace. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

`bv_decide` is turned off here: eight rows are few enough to check one by one, and that is the point of a single column. The hidden checks evaluate `carryBit` on single rows, so a wrong carry is reported with the row it gets wrong.

Repo path: `chapters/23-bits/exercises/03-ex1-carry-of-a-full-adder/FullAdder.lean`

Done when: `./prove check 23-03-ex1` prints "goal met: pass".
