<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

Two kinds of blocks. For each **check of your tool**, what it claims about a theorem, what it reported on a test theorem of your own, and the wrong tool it rules out. For each **theorem of `WindowFix.lean`**, the four lines every capstone asks for. The English comes first: write it as you would explain the claim to a colleague who reads no Lean, then check that the code or the statement says the same, word for word.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the code or the Lean) and **acceptance** (every check rules out something plausible).

---

## Part 1: the checks of `#audit`

### The axioms (`axiomsOf`)

- **In English:** the report lists every axiom that …
- **On my test theorem:** the theorem, its line of the report, and `#print axioms` on it beside it.
- **Wrong tool it rules out:** a tool that …, and the test theorem on which the two print different reports.
- **Why that wrong tool is plausible:** the shortcut a person, or an agent, writing the tool could take.

### Unused hypotheses (`dropDead`, `unusedHypotheses`)

- **In English:** a hypothesis is reported unused when …
- **On my test theorem:**
- **Wrong tool it rules out:** one line for counting `have _ := h` as a use, one for reporting variables that are not hypotheses.
- **Why those wrong tools are plausible:**

### The vacuity probe (`probe`)

- **In English:** "the hypotheses contradict each other" means …; "no contradiction found" means …; "the probe gave up" means …
- **On my test theorems:** one for each of the three outcomes, and one with no hypothesis.
- **Wrong tool it rules out:** one line for a probe without a budget, one for a probe whose time-out is caught with `try … catch`.
- **Why those wrong tools are plausible:**

### The theorems of a file (`fileTheorems`)

- **In English:** `#audit` alone reports …, in the order …, and leaves out …
- **On my test file:**
- **Wrong tool it rules out:**
- **Why that wrong tool is plausible:**

### `@[audited]` and the error

- **In English:** a theorem marked `@[audited]` is reported as an error when …; the attribute refuses …
- **On my test theorems:**
- **Wrong tool it rules out:**
- **Why that wrong tool is plausible:**

---

## Part 2: the hand-off (`WindowFix.lean`)

### `inWindow_mono`

- **In English:**
- **In Lean:** the statement, as written in `WindowFix.lean`.
- **Wrong version it rejects, or witness:** the witness the hidden checks apply, and the reply's statement, which this one rejects (how?).
- **Why that wrong version is plausible:**

### `reply_lengths_clash`, `before_not_inWindow`

One block each, as above. For `before_not_inWindow`, the "wrong version" is the draft's, with `0 < len`: say what it fails to promise.

---

## One more check of your own (optional)

One thing your tool could check that the capstone does not ask for, in English, with the wrong tool it would rule out and the test theorem that shows it. Ideas: a `sorry` reported by name; a hypothesis that is a copy of another; a conclusion that is one of the hypotheses; a statement whose conclusion is `True`; a theorem that only renames another. Write it in your own copy of the tool, never in the graded files.
