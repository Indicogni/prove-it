<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Both theorems of the contract are in `Repeats.lean`.

`repeats_mul` is by induction on `k`: `(k + 1) * p` is `k * p + p`, so one more shift by `p` brings the term back, and the induction hypothesis does the rest. `repeats_mod` writes `n` as its remainder plus `n / p` periods (`Nat.mod_add_div`) and applies `repeats_mul` with `k = n / p`.

No `sorry`, no declared axiom. The proofs rest on `propext` only.
