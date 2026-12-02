---
id: 33-03-ex2
tier: core
minutes: 9
lesson: 33-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Euclid's own words

Prove Euclid's theorem in the form he gave it: hand over any finite list of primes, and some prime is missing from it. The statement is locked:

```lean
theorem exists_prime_not_mem (ps : List ℕ) (hps : ∀ p ∈ ps, Nat.Prime p) :
    ∃ q, Nat.Prime q ∧ q ∉ ps := by
```

Read `∀ p ∈ ps, Nat.Prime p` as "every `p` in the list `ps` is prime", and `q ∉ ps` as "`q` is not in `ps`" (typed `\notin`).

1. Choose the prime. The lesson built it from a number `m`; here the number is the product of the list, `ps.prod`.
2. The library promises a prime only when its input is not 1. What do you need to know about `ps.prod` for that, and why does `hps` give it? State it with `have`, or as a helper lemma in the `helpers` region.
3. Show the new prime is not in the list: a listed number divides the product. Then finish as the lesson's `:::paper` block does.

The file imports exactly three Mathlib modules, and Mathlib's theorems about infinitely many primes are not among them; adding an import makes the check fail. Finding the list lemmas is part of the task. Use `exact?` to find a name, then paste the line it suggests; a final file may not contain `exact?` or `apply?`, so your proof says which lemma it uses. `hint` and `aesop` are off.

The last theorem in the file is supplied: it applies yours to the first six primes.

The file is `math/chapters/33-number-theory/exercises/03-ex2-euclids-own-words/EuclidList.lean`.

Done when: `./prove check 33-03-ex2` prints "goal met: pass".
