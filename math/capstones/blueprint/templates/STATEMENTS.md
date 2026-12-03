<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

Option: (a) primes that leave remainder 3, or (b) a bounded monotone sequence converges. Delete the one you did not take.

One block per theorem of your file: every node of your blueprint, the two forms of the result and the five statement tests. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The third line is the reason the statement says something: the wrong version it rejects (one of the five tests, or a statement you could not prove because it is false), or, for a theorem with a hypothesis, values where every hypothesis holds; for a test, the statement it tests.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

### `name_of_the_theorem`

- **In English:** for every …, …
- **In Lean:** `theorem name_of_the_theorem (…) : …`
- **Wrong version it rejects, or witness:** the wrong version, in one sentence, and the theorem of your file that proves it false; or concrete values that satisfy every hypothesis; or, for a test, the statement it tests and what it shows about it.
- **Why that wrong version is plausible:** the slip a person, or an agent, could make that produces it.

---

### `name_of_the_next_theorem`

- **In English:**
- **In Lean:**
- **Wrong version it rejects, or witness:**
- **Why that wrong version is plausible:**

---

## One more statement of your own (optional)

Write one property that the capstone does not ask for, in English and in Lean, with the wrong version it rejects. Ideas for (a): the same result for remainder 5 after division by 6, and which node changes; or "every prime other than 2 leaves remainder 1 or 3". Ideas for (b): the same result for a sequence that never goes up and is bounded below, with `sInf`; or "a limit is unique" for your `TendsTo`. You do not have to prove it here. If you do, prove it in your own copy, never in the graded file.
