---
id: 02-00-ex1
tier: warm-up
minutes: 5
lesson: 02-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiply Gaussian integers

A Gaussian integer is a number a + b i, where a and b are integers and i ⋅ i = -1. The file stores one as a structure `GaussInt` with two `Int` fields, `re` (the real part a) and `im` (the imaginary part b), and supplies `i` as `⟨0, 1⟩`. You write the product of two Gaussian integers. You write a function body, not a proof.

1. Work out the product on paper first: expand (a + b i) ⋅ (c + d i) and replace i ⋅ i by -1. Which integer is the real part, and which is the imaginary part?
2. In GAP g1, replace `sorry` with one value of type `GaussInt`, built with the anonymous constructor `⟨real part, imaginary part⟩` (typed `\<` and `\>`). Read the parts of the inputs with `z.re`, `z.im`, `w.re` and `w.im`.
3. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `GaussInt.mul` twice, on i ⋅ i and on (1 + 2 i) ⋅ (3 + 4 i), and compare the real part and the imaginary part of each result with the value you get on paper.

Repo path: `chapters/02-data-you-define/exercises/00-ex1-multiply-gaussian-integers/GaussMul.lean`

Done when: `./prove check 02-00-ex1` prints "goal met: pass".
