---
id: CP3S-review
tier: checkpoint
minutes: 25
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's `PagedExport.lean` are the fixture.

# Checkpoint 3, Software, review: the paged export

The export endpoint of a records API writes every record of an account to a file, one page at a time, and the client chooses the page size in its request.

**Terms used here.** A *records API* is a service that other programs call over the network to read and write stored records, and an *endpoint* is one operation it offers. The *client* is the program that calls it and sends the *request*. A *page* here is a batch of records written at once, of a size the client chooses; it is not the memory page of the spec item.

A teammate opened a pull request with the export loop and a triple about it. Read `PR.md` for their description. Then review it: run the tools before you read closely, and judge the claim by what the proof covers, not only by whether it builds.

The teammate's loop and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet. Under them is the ticket's acceptance check, `export_finishes`, whose proof is a GAP for you. The file copies the tiny language of chapter 22, so `exec`, `Triple` and `loop_rule` are the ones you know.

1. Run the file and read every message Lean prints. In the editor, open `PagedExport.lean` and read the messages panel. In a terminal, check this part on its own:

   ```sh
   ./prove check checkpoints/CP3S-after-23/review
   ```

2. Find the flaw, and decide what the pull request should have said. The description gives a reason for the failed acceptance check; test the reason before you accept it.

3. Fix it inside the `@shipped` regions, prove `export_finishes`, and delete every `-- GAP` marker. Leave the `-- @shipped` text on the region lines as it is: the check compares those lines with the course's. `export_complete` and `export_finishes` are locked; the loop and the proofs are yours to change. Keep the loop's behaviour for every page size the old loop handled.

4. Write a review comment of three sentences for the teammate: what was wrong, why the proof went through anyway, and how they could have caught it before opening the pull request. Keep it in your own notes; there is no file for it.

The review covers lessons 22-01 to 22-03. No hints for this part: the lessons are open, `HINTS.md` is not. The tactic policy is the CP3-S policy.

The check from step 1 grades the fix: no `sorry`, the standard axioms, `export_complete` and `export_finishes` unchanged, hidden acceptance runs of the loop on several page sizes and totals, a hidden witness that applies `export_complete` to a concrete export, and the CP3-S tactic policy.

Done when: the checkpoint check (`./prove check --checkpoint 3S`, or the one-part command of step 1) prints "goal met: pass" for `PagedExport.lean`. Then compare your comment with `solutions/checkpoints/CP3S-after-23/review/REVIEW-ANSWER.md`.
