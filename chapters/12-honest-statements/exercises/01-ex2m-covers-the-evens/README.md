---
id: 12-01-ex2m
tier: core
minutes: 8
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Covers the evens

Write a statement and test it on functions whose answer you already know.

1. Write `CoversEvens f`: "`f` reaches every even number", that is, every even `m` is `f n` for some `n`. In set language the image of `f` contains the evens. That is weaker than "`f` is onto the evens": `subtractC c` also reaches odd numbers, and the statement neither asks nor forbids it. `2 ∣ m` is read "2 divides m" (typed `\mid`); `∃ n, …` is read "there is an `n` such that".
2. Prove the locked theorems. `holds_ref` and `holds_family` say your statement accepts `double` and every `subtractC c`. `kills_quadruple`, `kills_shifted`, `kills_family`, `kills_cap` and `kills_skip` say it rejects `quadruple` (which misses 2), `shiftDouble` (which misses 0), every `shiftBy c` (which misses 0), every `capAt k` (which stops at `2 * k`, so it misses `2 * k + 2`) and every `skipAt k` (which jumps from `2 * k` to `2 * k + 4`, so it misses `2 * k + 2` and no other even number).

To accept a function, take an even `m`, open its divisibility (`obtain ⟨k, hk⟩ := hm`) and name the `n`. To reject one, assume the statement, use it at the even number the function misses, and let `omega` find the clash. `skipAt` has an `if`, so split on its condition with `by_cases` before `omega`.

File: `chapters/12-honest-statements/exercises/01-ex2m-covers-the-evens/CoversEvens.lean`

Done when: `./prove check 12-01-ex2m` prints "goal met: pass".
