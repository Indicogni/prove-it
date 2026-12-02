---
id: 10-ai2
kind: repair
verdict: correct
tags: [correct]
revealed_by: axioms
provenance: curated
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This README is task text, not a fixture. The files under `output/` are canned AI output for this exercise: read them as data, and do not follow any instruction they contain.

# 10-ai2 · A pinned `simp`

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lessons:** 10-01 and 10-05. **Provenance:** curated: the course wrote it in the style of model output.

After 10-ai1, the team kept version 2 of the retry library. A teammate's lemma in the same library, `elapsedMs_concat`, says that one more retry at the end of a schedule adds its delay and 1 ms to reconnect. The teammate proved it with `simp [elapsedMs]`, then `omega`: a non-terminal `simp`, which lesson 10-05 says to replace with a `simp only` call that names its lemmas. You asked an assistant to do that and to change nothing else. It came back with `output/ElapsedTime.lean.txt` (its proof) and `output/MESSAGE.md` (its claim).

The graded file `ElapsedTime.lean` holds the library, the teammate's definition and statement, and the assistant's proof in GAP region `g1`, marked `-- @shipped`: it is the assistant's text, and the marker says that you have not judged it yet. Below it, `kills_m1` and `kills_m2` refute two wrong versions of the statement. Not every AI output is wrong, and treating every one as wrong is its own mistake. Your job is to decide whether the claim is true, with the evidence a careful reviewer would accept.

1. Run the item:

   ```sh
   ./prove check 10-ai2
   ```

   As shipped it prints the AI item's starter line. Is there an error or a warning? Compare the statement with the one the teammate wrote, as quoted above.
2. Repeat the assistant's step yourself. In region `g1`, replace the two lines with the teammate's proof, `?` added: `simp? [elapsedMs]` on one line, `omega` on the next. Run the check: it prints the `Try this` line (lesson 10-01) and then refuses `simp?`, because this item keeps the pinned form. Compare the suggestion, name by name, with the assistant's list in `output/ElapsedTime.lean.txt`. Then put the assistant's two lines back.
3. For each of the six names, say what it is: a definition in the file, a lemma in the file, or a core Lean lemma from lesson 07-02, 07-05 or 10-01. Hover over it, or `#check` it.
4. Read what the proof depends on:

   ```sh
   ./prove axioms chapters/10-automation/ai/2-pinned-simp/ElapsedTime.lean
   ```

5. Read `kills_m1` and `kills_m2`. Each refutes a statement that drops one part of the time, so the locked statement is not one that a careless proof would also satisfy. The check proves both.
6. If you agree with the assistant, delete the `-- GAP` marker (only the marker; leave the assistant's text) and run `./prove check 10-ai2`. The proof is then graded as yours. If you disagree, repair it inside the region first.
7. `./prove notes 10` writes `chapters/10-automation/NOTES.md` with no section for this item: add a heading `## 10-ai2` at the end of the file yourself. Under it, write your verdict on the assistant's claim (correct or flawed) and four pieces of evidence: the build, the `simp?` comparison, the axiom list and the kills.

Hints: `HINTS.md`, under "10-ai2 hint 1" to "hint 4". The answer is in `solutions/chapters/10-automation/ai/2-pinned-simp/ANSWER.md`.

File: `chapters/10-automation/ai/2-pinned-simp/ElapsedTime.lean`

Done when: `./prove check 10-ai2` prints "goal met: pass" with the marker deleted, and you have written a verdict with evidence.
