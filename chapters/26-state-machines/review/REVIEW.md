<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 26: the failover controller

A teammate opened a pull request: a model of the failover controller and a proof that it never
makes two primaries. Read `PR.md` for their description. The course added one theorem below their
proof, `primary_reachable`: a witness that some run makes a node primary. Review the change the
way you would review any model: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 26-review
   ```

   The safety theorem builds, and so does the witness that some run makes a primary. Which
   declaration fails, and what does `omega` say about the state where the guard refuses an
   arrived promotion?

2. Explain the report in terms of the model: which node checks `canInstall`, and can that node
   see what the guard asks about? (Lesson 26-01, "Who checks each guard": a guard reads only what
   the acting node can observe.) Then reread the PR's sentence "the property is inductive as
   stated". Lesson 26-03 showed that "at most one leader" is not inductive for the lease handoff.
   Why did the same proof go through here?

3. Fix the guard inside GAP `s1`, so that it says what its doc comment says. Run the check again.
   `install_enabled` builds now, and the teammate's proof does not: read the state at the case that
   fails (restate the goal with `show` first, as in lesson 26-03, so that `omega` sees the
   numbers).

4. Repair the proof inside GAP `g1`. The statement stays as it is; strengthen inside the proof.
   Delete both `-- GAP` markers when you are done.

5. Write a review comment of three sentences for the teammate: what the flaw is, why the proof
   still went through, and how to catch it next time. Put it in
   `chapters/26-state-machines/NOTES.md` (written by `./prove notes 26`) under "26-review".

File: `chapters/26-state-machines/review/Failover.lean`

Done when: `./prove check 26-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/26-state-machines/review/REVIEW-ANSWER.md`.
