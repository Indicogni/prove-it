<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Reads "some timeout covers all of its waits" as "each wait has some timeout that covers it"; the bounded schedules go through, and the refutations will follow once someone finds the trick.

lesson: 06-05

<!-- Killed by the axiom check on the kills: `not_bounded_backoff`, the other refutations and `not_bounded_of_outgrows` still contain `sorry`, and no proof of them exists for this definition (every schedule satisfies it). -->
