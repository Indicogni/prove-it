<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Mutant M3 with one dead line added: `have _h5 := lt_of_prime_dvd_four_mul_factorial_sub_one` writes node 5's name, while the bound is still proved inline and `_h5` is never used. Every node is still stated and proved (the hidden restatements pass), so the mathematics is all there; what is wrong is that the main theorem bypasses the plan. Refused by `names_used`: a name that appears only in a `have` the rest of the proof never uses does not count as a citation, and the grader says so ("an unused `have` does not count"). (Recorded as a known survivor until the engine closed it: DECISIONS/open-capstone-blueprint-requests.md §3.)

lesson: 36-05
