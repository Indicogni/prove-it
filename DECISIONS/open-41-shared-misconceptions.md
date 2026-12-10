<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Quotient misconceptions shared by 32-05 and 41-00

Status: resolved 2026-12-09 ("Integrator resolution (Mastery fixes, 2026-12-09)"). Recorded 2026-12-08 by the chapter 41 lead.

## Evidence

Lessons 32-05 (math paths) and 41-00 (software path, the bridge) teach the same idea to different learners and test the same three beliefs. 32-05 defines them as local tags in `math/chapters/32-sets-and-functions/chapter.json`: `quotient-is-subset`, `quotient-sound-gives-equality`, `lift-needs-no-proof`. A second definition of `quotient-is-subset` in chapter 41's `chapter.json` made `node site/build.mjs` fail: "local tag "quotient-is-subset" is also defined in chapters/41-under-the-hood/chapter.json; make it one misconception in site/misconceptions/ and test it by its M-ID in both".

## What the chapter does now

Chapter 41 defines none of the three. The 41-00 builder tags its COMMIT distractors with 32-05's tags (`misc=` accepts any local tag in the course). Their `truth` texts mention `⟦a⟧` and 32-05's demos, which software-path learners have not seen; 41-00's own feedback lines and callouts say it in core terms (`Quotient.mk s a`, `demos/Buckets.lean`).

## Request

Promote the three tags to M-IDs in `site/misconceptions/` with path-neutral `belief` and `truth` texts and placements `[32-05, 41-00]` (first placement on each path), and replace the tags in both lessons. Both chapters then test them by M-ID, as the build message asks.

## Chapter note (fixer round 1, 2026-12-08)

41-00's commits no longer borrow chapter 32's tags, whose truths pointed mastery-software learners at math-package demos and `⟦a⟧`: they use 41-local tags (`lift-any-function`, `lift-lands-in-quotient`, `bucket-picks-member`, `sound-asks-equality`, `setoid-is-relation`, `apply-closes-goal`) whose truths cite `demos/Buckets.lean`, `examples/BucketProofs.lean` and figure I4101. 41-02 adds `match-is-primitive`, 41-05 adds `lock-catches-terms`. Still borrowed: `constructor-closes`, `hyp-is-goal` (41-02, spine tags) and `implemented-by-checked` (41-05, from chapter 25, which `mastery-math` does not visit); the request for path-neutral truths stands for the last one.

## Integrator resolution (Mastery fixes, 2026-12-09)

Promoted: **M98** (a quotient keeps one representative of each class), **M99** (`Quotient.sound` turns the goal into `a = b`), **M100** (any function on the elements gives a function on the classes), with path-neutral truths and placements `[32-05, 41-00]`. 32-05 and 41-00 list them in `chapter.json` and test them by M-ID (32-05 commit b choice x; 41-00 commit a choices x and w, commit b choice x); the local tags `quotient-is-subset`, `quotient-sound-gives-equality`, `lift-needs-no-proof` (32) and `lift-any-function`, `bucket-picks-member`, `sound-asks-equality`, `apply-closes-goal` (41; the last now `misc=M28`) are gone. `implemented-by-checked` (41-05) is unchanged.
