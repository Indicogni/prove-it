---
id: 07-01-ex2m
tier: core
minutes: 8
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divisibility for free

`a ∣ b` is read "a divides b" and typed `\mid`. It is defined as `∃ c, b = a * c` (lesson 05-01 printed the definition). The tactic `exists c` names the witness `c` and leaves the equation `b = a * c`. Then it tries to close that equation with a few quick checks, `rfl` among them, so an equation that holds by computation closes at once. Multiplication on `Nat` is defined by two lines that look at its second number: `a * 0 = 0` and `a * (m + 1) = a * m + a`.

1. `dvd_zero_free'`: every `d` divides `0`. Which `c` makes `0 = d * c` hold by computation?
2. `dvd_mul_free`: `a` divides `a * b`. Which `c` makes both sides the same term?
3. `dvd_self_of`: every `d` divides itself. The witness is plain, but the equation it leaves does not compute: `d * 1` gets as far as `0 + d` and stops, because `+` waits for the number on its right. So the fact is handed in as the hypothesis `hone : ∀ n : Nat, n = n * 1`. Name the witness with `exists`, read the goal that is left, and close it with `hone`. The check asks for `exists` here, because the library lemma `Nat.dvd_refl` from lesson 03-04 would skip the step. Below the theorem, `dvd_self_of_witness` is the check that its hypothesis can hold: it applies the theorem to the library's proof of `hone`, which uses names lesson 07-02 introduces. A `_witness` theorem shows as `sorry` in the starter report until the theorem it uses is proved.

File: `chapters/07-equality/exercises/01-ex2m-divisibility-for-free/DivisibilityForFree.lean`

Done when: `./prove check 07-01-ex2m` prints "goal met: pass".
