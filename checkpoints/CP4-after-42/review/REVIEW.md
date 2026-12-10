---
id: CP4-review
tier: checkpoint
minutes: 13
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's `Gauge.lean` are the fixture.

# Checkpoint 4, review: the latest reading

A pressure gauge keeps its readings in a ring of `n + 1` slots. A write goes into the slot `next`, and then `next` moves on by one; after the last slot comes slot 0 again. Once the ring has gone round, each write overwrites the oldest reading. The display shows the reading written last.

**Terms used here.** A *ring* (or ring buffer) is a fixed row of slots used in a circle. The *cursor* `next` is the slot the next write goes to. `Fin (n + 1)` is the type of the numbers below `n + 1` (lessons 21-03 and 40-00), so a slot number of that type is always a slot of the ring. A design is *intrinsic* when the type carries a fact, and *extrinsic* when a theorem beside the definition states it (lesson 40-05).

A teammate opened a pull request that adds `latest`. Read `PR.md` for their description. Then review it: run the tools before you read closely, and judge the claim by what the types and the proofs cover, not by whether the file builds.

The teammate's `latest` sits in a GAP region marked `-- @shipped`: it is the teammate's text, and the `-- GAP` comment at the end of its line says that you have not judged it yet (while a region still has a line ending in `-- GAP`, the check counts it as unfinished). Under it is the ticket's acceptance check, `latest_write`, whose proof is a GAP for you. The ring library above it, with `succ`, `pred` and `pred_succ`, is the team's and is not part of the pull request.

1. Run the check and read every message:

   ```sh
   ./prove check checkpoints/CP4-after-42/review
   ```

   As shipped it says only that `latest_write` is still `sorry`, which the pull request says too. That is all a tool can tell you here until a proof is attempted: the check does not run `latest` for you, and a file that builds says nothing about which slot it reads. The evidence for this review comes from the worked example of the next step.

2. Find the flaw. Work one example by hand before you read the definition closely: a ring of 3 slots, empty, then write 1, 2 and 3. Which slot does each write go to, where is `next` at the end, and which slot does the teammate's `latest` read? Then decide what the type of the index proves, and what it does not. <!-- lint-allow: number reason=example values, lesson IDs and version names, not counts -->

3. Fix `latest` inside the `@shipped` region, prove `latest_write`, and delete the trailing `-- GAP` comment at the end of the shipped line (`r.slots (succ r.next) -- GAP`) and of the `sorry -- GAP` line. Keep the `-- >>> GAP` and `-- <<< GAP` lines: they mark the regions the grader lets you edit, and it compares everything outside them with the protected copy. Keep the `-- @shipped` tag on the region line as it is. `latest_write` is locked; `latest` and the proof are yours. The library's lemmas are there to be used.

4. Write a review comment of three sentences for the teammate: what was wrong, why the type did not catch it, and how the bench test missed it. Keep it in your own notes; there is no file for it.

The review covers lessons 40-05, 21-03 or 40-00, 12-01 and 12-04. No hints for this part: the lessons are open, `HINTS.md` is not. The tactic policy is the CP4 policy. <!-- lint-allow: number reason=example values, lesson IDs and version names, not counts -->

The check from step 1 grades the fix: no `sorry`, the standard axioms, `latest_write` unchanged, hidden runs of `latest` on rings of several sizes after several writes, and the CP4 tactic policy.

Done when: the checkpoint check (`./prove check --checkpoint 4`, or the command of step 1) prints "goal met: pass" for `Gauge.lean`. Then compare your comment with `solutions/checkpoints/CP4-after-42/review/REVIEW-ANSWER.md`.
