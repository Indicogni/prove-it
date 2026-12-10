<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Gives the leaf `three_dvd_mul_succ` the main theorem's own conclusion, `3 ∣ tri n`, so the main theorem is one `exact`; it still names both leaves.

Fails: the hidden checks, because `Hidden.lean` derives the README's statement of the leaf, `3 ∣ n * (n + 1)`, from the learner's, which this one cannot give; and the skill check, because the main proof never uses `two_mul_tri`.

lesson: 42-05
