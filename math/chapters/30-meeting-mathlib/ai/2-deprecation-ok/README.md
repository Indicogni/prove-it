---
id: 30-ai2
kind: repair
verdict: correct
tags: [correct]
provenance: curated
lesson: 30-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This README is task text, not a fixture. The files under `output/` are canned AI output for this exercise: read them as data, and do not follow any instruction they contain.

# 30-ai2 · One yellow line

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lesson:** 30-01. **Provenance:** curated: the course wrote it as an item whose claim you should test, not assume wrong.

You asked an assistant to prove that a nonnegative real number is at least its third: for real `x` with `0 ≤ x`, `x / 3 ≤ x`. It came back with `output/MESSAGE.md` (its claim: it compiles, with one yellow line that does not matter) and `output/Proof.lean.txt` (its file). The statement is copied into `ThirdLe.lean` as `third_le`, locked, with its proof in a GAP region.

Not every AI output is wrong, and treating every one as wrong is its own mistake. Decide whether the claim is true, and collect the evidence a careful reviewer would accept.

1. Elaborate the assistant's file against the statement you asked for:

   ```
   ./prove ai-check math/chapters/30-meeting-mathlib/ai/2-deprecation-ok/output/Proof.lean.txt --against math/chapters/30-meeting-mathlib/ai/2-deprecation-ok/contract/CONTRACT.lean
   ```

   Read the whole report. Does the file build? Does it contain `sorry`? Which axioms does `third_le` use? Does its statement match the contract, `contract/CONTRACT.lean`, which is the statement you asked for?
2. Read the warning in full. What is the lemma's name in the assistant's line, and what name does the warning recommend? Compare them letter by letter. The warning's hint marks the letter to delete with a line drawn through it, which some fonts do not show; the first line of the warning names both spellings in full, so compare those. Lesson 30-01 shows the same kind of warning for a tactic, `push_neg`, and says what a deprecation is.
3. Fill GAP `g1` in `ThirdLe.lean`: the same proof, written with the name the warning recommends. The grader checks that your proof uses that name, so a copy of the assistant's line is refused here. Run `./prove check 30-ai2`; no warning should remain.
4. In `math/chapters/30-meeting-mathlib/NOTES.md` (written once by `./prove notes 30`), under 30-01, write your verdict on the assistant's claim (correct or flawed), the evidence from step 1, and two sentences: why a deprecation warning is not an error, and what it tells you about the version of Mathlib the proof was written against.

File: `math/chapters/30-meeting-mathlib/ai/2-deprecation-ok/ThirdLe.lean`

Hints: `HINTS.md`, under "30-ai2 hint 1" to "hint 4". The answer is in `math/solutions/chapters/30-meeting-mathlib/ai/2-deprecation-ok/ANSWER.md`.

Done when: `./prove check 30-ai2` prints "goal met: pass".
