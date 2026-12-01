<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-ex2m · Model answer

`six_of_two_three` proves that a number divisible by 2 and by 3 is divisible by 6, and `twelve` that every multiple of 12 is a multiple of 6. `omega` proves both: it turns `2 ∣ n` and `3 ∣ n` into facts about remainders and checks that no remainder modulo 6 is left. Both hypotheses are needed: 2 alone allows `n = 2`, and 3 alone allows `n = 3`. Proved from the declared axiom instead, the theorem, `twelve` and the witness would all build with no warning and all fail the axiom check: the gap reaches every theorem that uses it. The proof covers 2, 3 and 6 only; the general fact for coprime divisors needs a proof of its own.
