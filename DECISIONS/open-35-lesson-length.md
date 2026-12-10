<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 Lesson length against the 45-minute cap

Status: backlog, not a release blocker: the first pilot that reaches the Mathematics branch times 35-01, 35-02, 35-03 and 35-05; the cuts are named ("Request"). Recorded 2026-12-02 by the chapter 35 fixer (round 2).

## Evidence

The arbiter measured REASON without code blocks at 2,392 / 2,036 / 2,459 / 2,070 / 2,221 / 2,586 words (35-00 to 35-05), and 35-05 at 5,002 words in total with 11 `#check` cards. Fixer round 2 moved whole topics into `:::deeper` notes (no sentence trims). Measured with the fixer's count (REASON prose and folds, without code, `:::deeper`, `:::from-code` and `:::from-math`): 1,571 / 1,579 / 1,587 / 1,567 / 1,594 / 1,531. The build's own count (`site/lib/lint.mjs`, which also leaves out folds and inline code) is lower and raises no warning.

The reading-time floor of `site/lib/lint.mjs` (on-clock words at 200 a minute, plus commits, lab, Warm-up and Core minutes, EXPLAIN IT) is now 36 / 45 / 41 / 42 / 39 / 42. At the 140 words a minute of AUTHORING §3.2 instead of 200, the same sums are about 42 / 51 / 47 / 47 / 44 / 48.

## What the chapter does now

`minutes` is stamped 42 / 45 / 45 / 45 / 44 / 45: the 140-words-a-minute estimate where it is at most 45, and the cap (which the build enforces as an error above 45) where it is not. So 35-01, 35-02, 35-03 and 35-05 are stamped at the cap while their authored estimate is above it.

## Request

Measure these four lessons in the first pilot. If the median core time exceeds 45 minutes, split them (§3.4): the natural cuts are 35-01 after "The proof, move by move" (the cast and the latency spike as their own lesson), 35-02 before "The squeeze", 35-03 before "Bounded: the tail and the head", and 35-05 before "Monotone convergence, the second tool".

## Integrator resolution (2026-12-02)

Accepted as a pilot item: AUTHORING §16 (Phase 1, step 7, the persona pilot) now says that the first pilot that reaches the Mathematics branch times 35-01, 35-02, 35-03 and 35-05, and that a median core time above 45 minutes splits each at the cut named above (35-01 after "The proof, move by move", 35-02 before "The squeeze", 35-03 before "Bounded: the tail and the head", 35-05 before "Monotone convergence"). No split before a measurement: the stamps stay at the cap.
