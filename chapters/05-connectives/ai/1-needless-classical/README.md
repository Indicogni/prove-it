---
id: 05-ai1
kind: review
verdict: correct
tags: [correct]
revealed_by: axioms
provenance: curated
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text, not a fixture.

# 05-ai1 · A proof by contradiction, to be safe

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lesson:** 05-06. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant to prove the share policy's contrapositive: a user who cannot edit is not an editor. In Lean:

```text
not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit) (hNoEdit : ¬canEdit) : ¬editor
```

You saw the same statement proved in 05-03 (`examples/NotEditor.lean`). The assistant returned the proof in `output/Proof.lean.txt` and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it. The graded file `NotEditorProof.lean` holds the assistant's theorem and proof, unchanged and locked, as `not_editor_of_not_edit`. Below it is `not_editor_of_not_edit_constructive`: the same statement, with a GAP for your own proof.

Not every AI output is wrong, and treating every one as wrong is its own mistake. Your job is to decide whether the message's claim ("done") is true, and to collect the evidence a careful reviewer would accept.

1. Run the item:

   ```sh
   ./prove check 05-ai1
   ```

   It prints the AI item's starter line, and "elaborated: no errors": the assistant's proof builds. Compare its statement, line by line, with the one you asked for above.
2. Read what the assistant's proof depends on:

   ```sh
   ./prove axioms chapters/05-connectives/ai/1-needless-classical/NotEditorProof.lean
   ```

   Which classical axiom does `not_editor_of_not_edit` use? Does the statement need it? Look at the goal before and after the line `apply h`: put the cursor on that line in the editor, or run `./prove goals chapters/05-connectives/ai/1-needless-classical/NotEditorProof.lean` and find the step `apply h` in the list. The proof ends up proving `¬editor` the way 05-03 did, inside the proof by contradiction.
3. Fill GAP `g1`: prove `not_editor_of_not_edit_constructive` without the classical axiom. This item allows no classical step, so a copy of the assistant's proof fails here and names the axiom. Run `./prove check 05-ai1` again. The verdict line now says "statement matches" (the statement is the locked one) and lists the axioms of your proof.
4. Read the two kills in the file, `kills_m1` and `kills_m2`. Each refutes a wrong version of the statement at concrete values, so the locked statement is not one that a careless proof would also satisfy. The check proves both.
5. Write your verdict on the assistant's claim in `chapters/05-connectives/NOTES.md`, under 05-06: correct or flawed, and four pieces of evidence (the build, the statement, the two axiom lists, the kills).

The statement and the verdict are the same for both proofs; only the cost changes. The axiom list matters when someone sets a rule about it, as this item does. Gate 05 asks for the three constructive de Morgan laws (and the iff built from two of them) with no axiom at all, and checks their axiom lists; only the classical law may use the standard axioms. A proof shaped like the assistant's, with `Classical.byContradiction` wrapped around a constructive argument, would fail that check even though nothing in it is false.

Hints: `HINTS.md`, under "05-ai1 hint 1" to "hint 4". The answer is in `solutions/chapters/05-connectives/ai/1-needless-classical/ANSWER.md`.

Done when: `./prove check 05-ai1` prints "goal met: pass" and you have written a verdict with evidence.
