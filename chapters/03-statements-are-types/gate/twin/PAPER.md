<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 03 twin paper item: batches, pages and records, on paper

This part is graded by you, against "03-gate-twin paper rubric" in
`chapters/03-statements-are-types/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. Fill in the blanks

The claim is claim 3 of the twin: for a batch size `batch`, a page size `page`, a number of records
`n` (in the file, `n` is `records.length`) and a daily quota `quota`, if `batch ∣ page`,
`page ∣ n` and `n ∣ quota`, then `batch ∣ n`, and `batch ∣ quota`. Read `∣` as "divides". On
natural numbers, `a ∣ b` means that there is a natural number `k` with `b = a · k`.
`chapters/03-statements-are-types/demos/DvdDefinition.lean` shows the definition Lean uses.

> **Proof.** Let `batch`, `page`, `n` and `quota` be natural numbers, and assume `batch ∣ page`,
> `page ∣ n` and (\_\_\_\_\_\_\_\_\_\_). By the definition of "divides", there is a natural number
> `k` with `page = ` \_\_\_\_\_\_\_\_, and a natural number `m` with `n = ` \_\_\_\_\_\_\_\_. Put
> the first equation into the second: `n = (batch · k) · m`. By \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ ,
> `(batch · k) · m = batch · (k · m)`. So `n` is `batch` times the natural number \_\_\_\_\_\_\_\_,
> and that is what `batch ∣ n` means: the first half.
>
> For the second half, use the first half as a link. There is a natural number `q` with
> `quota = ` \_\_\_\_\_\_\_\_, and the first half gave `n = batch · (k · m)`. So
> `quota = ` \_\_\_\_\_\_\_\_\_\_\_\_, which is `batch` times the natural number
> \_\_\_\_\_\_\_\_\_\_, by the same law. So \_\_\_\_\_\_\_\_. Both halves hold, so
> \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_. ∎

Write the missing pieces: the third assumption, the two equations of the first half, the name of
the law about products, the number that `batch` is multiplied by, the equation for `quota`, what
`quota` becomes after substitution, the new multiplier, the statement it proves, and the last
line. In words a programmer would use: if every page holds a whole number of batches, the records
fill a whole number of pages, and the quota is a whole number of record lists, how many batches
fill the quota?

## 2. The same proof in Lean

Write this part after your twin file passes. In two or three sentences, say which sentences of
your paper proof the library fact `Nat.dvd_trans` does for you in your Lean proof of `batch_both`,
and how your Lean proof of the second half reuses the first half. Your paper proof never looked inside
`records`, only at its length: why is that enough?

## 3. Why `decide` settles claims 5 and 6 and not claim 3

Open `chapters/03-statements-are-types/demos/DecideNeedsNumbers.lean`. The comment above its
theorem is Lean's message when `decide` is asked to prove a divisibility chain about `a`, `b` and
`c`. In two or three sentences, say why `decide` can prove
`decide ([3, 1, 2].reverse = [2, 3, 1]) = false` but not `batch ∣ records.length` from `hb` and
`hp`, and what the paper proof in part 1 gives you that a decision procedure cannot.
