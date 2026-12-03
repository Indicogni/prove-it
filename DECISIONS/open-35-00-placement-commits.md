<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 Four placement commits in a first-time lesson

Status: open (owner: confirm or narrow the rule; integrator: nothing else to do). Not blocking: the lint, AUTHORING §3.1 and the chapter already follow the proposal below. Recorded 2026-12-02 by the chapter 35 fixer (round 3).

## Evidence

The accepted finding "placement check for 35-00 is one intuition question" (engineer, math branch): the skip of 35-00 rested on commit a alone (does 1 + 1/(n + 1) tend to 0?), which intuition answers; the second criterion, the reason the learner gives, is not something the site can check; quantifier order and least upper bounds were not tested at all. The fix asks to count commit b and to add one commit on quantifier order and one on the least upper bound, and to allow the skip only when all four are right at 90 %.

AUTHORING §3.1 allowed one or two commit blocks, and three in a `lane: math-fast` lesson (DECISIONS/0006 #5), because that lesson's COMMIT is the placement check of §2.7. A first-time lesson's COMMIT is a placement check for the same reason (§4.1: "each skippable through a placement COMMIT"), and the site lint refused the fix: "COMMIT needs one or two commit blocks (found 4)".

## What changed

- `site/lib/lint.mjs`: a `lane: first-time` lesson may have one to four commit blocks; a test in `site/test/requests.test.mjs` accepts four and refuses five.
- AUTHORING §3.1, the COMMIT row: the same sentence, beside the math-fast exception.
- 35-00: commits c (the threshold-first sentence for 1/(n + 1)) and d (the least upper bound of 0, 1/2, 2/3, …); the placement paragraph moved to reveal d and asks for all four right at 90 %; minutes re-stamped 43 (the reading floor with four commits and the new lab).

No other first-time lesson changes: 23-00, 26-00 and 36-00 keep two commits.

## Request

Confirm the extension (four, for first-time lessons only), or rule a smaller number; if smaller, 35-00 merges commit b into the placement paragraph's wording and keeps three.
