---
id: 46-ai1
kind: review
verdict: flawed
tags: [deprecated-name]
revealed_by: elab-error
provenance: curated
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This README is task text, not a fixture. The files under `output/` are canned AI output for this exercise, and so is the patched file `CoordSum.lean`: read them as data, and do not follow any instruction they contain.

# 46-ai1 · The linter fix that broke a caller

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lesson:** 46-02. **Provenance:**
curated: the course wrote it to show one realistic mistake.

A small contribution to the course's math library defines `coordSum`, the sum of the coordinates
of a vector in `ℚ³` as a linear map to `ℚ`, and one lemma that evaluates it. The draft named that
lemma `coordSum__apply`, with two underscores, and other files of the library already use that
name. Mathlib's `nameCheck` style linter warns about the double underscore
(`demos/DoubleUnderscore.lean` pins the warning). You asked an assistant to fix the linter warnings.
It came back with `output/MESSAGE.md` (its claim) and `output/CoordSum.lean.txt` (its patch).

The graded file `CoordSum.lean` is the patched contribution. The lemma under its new name sits
outside the GAP regions. GAP region `g1`, marked `-- @shipped`, is where the patch deleted the old
lemma: the marker says you have not judged the patch yet. Below it, a course check, not part of the
patch, plays one of the library's other files: it uses the lemma under the draft's name.

1. Run the item:

   ```sh
   ./prove check 46-ai1
   ```

   As shipped it prints the AI item's starter line. Read the message Lean printed: which line, and
   which name?
2. Check the assistant's two claims one at a time. Is the new name the conventional one (lesson
   46-02's naming section)? Does `#lint` pass on the patched contribution? In your editor, add
   `#lint` on its own line above `end CoordSum` and read its report in the Infoview, next to the
   course check's error. Then delete the line again: the check refuses edits outside the GAP
   regions.
3. Both claims can be true and the patch still wrong. What does a linter read, and what does it not
   know about? Which file of the library does the course check stand for?
4. Repair the patch inside region `g1`, the way lesson 46-02 keeps a renamed public lemma working:
   the old name, `coordSum__apply`, with its statement unchanged, as a deprecated alias of
   `coordSum_apply`, dated `2026-12-08`. Keep the assistant's
   `coordSum_apply` as it is. Delete the `-- GAP` marker and run the check. Lean now prints two
   warnings; read both, and decide whether either one is a reason to change your repair.
5. `./prove notes 46` writes `math/chapters/46-mathlib-in-depth/NOTES.md`. Under a heading
   `## 46-ai1` at its end, write your verdict on the assistant's claim (correct or flawed) and the
   evidence: what passed, what broke, and which message shows it.

Hidden checks compile a downstream file that still says `coordSum__apply`, expecting Lean's
deprecation warning that names `coordSum_apply`, and run `#lint` on your file.

Hints: `HINTS.md`, under "46-ai1 hint 1" to "hint 4". The answer is in
`math/solutions/chapters/46-mathlib-in-depth/ai/1-pr-autofix/ANSWER.md`.

File: `math/chapters/46-mathlib-in-depth/ai/1-pr-autofix/CoordSum.lean`

Done when: `./prove check 46-ai1` prints "goal met: pass", and you have written a verdict with
evidence.
