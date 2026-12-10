<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 45: the drive quota

A teammate opened a pull request for the storage quota of a shared drive, written with an
assistant. Read `PR.md` for their description. `fits` answers whether a drive is within its quota;
the teammate wrote `FitsSpec`, the specification of `fits`, and proved it. Review the change the
way lesson 45-03 audits a package: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 45-review
   ```

   The proof builds. What does the check say about wrong versions of `fits`?

2. Try one yourself: `./prove mutate chapters/45-proofs-in-an-ai-world/review/QuotaFits.lean --spec FitsSpec --impl fits`.
   Then read `FitsSpec` against its doc comment. Which part of it mentions `f` at all, and does the
   conclusion depend on what `f` answers?

3. Fix the specification inside GAP `s1`, so that it says what its doc comment says: `fits` says yes
   exactly when the sizes add up to at most `quota`. Run the check: a wrong version it still
   accepts is named in its author's words.

4. Prove `fitsSpec_ref` again inside GAP `g1`, in place of the teammate's proof (keep the `>>>` and
   `<<<` lines).

5. Write a review comment of three sentences for the teammate: what the flaw is, its tag, and how
   to catch it next time. Put it in `chapters/45-proofs-in-an-ai-world/NOTES.md` (written by
   `./prove notes 45`) under "45-review".

File: `chapters/45-proofs-in-an-ai-world/review/QuotaFits.lean`

Done when: `./prove check 45-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/45-proofs-in-an-ai-world/review/REVIEW-ANSWER.md`.
