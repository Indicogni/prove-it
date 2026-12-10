<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 The authored path to the first proof state exceeds the 15-minute pilot target

Status: backlog, not a release blocker: the first human pilot times 00-01's LAB and 00-02's Proof Theater against 15 minutes (owner ruling 0006 #1) ("Request"). Recorded 2026-11-30 by the chapter 00 fixer, round 2.

## Evidence

CURRICULUM's chapter 00 target is that a learner reads a real proof state within 15 minutes with no install, and AUTHORING (pilot metrics) measures it in pilots; it is not an authored-minutes lint. Authored minutes after round 2, from the build's word counts (`site/lib/lint.mjs` core prose) and the formula in AUDIT-LOG/00.md (`ceil(core / 140)` plus the lesson's own on-clock practice, plus 5 for EXPLAIN IT and 3 for commit and lab):

| Lesson | Core words | Practice on the clock | Minutes |
|---|---|---|---|
| 00-01 | 1,921 | warm-up 5 | 27 |
| 00-02 | 2,219 | warm-up 5 | 29 |
| 00-03 | 2,074 | core 8 | 31 |
| 00-04 | 2,342 | none | 25 |
| 00-05 | 2,229 | warm-up 5 | 29 |

The first real proof state is the Proof Theater in 00-02's LAB, reached after all of 00-01 and 00-02's RECALL and COMMIT, about 31 authored minutes; the end of 00-03 is 87 authored minutes. Both exceed the target on authored minutes.

## What the chapter does now

No restructuring, and the 00-03 Core exercise stays (round-2 ruling on the finding). Round 2 took the trims the accepted findings offered: the overflow aside left 00-02's COMMIT (one sentence remains) and is shorter in 00-03's `:::from-code`; the general polynomial formula left 00-01's `:::from-math` (now in the warm-up's `EXPLAIN.md`); 00-04's paragraph about the AI item became a shorter neutral one; 00-04 and 00-05 REASON were cut back to 1,600 words. The minutes are unchanged because other accepted fixes (the kernel-bypass paragraph, the omega and LAB wording) added about as much.

The first install-free win comes earlier than the first proof state: the 00-01 LAB, where the learner opens `examples/Euler.lean` in the playground and evaluates `isPrime (euler 40)`, within about 10 authored minutes (RECALL, COMMIT and the start of LAB).

## Request

Measure the time to the 00-01 LAB evaluation and to the 00-02 Proof Theater in the first pilot. If the second exceeds 15 minutes measured, the owner chooses between showing `FirstProof@s1` as a `:::state` in 00-01's "Tests sample, proofs cover" and moving 00-02's LAB earlier.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #1).** Accepted. The first human pilot times both: the 00-01 LAB evaluation and the 00-02 Proof Theater, each against a median of 15 minutes (AUTHORING §2.6, row "ST, CU", amended). If the proof-state time is missed, chapter 00 shows `FirstProof@s1` as a `:::state` with a plain reading in 00-01's "Tests sample, proofs cover". Moving 00-02's LAB earlier is not chosen: §3.1 fixes the beat order.
