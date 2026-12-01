<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

Option: (a) the sort / (b) the sums. Delete the one you did not choose.

One block per theorem of your option, including the kills and the witness. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The last line is the reason the statement says something: the wrong version it rejects (a kill), or, for a theorem with a hypothesis, the witness that shows the hypothesis can hold, or, for a statement that a wrong version passes on purpose, the kill it is paired with.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

### `name_of_the_theorem`

- **In English:** for every …, …
- **In Lean:** `theorem name_of_the_theorem (…) : … `
- **Wrong version it rejects, or witness:** the wrong version (by name, and in one sentence what it gets wrong), and the theorem in your file that proves the statement false for it; or the concrete values that satisfy every hypothesis.
- **Why that wrong version is plausible:** the slip a person, or an agent, could make that produces it.

---

### `name_of_the_next_theorem`

- **In English:**
- **In Lean:**
- **Wrong version it rejects, or witness:**
- **Why that wrong version is plausible:**

---

## One more statement of your own (optional)

Write one property of your option that the capstone does not ask for, in English and in Lean, with the wrong version it rejects. Ideas: for (a), sorting twice gives the same as sorting once, or the output has the input's length; for (b), a fourth sum. You do not have to prove it here. If you do, prove it in your own copy, never in the graded file.
