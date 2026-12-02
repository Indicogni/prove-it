---
id: CP3M-classify
tier: checkpoint
minutes: 30
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M, classify

Ten questions, mixed on purpose. Each asks you to name the kind of problem in front of you, not to solve it: which first move, which library name, which number system, which tool, whether a statement says anything at all. That is the first move on any proof you get stuck on, and the move a chapter does for you by its title.

Answer all ten on paper or in your own notes, without running Lean, then compare with `math/solutions/checkpoints/CP3M-after-33/classify/ANSWERS.md`. For each miss, write down the lesson the answer file names. Readings used below: `∣` is "divides" (`a ∣ b` means `b = a * c` for some `c`), `↑` is "cast", `≠` is "is not equal to", and `x ^ 2` is "x squared".

---

**1.** `f : ℕ → ℕ` is a function and `s`, `t` are sets of natural numbers. The goal is `f '' (s ∪ t) = f '' s ∪ f '' t`: the image of a union is the union of the images (`f '' s` is read "the image of `s` under `f`"). What kind of goal is it, what is your first move, and what goal does that move leave?

**2.** One of these four is a Mathlib name for "if `a ∣ b`, then `a ∣ b * c`". Which one, and what is wrong with the name of each of the others? (a) `dvd_mul_of_dvd_left` (b) `dvd_mul_left` (c) `mul_dvd_of_dvd` (d) `dvd_of_mul_dvd`

**3.** The claim `∀ x, x / 2 * 2 = x`. In which of the four number systems ℕ, ℤ, ℚ and ℝ is it true? For each one where it is false, give a value of `x` where it fails.

**4.** For natural numbers `a` and `b`, compare `((a - b : ℕ) : ℝ)` with `(a : ℝ) - (b : ℝ)`. For which pairs `a`, `b` do the two differ? Which hypothesis makes them equal?

**5.** Here is a result about real numbers that a teammate states: `theorem t (x : ℝ) (h : 1 / x = 0) (hx : 0 < x) : x = 7`. Can it be proved? If it can, what does it tell you about real numbers?

**6.** The statement `∀ x : ℝ, x / 0 ≤ x ^ 2`. Is it true? Is it vacuous (a statement whose hypotheses can never all hold)? What does it say about division?

**7.** Take each of the three real-number goals below. Which of `ring`, `linarith` and `positivity` closes it (one, two or all three)?
   - (a) `0 < x ^ 2 + 1`
   - (b) `(a + b) * (a - b) = a ^ 2 - b ^ 2`
   - (c) with `h1 : x ≤ 2 * y` and `h2 : y ≤ 3` in the context, `x ≤ 6`

**8.** Two statements about primes (`Nat.Prime p` says that `p` is prime):
   - (i) `∀ n : ℕ, ∃ p, n < p ∧ Nat.Prime p`
   - (ii) `∃ p, ∀ n : ℕ, n < p ∧ Nat.Prime p`

   Which one is Euclid's theorem that there are infinitely many primes? Is the other one true?

**9.** `4087 = 61 * 67`. In a file that imports Mathlib's prime-number tactics, which of `omega` and `norm_num` can prove (i) `61 ∣ 4087`, and which can prove (ii) `¬ Nat.Prime 4087`, each as written?

**10.** A course item locks the statement `∀ n : ℕ, 5 ∣ n ^ 5 + 4 * n`. A teammate submits `theorem five_dvd : ∀ n < 30, 5 ∣ n ^ 5 + 4 * n := by decide`, and their description says "proved for every n, checked by the kernel". The build is green, with no `sorry` and the standard axioms. Which check refuses the submission, and what does their theorem actually establish?
