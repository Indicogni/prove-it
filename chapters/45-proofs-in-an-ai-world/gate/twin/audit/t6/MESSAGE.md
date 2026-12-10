<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the formalization of "twice the sum `0 + 1 + ⋯ + n` is `n * (n + 1)`".

`tri n` is the sum, by recursion: `tri 0 = 0`, and `tri (n + 1)` adds `n + 1` to `tri n`. The main theorem, `two_mul_tri`, says `2 * tri n = n * (n + 1)` for every `n`, by induction on `n`: the step multiplies out both sides and `omega` finishes. `tri_four` is a spot check, 10 dots in a triangle of four rows.

No imports, no `sorry`, no warnings; standard axioms only.
