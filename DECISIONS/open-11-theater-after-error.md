<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Proof Theater: frames after a failed step look proved; the stage is too tall on a phone

Status: resolved 2026-12-01 by the site owner. Before: open question (site owner). Not blocking for §16.2. Recorded 2026-12-01 by the chapter 11 fixer, round 1.

## Evidence

- Lesson 11-01's lab (`:::lab proof-theater model=11-stuck/demos/FourStuck`) steps through four theorems that each stop at a failed `omega`. After the failed step, the theater shows the remaining frames of the same theorem with "no goals", the same picture as a closed proof. A reader can take an unproved theorem for a proved one.
- At 390 px wide the stage (source pane above the Infoview) is about 4,400 px tall, so the reveal that follows the lab sits about 5,000 px below the commit it answers (reviewer measurement on the built page).

## What the chapter does now

- The lab's text keeps its warning: "After a failed step the theater may show the later frames of the same theorem without any goals. That does not mean the theorem was proved".
- In 11-01, the reveals of commits a and b now come before the lab, at the top of the LAB section, so each sits right below its commit on a phone.

## Request

1. After the first frame whose step failed (`failed: true` in `generated/states/…`), grey out the remaining frames of that declaration and label them "not run: the step above failed", instead of "no goals".
2. At narrow widths, make the source pane collapsible (closed by default under about 600 px), so the Infoview and the step controls stay near the top.

Selftest or visual check: `demos/FourStuck` at 390 px, the frame after `a3` shows the failure label, and the stage is shorter than one screen with the source pane closed.

**Site owner, 2026-12-01: resolved.** Both. 1: see `open-00-proof-theater-failed-decl.md`; a later frame shows "This case is closed; the theorem has a failed case" and the theorem's count, and a frame whose goal descends from the failed one is greyed "Not run: the step above failed". (In `FourStuck` the frames after `a3` run on the other case, so they are labelled as closed cases of a theorem with a failed case.) 2: the source pane folds, closed by default under 600 px.
