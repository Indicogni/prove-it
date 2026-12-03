<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

One block per theorem you proved and per statement or invariant you wrote, kills and witnesses included. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The last two lines are the reason the statement says something: the wrong version it rejects, or, for a theorem with a hypothesis, the witness that shows the hypothesis can hold.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

## Part 1: the engine

### `default_deny`

- **In English:** for every pack and every request, if no permit of the pack applies to the request, …
- **In Lean:** `theorem default_deny (ps : List Policy) (r : Request) (h : …) : …`
- **Wrong version it rejects, or witness:** the wrong engine it rejects, by name, and the theorem in your file that shows it; and the witness that applies it to the team's pack.
- **Why that wrong version is plausible:** the slip a person, or an agent, could make that produces it.

### `name_of_the_next_theorem`

- **In English:**
- **In Lean:**
- **Wrong version it rejects, or witness:**
- **Why that wrong version is plausible:**

---

## Part 2: the optimizer

### `spec`

- **In English:** a simplifier is acceptable when, for every condition and every request, …
- **In Lean:** your statement, as written in `Optimizer.lean`.
- **Wrong versions it rejects:** one line per clause: which wrong simplifier only that clause rejects.
- **Why those wrong versions are plausible:**

---

## Part 3: sessions and revocation

### `Inv`

- **In English:** in every state the gateway can reach, …
- **In Lean:** your invariant, as written in `Sessions.lean`.
- **What rules out a wrong one:** the state of `safe_not_inductive`, and which part of your `Inv` it breaks; and why `True`, `False` and `Safe` alone each fail one of `inv_start`, `inv_step`, `inv_safe`.
- **Why `Safe` alone is a plausible first try:**

### `revoked_denied`, `safety`, `sloppy_unsafe`

One block each, as above. For `sloppy_unsafe`, the "wrong version" is the gateway it rejects.

---

## Part 4: the hand-off

### `SliceOk`

- **In English:**
- **In Lean:**
- **Wrong versions it rejects:** one line per clause, the agent's slice among them.
- **Why those wrong versions are plausible:**

---

## One more statement of your own (optional)

One property of the engine, the optimizer, the gateway or the slice that the capstone does not ask for, in English and in Lean, with the wrong version it rejects. Ideas: adding a permit never turns an allow into a deny; adding a forbid never turns a deny into an allow; `optimize` never makes a pack longer; the slice of the optimized pack is the optimized slice; a token, once revoked, is never active again in any later state of the same run. Prove it in your own copy if you like, never in a graded file.
