<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Milestones

One claim of your own, carried through the course (AUTHORING §5.4). Write each answer under its heading; the files it names live next to this one.

## 1 · 01-05: a test

A function or a claim from your work or coursework, and a `#guard` that tests it.

## 2 · 03-04: the claim in three languages

The same claim in prose, in logic, and as a Lean statement.

## 3 · 06-05: its quantifiers

Its quantified statement, with the order of `∀` and `∃` checked.

## 4 · 08-04: its induction

The induction it needs, or why it needs none.

## 5 · 12-06: an audit of your own statement

A witness for its hypotheses, the junk values it might accept, and its axioms (`./prove axioms`).

## 6 · 21-05 (software) or 31-04 (math)

Invariants inside or beside your types, or junk values and casts in your statement.

## 7 · 26-05 (software) or 36-05 (math)

A `CONTRACT.lean` for your system, or a blueprint for your result.

## 8 · capstone

The capstone `capstones/your-theorem/`: read its `README.md` and `BRIEF.md`. It asks for your claim proved, with a witness for every hypothesis and at least two kills; a blueprint (`BLUEPRINT.md`); a contract (`CONTRACT.lean`, required on the software path); `STATEMENTS.md`, the capstone's three sections at the end of `DECISIONS.md`, and `MEMO.md`, all in this folder; and the folder exported as a standalone project (`./prove my-proofs export --math <dir>`), built, checked with `./prove doctor --project <dir>`, and kept in a private repository. Score it yourself with `capstones/your-theorem/RUBRIC.md`.

Write here the name of that private repository (not its contents), the date of your last `./prove doctor --project` run, and your score.
