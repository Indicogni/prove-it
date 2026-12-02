---
id: 34-02-st
tier: read-state
minutes: 6
lesson: 34-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Peel before ih

A teammate proved that the even numbers `2, 4, …, 2 * (n + 1)` add up to `(n + 1) * (n + 2)`, by induction on `n`. Their zero case was accepted. Their step case started with `rw [ih]`, to use the induction hypothesis at once, and Lean refused that line. Their attempt is `math/chapters/34-combinatorics/demos/IhTooEarlyAttempt.lean`; run `./prove check math/chapters/34-combinatorics/demos/IhTooEarlyAttempt.lean` to see the message. You can also see it live: in the step case of your starter, write `rw [ih]` on the `sorry` line and read the Infoview, then undo the line.

1. In `ANSWERS.toml`, under `failing_tactic`, write the line Lean refused, exactly as it appears in the attempt.
2. The message names the pattern `rw` looked for, the sum in `ih`, and the target it searched. Compare the two ranges. Under `peel_first`, write the full name of the lemma that must rewrite the goal first, so that the pattern appears in it.
3. Prove the step case in `PeelFirst.lean`, in the order that works, and delete the `-- GAP` marker.

Repo path: `math/chapters/34-combinatorics/exercises/02-st-peel-before-ih/`

Done when: `./prove check 34-02-st` prints "goal met: pass".
