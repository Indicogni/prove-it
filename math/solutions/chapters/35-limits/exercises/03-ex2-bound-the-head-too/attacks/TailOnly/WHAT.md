<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Attack recorded in fixer round 2 (it must fail). `Bounded a` written for the tail only, `∃ C, ∃ N : ℕ, ∀ n ≥ N, abs (a n) ≤ C`, with the four tests and a five-line `bounded_of_tendsTo` that never bounds the head. On ℕ this statement is equivalent to the right one, so no kill can refute it; before round 2 the file passed. `bounds_every_term` now asks for one bound at every index, and the tail-only bound cannot give it: `./prove --root <copy> check 35-03-ex2` with this file over the starter → "goal not met: expected pass, got an error in your file (omega failed, see above)". The same statement passes when `bounds_every_term` bounds the head with `prefix_bounded` and `max`, which is the skill.

lesson: 35-03
