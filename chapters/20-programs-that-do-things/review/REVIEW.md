<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's theorem in `DedupeJobs.lean` are the fixture.

# Review 20: no job is lost

A teammate opened a pull request that removes duplicate jobs from the queue and proves that no
job is lost. Read `PR.md` for their description. Then review the change the way you would review
any proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 20-review
   ```

   The teammate's theorem builds. The line that fails is the course's check below it, which uses
   the theorem at one queue. Read the message: which instance does Lean look for, and for which
   type?

2. Ask Lean for the full statement. In your editor, add these two lines right above
   `end DedupeJobs` and read each answer in the Infoview:

   ```lean
   #check @dedupe_complete
   #eval dedupe [⟨7, 0⟩, ⟨7, 3⟩]
   ```

   What does the theorem ask for before its three explicit arguments? Lesson 20-02 says which
   instances provide it, and `chapters/20-programs-that-do-things/demos/JobById.lean` proves
   something about this type. Delete the two lines before you run the check again: the check
   refuses edits outside the GAP region.

3. Is the job `⟨7, 0⟩` still in the result of the `#eval`? If an instance of the kind the
   theorem asks for existed, what would the theorem say about this queue?

4. Fix the theorem inside the GAP region of
   `chapters/20-programs-that-do-things/review/DedupeJobs.lean`. Keep `Job`, its `BEq` instance,
   `dedupe` and the course check below the region exactly as they are: the queue really does
   compare jobs by id. State that some job in `dedupe js` has `j`'s id,
   `∃ k ∈ dedupe js, k.id = j.id`, with the arguments `(js : List Job) (j : Job) (h : j ∈ js)`
   and no instance argument, and prove it. Delete the `-- GAP` marker when you are done. Hidden
   checks apply your theorem to concrete queues.

5. Write a review comment of three or four sentences for the teammate: what is wrong with the
   theorem, why it still builds, what statement to merge instead, and why that statement speaks
   of a job with `j`'s id rather than of `j` itself (look at the `#eval` of step 2 again: is
   `j ∈ dedupe js` true there?). Put it in `chapters/20-programs-that-do-things/NOTES.md`
   (written by `./prove notes 20`) under "20-review".

Done when: `./prove check 20-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/20-programs-that-do-things/review/REVIEW-ANSWER.md`.
