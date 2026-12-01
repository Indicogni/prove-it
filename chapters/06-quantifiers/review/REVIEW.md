<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 06: the folder guarantee

A teammate opened a pull request with one theorem: a member of a shared folder can view every
document in it. Read `PR.md` for their description. Then review the change the way you would
review any proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 06-review
   ```

2. The report quotes Lean's error. Find the line it names in
   `chapters/06-quantifiers/review/FolderVisible.lean`, and read the error the way lesson 06-01
   reads one: which argument does Lean point at, what type does that argument have, and what type
   did Lean expect in that position? Compare the order of the names in `folderRule`'s statement
   with the order of the arguments in the teammate's line.

3. Fix the proof inside the GAP region. Keep the teammate's first line if it is right. Delete the
   `-- GAP` marker when you are done; the statement and the witness stay as they are.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean reports
   it that way, and how to avoid the trap next time. Put it in `chapters/06-quantifiers/NOTES.md`
   (written by `./prove notes 06`) under "06-review".

Done when: `./prove check 06-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/06-quantifiers/review/REVIEW-ANSWER.md`.
