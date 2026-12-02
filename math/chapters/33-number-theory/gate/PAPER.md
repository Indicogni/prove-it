<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 33 paper item: a prime above every number

This part is graded by you, against "33-gate paper rubric" in
`math/chapters/33-number-theory/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. The proof in prose

The claim: for every natural number `n` there is a prime larger than `n`. This is
`exists_prime_gt` in `PrimesAndResidues.lean`, part A.

Write the proof in five to eight sentences, for a reader who knows what a prime and a factorial
are (`n! = 1 · 2 · … · n`, and `0! = 1`) and nothing about Lean. Your proof must:

- name the number whose smallest prime factor you take, and say why that number has a prime
  factor at all;
- say why a prime that is at most `n` divides `n!`;
- say why no prime divides both `n!` and `n! + 1`;
- end in a sentence that a reader can check without trusting you.

## 2. Why not "n! + 1 is prime"

A shorter proof would say: "`n! + 1` is a prime, and it is larger than `n`." In two or three
sentences: why does the proof take the smallest prime factor of `n! + 1` instead? Use the
chapter's hook, `2 · 3 · 5 · 7 · 11 · 13 + 1 = 30031 = 59 · 509`, as your example of the same
mistake in Euclid's construction.

## 3. Factorials and lists of primes

Lesson 33-03 multiplies a list of primes and adds one; part A multiplies every number from 1 to
`n`. In two or three sentences: what does each construction guarantee about the new prime? Why
does the list version give a prime that is *missing from the list*, while the factorial version
gives a prime *larger than `n`*?

## 4. What the theorem does not say

In one or two sentences each: does `exists_prime_gt` say how far above `n` the next prime is? Does
it say how many primes there are below a given number? Is it the same statement as "the set of
primes is infinite", and if not, what would you still have to prove to get that?
