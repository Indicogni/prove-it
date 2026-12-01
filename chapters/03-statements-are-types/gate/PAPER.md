<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 03 paper item: a chain of two links, on paper

This part is graded by you, against "03-gate paper rubric" in
`chapters/03-statements-are-types/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. Fill in the blanks

The claim is claim 3 of the gate: for natural numbers `a`, `b`, `c` and `d`, if `a ∣ b`, `b ∣ c`
and `c ∣ d`, then `a ∣ c`, and `a ∣ d`. Read `∣` as "divides". On natural numbers, `a ∣ b` means
that there is a natural number `k` with `b = a · k`. `chapters/03-statements-are-types/demos/DvdDefinition.lean`
shows the definition Lean uses.

> **Proof.** Let `a`, `b`, `c` and `d` be natural numbers, and assume `a ∣ b`, `b ∣ c` and
> (\_\_\_\_\_\_\_\_\_\_). By the definition of "divides", there is a natural number `k` with
> `b = ` \_\_\_\_\_\_\_\_, and a natural number `m` with `c = ` \_\_\_\_\_\_\_\_. Put the first
> equation into the second: `c = (a · k) · m`. By \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ ,
> `(a · k) · m = a · (k · m)`. So `c` is `a` times the natural number \_\_\_\_\_\_\_\_, and that is
> what `a ∣ c` means: the first half.
>
> For the second half, use the first half as a link. There is a natural number `n` with
> `d = ` \_\_\_\_\_\_\_\_, and the first half gave `c = a · (k · m)`. So `d = ` \_\_\_\_\_\_\_\_\_\_\_\_,
> which is `a` times the natural number \_\_\_\_\_\_\_\_\_\_, by the same law. So
> \_\_\_\_\_\_\_\_. Both halves hold, so \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_. ∎

Write the missing pieces: the third assumption, the two equations of the first half, the name of
the law about products, the number that `a` is multiplied by, the equation for `d`, what `d`
becomes after substitution, the new multiplier, the statement it proves, and the last line.

## 2. The same proof in Lean

Write this part after your gate file passes. In two or three sentences, say which sentences of
your paper proof the library fact `Nat.dvd_trans` does for you in your Lean proof of `dvd_both`,
and how your Lean proof of the second half reuses the first half, as the paper proof does. What
did you write on paper that you did not have to write in Lean?

## 3. Why `decide` settles claims 5 and 6 and not claim 3

Open `chapters/03-statements-are-types/demos/DecideNeedsNumbers.lean`. The comment above its
theorem is Lean's message when `decide` is asked to prove a divisibility chain about `a`, `b` and `c`. In two or three sentences, say why `decide` can prove
`decide (13 ∣ 1000) = false` but not `a ∣ c` from `a ∣ b` and `b ∣ c`, and what the paper proof in
part 1 gives you that a decision procedure cannot.
