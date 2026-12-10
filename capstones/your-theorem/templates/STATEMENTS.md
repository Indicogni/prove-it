<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

Claim: one sentence.

One block per theorem of your file: every node of your blueprint, the result, every witness and every kill. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The third line is the reason the statement says something: the wrong version it rejects, or, for a theorem with a hypothesis, values where every hypothesis holds; for a kill or a witness, the statement it tests and what it shows about it.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

### `name_of_the_theorem`

- **In English:** for every …, if …, then …
- **In Lean:** `theorem name_of_the_theorem (…) : …`
- **Wrong version it rejects, or witness:** the wrong version, in one sentence, and the theorem of your file that proves it false; or concrete values that satisfy every hypothesis, and the theorem that applies it to them; or, for a kill or a witness, the statement it tests.
- **Why that wrong version is plausible:** the slip a person, or an agent, could make that produces it.

---

### `name_of_the_next_theorem`

- **In English:**
- **In Lean:**
- **Wrong version it rejects, or witness:**
- **Why that wrong version is plausible:**

---

## The mutation report (if `./prove mutate` applies)

The command you ran, its last line, and one line for each survivor: an equivalent version (and why it is equivalent), or a gap in your statement (and the statement you added to close it).

## Two readings

If writing the Lean showed that your English had two readings (two quantifier orders, two meanings of "between", inclusive or exclusive bounds), write both here, say which one you meant, and name the theorem that shows they differ.
