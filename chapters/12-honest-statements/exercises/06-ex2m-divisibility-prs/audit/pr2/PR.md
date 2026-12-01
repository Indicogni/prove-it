<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Division with remainder puts the number back together

Adds `div_mul_add_mod`: for every `a` and `b`, the quotient `a / b` times `b`, plus the remainder `a % b`, is `a` again. This is the division algorithm, and the checksum code relies on it to split a number and rebuild it.

One line, from the library lemma `Nat.div_add_mod'`. It holds for every `b`, so callers need no side condition. Builds with no warning.
