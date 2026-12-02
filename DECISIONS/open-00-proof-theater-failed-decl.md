<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 Proof Theater on a declaration with a failed step

Status: resolved 2026-12-01 by the site owner (note under Request); the chapter drops its two workaround sentences. Before: open (site owner). Not blocking: chapter 00 ships the workaround below. Recorded 2026-11-30 by the chapter 00 fixer, round 1.

## Evidence

- `generated/states/00-the-claim-that-held/demos/ClampNoGuard.json` holds focused goals only. Step `s3` (`omega` in the first `·` block) has `"failed": true` and `"after": []`; steps `s4` to `s6` show only the `isFalse` case, because the `·` focus hides the unproved `isTrue` case, not because it was solved. `generated/facts/00.json` gives `ClampNoGuard#s3 goals_after = 0` and `#s6 goals_after = 0`.
- In the built 00-02 page, Proof Theater's last frame for `ClampNoGuard` reads "no goals left" (the last focused case closed), on a theorem whose first case failed. In Predict mode the counts it asks for are per focused case, while the lab text (before this round) defined "each open case is one goal", so a learner who counts the theorem's open goals is marked wrong at `s4` to `s6`.
- `demos/ClampGuarded` shows the same frames for its successful proof: the second-case-only frames come from the focus, which the 00-02 fold wrongly blamed on the failure (fixed in the lesson this round).

## What the chapter does now

The 00-02 LAB text says: count only the goals of the case you are in; when a step cannot close its case, Lean reports the error, sets that case aside as unproved and goes on to the next `·` block; later frames show only the second case because of the focus; the final frame shows the last case, not the theorem, and the theorem is still unproved. REASON adds `:::tree 00-the-claim-that-held/demos/ClampNoGuard`, which already draws the failed leaf ("✗ failed: omega") beside the two closed ones.

## Request

1. Show the theorem-level open and failed goals beside the focused ones (for example a muted strip "the theorem: 1 case failed, 0 open" under the focused state).
2. Never print "no goals left" for a declaration that has a failed step; print "this case closed; the theorem has a failed case" instead.
3. In Predict mode, say whether the count asked for is the current case's goals or all goals of the theorem, and score it accordingly.

Once this lands, chapter 00 drops the two workaround sentences from the 00-02 LAB text (keep the `·` focus explanation).

**Site owner, 2026-12-01: resolved.** Proof Theater counts the whole declaration beside a focused state (`theoremTally` in `site/lib/state-parse.mjs`, shared with the static view): "The whole theorem: 1 case failed, 0 goals open". A frame after a failed case never says "No goals · closed" or "no goals left": it says "This case is closed; the theorem has a failed case", and a step whose goal descends from a failed one is greyed "Not run: the step above failed". Predict mode asks how many goals the Infoview will show, says inside a `·` block that it counts the goals of the case you are in, scores that count, and names the whole theorem's count in the feedback. Tests: `site/test/requests.test.mjs`. Chapter 00 can now drop its two workaround sentences from the 00-02 LAB.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** The 00-02 LAB text drops "Count only the goals of the case you are in" and the two final-frame sentences; the `·` focus paragraph and the sentence on the failed step stay.
