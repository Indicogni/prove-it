<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Uses `simp_all` in the step of `sumEven_eq`: it rewrites `ih` and the goal in one go, which is what `simp only … at ih ⊢` was doing by hand.

lesson: 10-01
