<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45 Lesson length after fixer round 1 (split candidates)

Status: backlog, not a release blocker: a pilot that measures 45-03 over 45 minutes splits it first, then 45-02 ("Integrator resolution (Mastery fixes, 2026-12-09)"). Recorded 2026-12-08 by the chapter 45 fixer.

## Evidence

The round-1 fixes added glosses, a pass@k computation, a reading key for `ai-check`, a taxonomy precedence note and several demos. Measured with the build lint (`node site/build.mjs`) after moving secondary material into `:::deeper` folds (the comparator configuration and the sandbox's needs in 45-02 and 45-04, Lean's agent tools and the tool survey in 45-01, the AGENTS.md section in 45-04, the software-branch and name tags of the taxonomy in 45-03):

| Lesson | REASON words (cap 1,600) | Core prose (target ≤ 2,800) | Lint |
|---|---|---|---|
| 45-01 | under the cap | in range | no warning |
| 45-02 | under the cap | in range | minutes 37 below the reading floor of 38 (not re-stamped: measured time decides, §3.4) |
| 45-03 | under the cap after trims | in range after trims | no warning |
| 45-04 | under the cap after trims | in range | no warning |
| 45-05 | under the cap | in range | no warning |

## What the chapter does now

No lesson is split. Minutes are not hand-edited.

## Request

45-03 sits at the cap (REASON and core prose both within a few words of their limits) and is the first split candidate if pilots measure its core time over 45 minutes: the taxonomy table and its precedence note could open a lesson of their own ("Naming a flaw"), leaving the audit loop and the two audits. 45-02 is the second candidate (the challenge-file section and the math lens).

## Integrator resolution (Mastery fixes, 2026-12-09)

Decision: no split now. 45-03, then 45-02, are the split candidates once a pilot measures 45-03's core time over 45 minutes; the decision is recorded here when that data exists.
