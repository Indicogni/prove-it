<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Proved `not_all_primes_divide`. It builds, and `#print axioms` shows only the three standard
axioms. Done.**

The proof is in `Proof.lean.txt`, the whole file with the GAP filled. Suppose every prime divides
`m`. The library already knows there are infinitely many primes: `Nat.exists_infinite_primes`
gives a prime `p` with `m + 1 ≤ p`. That prime divides `m` by assumption, and a divisor of a
nonzero number is at most the number (`Nat.le_of_dvd`), so `p ≤ m`. The two bounds contradict
each other, and `omega` closes it.

I added one import line so that the infinitude lemma is in scope; nothing else in the file
changed. There is no `sorry`, no new axiom and no `native_decide`, and the course check at the
bottom of the file goes through, so the theorem is ready to use.
