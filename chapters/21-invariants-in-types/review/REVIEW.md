<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 21: the rollout split

**Lesson:** 21-04. **Time:** about 20 minutes.

A teammate opened a pull request for the edge service's canary releases: `Split.ofPercent` turns a
percentage from the release dashboard into a `Split` in basis points (lesson 21-04), and a theorem
says what the canary gets. Read `PR.md` for their description. The release team and the teammate
agreed on one more rule, which the course added below the teammate's theorem as `kills_over`:
**a percentage above 100 sends all traffic to the canary.** `kills_quarter` pins an ordinary
value. Review the change the way you would review any code: let a tool find the problem before you
read closely.

1. Run the check and read the whole report, warnings included:

   ```
   ./prove check 21-review
   ```

   Then list what each theorem depends on:

   ```
   ./prove axioms chapters/21-invariants-in-types/review/RolloutPercent.lean
   ```

   Which theorem of the teammate depends on more than the standard axioms, and why, when its own
   proof has no `sorry` in it? What does the linter say about the teammate's `h`?

2. Reread the PR's sentence "the field cannot change what the service does". Lesson 21-04 built
   the same split in `demos/SorryField.lean`. What did `#eval` do with a split built this way, and
   which two opposite claims about `Split.ofPercent 150` did Lean accept? For `p = 150`, how many
   basis points does the teammate's split send to the canary, and what does its type promise?

3. Fix `Split.ofPercent` inside GAP `s1` so that its proof field is a real proof and it follows
   the agreed rule above 100. Do not change the structure or the theorems' statements.

4. Run the check again. The teammate's `rfl` in GAP `g1` no longer closes the goal: read the goal
   it reports, and repair the proof. This time the hypothesis `h` has a job.

5. Prove `kills_over` and `kills_quarter` in GAPs `g2` and `g3`. Delete every `-- GAP` marker when
   you are done.

6. Write a review comment of three sentences for the teammate: what the flaw is, why "proofs are
   erased" does not make it harmless, and what a tool would have shown before merging. Put it in
   `chapters/21-invariants-in-types/NOTES.md` (written by `./prove notes 21`) under "21-review".

File: `chapters/21-invariants-in-types/review/RolloutPercent.lean`

Hints: `HINTS.md`, under "21-review hint 1" to "hint 4".

Done when: `./prove check 21-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/21-invariants-in-types/review/REVIEW-ANSWER.md`.
