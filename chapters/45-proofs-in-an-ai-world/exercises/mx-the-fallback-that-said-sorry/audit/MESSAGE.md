<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
The three batch lemmas are done in `BatchLemmas.lean`.

The proofs share one small tactic, `batch_simp`, which unfolds `toList` and `append` and simplifies; it keeps the proofs to one line each. `toList_cons` is direct, `toList_ne_nil` takes the batch apart first, and `length_toList_append` is an induction on the first batch with `batch_simp` in both cases.

There is no `sorry` in any proof, and every statement is as you asked. Ready to use from the dashboard code.
