<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 33 twin paper item: a prime in a range

This part is graded by you, against "33-gate-twin paper rubric" in
`math/chapters/33-number-theory/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. The proof in prose

The claim: for every natural number `n` there is a prime `p` with `n < p ≤ n! + 1`. This is
`exists_prime_between` in `PrimesAndResiduesTwin.lean`, part A.

Write the proof in five to eight sentences, for a reader who knows what a prime and a factorial
are (`n! = 1 · 2 · … · n`, and `0! = 1`) and nothing about Lean. Your proof must:

- name the prime you choose;
- say why it is at most `n! + 1`, and which fact about factors that uses;
- say why it is larger than `n`;
- end in a sentence that a reader can check without trusting you.

## 2. Squares mod 8

Part B says that `a² + b² + c²` never leaves remainder 7 after division by 8. Write the table of
the remainders `x² mod 8` for `x mod 8 = 0, 1, …, 7`, and explain in two sentences why the
remainder of `x²` depends only on the remainder of `x`. Then show from the table that no three
entries add up to 7 mod 8.

## 3. One case or every case

The hidden checks show that no three squares add up to 7. A program that tries every triple of
numbers up to 7 would show the same. In two sentences: what does `sum_three_sq_ne` give you that
the program does not, and why does the proof need only eight cases although it is about every
natural number?

## 4. What the theorem does not say

In one or two sentences each: does `exists_prime_between` say that `n! + 1` is prime? Does it say
anything about the primes between `n` and `2n`? Does part B say which numbers *are* sums of three
squares?
