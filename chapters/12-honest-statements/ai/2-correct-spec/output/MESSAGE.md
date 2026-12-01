<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Done. `evenUp` rounds a number up to the next even number, and `spec_ref` proves it meets `spec`; the code is in `EvenUp.lean.txt`.

The specification has three parts, for every `n`: the result is even, it is at least `n`, and it is at most `n + 1`. The first part is what the function is for. The other two pin the result down: an even number in that range is `n` itself when `n` is even, and `n + 1` when `n` is odd, so there is only one function that meets it.

The proof is three lines: introduce `n`, unfold the definition, and `omega` handles the remainder. Standard axioms only.
