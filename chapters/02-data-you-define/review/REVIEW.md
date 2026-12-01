<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's code in `AccessTable.lean` are the fixture.

# Review 02: an access table with wildcards

A teammate rewrote the cluster console's access table, the function `canDo`, with wildcard rows. Read `PR.md` for their description, and the ticket in the doc comment above `canDo`. Then review the change the way you would review any code: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 02-review
   ```

2. The report names one acceptance test at the bottom of the file that Lean refuses. Which role and which action does it ask about? Now find the row of `canDo` that answers for that pair. Lean tries the rows from the top and takes the first row whose patterns match (lesson 02-03); `_` matches anything. `canDo` matches on two values at once, `match r, a with`: each row holds a pattern for the role and one for the action, read pairwise, as the paragraph on `match p, q with` in lesson 02-03's "Rows are tried in order" shows.

3. Do not stop at the one pair the test names. Evaluate the whole table. To try it, add one line per role in the playground or in a scratch copy of the file, such as

   ```lean
   #eval [canDo Role.auditor Action.readMetrics, canDo Role.auditor Action.deployService, canDo Role.auditor Action.readAuditLog, canDo Role.auditor Action.deleteCluster]
   ```

   and compare every answer with the ticket. The failing test names one wrong pair; count how many pairs disagree with the ticket in all. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

4. Fix the table inside GAP `g1`. Keep the rows that are right. Leave the acceptance tests as they are, and delete the `-- GAP` marker when you are done.

5. Write a review comment of three sentences for the teammate: what goes wrong, why Lean accepted the table, and how to avoid the trap next time. Put it in `chapters/02-data-you-define/NOTES.md` (written once by `./prove notes 02`): add a heading `## 02-review` at the end of the file, and write the comment under it. The file has no such heading of its own; it holds one section per lesson.

The hidden checks evaluate `canDo` on all sixteen role-action pairs and compare each answer with the ticket.

Done when: `./prove check 02-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/02-data-you-define/review/REVIEW-ANSWER.md`.
