<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
KNOWN SURVIVOR (DECISIONS/open-capstone-blueprint-requests.md §3). Mutant M3 with one dead line added: `have _h5 := lt_of_prime_dvd_four_mul_factorial_sub_one` names node 5, so `names_used` is met, while the bound is still proved inline. Every node is still stated and proved (the hidden restatements pass), so the mathematics is all there; what the grader cannot see is that the main theorem bypasses the plan. `./prove deps` shows the arrow to node 5 anyway, because the name is written. The brief says that the grader checks the names and nothing more.

lesson: 36-05
