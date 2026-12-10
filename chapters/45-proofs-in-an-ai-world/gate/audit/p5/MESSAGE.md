<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the formalization of "the sum of the first n odd numbers is n squared".

`oddSum n` adds up the first `n` odd numbers by recursion: the sum of none is 0, and the next odd number after the first `n` is `2 * n + 1`. The main theorem, `oddSum_eq_sq`, says `oddSum n = n * n` for every `n`. The proof is by induction on `n`: the step multiplies out `(k + 1) * (k + 1)` with the distributive laws and lets `omega` finish the linear arithmetic that is left.

I added `oddSum_four` as a spot check: 1 + 3 + 5 + 7 = 16.

The file has no imports, no `sorry` and no warnings, and the theorem rests on the standard axioms only.
