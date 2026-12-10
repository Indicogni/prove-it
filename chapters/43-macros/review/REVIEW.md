<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 43: one tactic for six lemmas

A teammate opened a pull request that adds a tactic, `bounds`, and proves six lemmas about the clamp with it. Read `PR.md` for their description. Then review it the way lesson 43-05 taught: a tactic is code that writes proofs, and what it writes is what you are asked to approve.

The file `BoundsTactic.lean` holds the clamp of chapter 00, a running level that is clamped after every change, the tactic, and the six lemmas. Each part of the pull request sits in its own GAP region marked `-- @shipped`: the tactic in region `s1`, each lemma's proof in `g1` to `g6`. It is the teammate's text, and each `-- GAP` marker says that you have not judged that region yet. The statements sit outside the GAPs, so you cannot change them.

Macros run while Lean reads a file. Read the tactic before you run the check.

1. Run the check and read the whole report, warnings included:

   ```
   ./prove check 43-review
   ```

   The report says the file is in its starter state. Read the outcome it names and the warnings above it. Which lemma does the outcome name, and where in the file did the thing it names come from? The word does not appear in that lemma's proof.

2. Ask Lean which lemmas are proved. In your editor, add a line `#print axioms <name>` above `end BoundsTactic` for two of the lemmas, one of them the lemma the report named. Compare the lists. Then delete the lines: the check refuses edits outside the GAP regions.

3. Find out why the tactic fell through to its last alternative on that lemma. Read the definition the lemma is about. Can arithmetic, or unfolding the clamp, reach a statement about a whole list of changes? What kind of proof does a statement about every list need?

4. Fix the pull request inside its regions of `chapters/43-macros/review/BoundsTactic.lean`. Keep the tactic and its name: the controller module will use it. Make it unable to prove anything without a proof, and give the lemma it could not prove a real proof of your own, within the tactic policy of lesson 43-05. Then delete the `-- GAP` marker in every region you have judged, including the ones you leave as they are. A hidden check applies each lemma to concrete values and runs your tactic on a goal the file does not state.

5. Write a review comment of three sentences for the teammate: what the last alternative does to a goal that the others cannot prove, which lemma it hid and why no tactic in the list could prove that lemma, and what a tactic should do instead when it cannot prove a goal. Put it in `chapters/43-macros/NOTES.md` (written by `./prove notes 43`) under "43-review".

Done when: `./prove check 43-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/43-macros/review/REVIEW-ANSWER.md`.
