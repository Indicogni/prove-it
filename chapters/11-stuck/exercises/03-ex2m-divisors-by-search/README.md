---
id: 11-03-ex2m
tier: core
minutes: 8
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divisors by search

Three facts about divisibility on the natural numbers. `a ∣ b` is read "a divides b" and typed `\mid`: there is a number `k` with `b = a * k`.

1. `dvd_right_of_dvd_add`: if `k ∣ m` and `k ∣ m + n`, then `k ∣ n`. Ask `exact?` and read the line it prints. Its lemma states an "if and only if" (`↔`, lesson 05-04); `.mp` and `.mpr` use it in one direction. Replace `exact?` with the printed line, or with a lemma whose name you guessed and checked with `#check`.
2. `dvd_difference`: if `k ∣ m` and `k ∣ n`, then `k ∣ m - n` (subtraction on `Nat` stops at 0, and the fact still holds). Guess the name before you search: the conclusion is "divides a subtraction", spelt the way the lesson spells `Nat.dvd_add`, "divides a sum". Check your guess with `#check`.
3. `dvd_mul_of_dvd_of_dvd`: if `a ∣ b` and `b ∣ c`, then `a ∣ c * d`. Ask `exact?` first and read the result. Then ask `apply?` and read what each suggestion leaves to prove. One of them leaves a goal you can close with the divisibility chain of lesson 03-04. Write the proof in two lines: a `have` for the middle fact, then `exact`.

`exact?`, `apply?` and `rw?` are turned off in the check: use them while you work, then replace each call by the line it printed.

The file is `chapters/11-stuck/exercises/03-ex2m-divisors-by-search/DivisorsBySearch.lean`. A code variant of the same skill is `11-03-ex2`; do either.

Where to read what the search printed: in the editor, the Infoview shows the `Try this:` line when the cursor is on the search call. `./prove check 11-03-ex2m` does not echo it on screen; open the raw log it names on its last line (`.prove-out/11-03-ex2m.log`) and read the `Try this:` line under "learner messages".

Done when: `./prove check 11-03-ex2m` prints "goal met: pass".
