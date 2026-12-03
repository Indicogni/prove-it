<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 Short option labels for the Truth Table lab's formula selector

Status: resolved 2026-12-02 by the site owner, chapter data applied. Before: open, not blocking. Recorded 2026-12-02 by the chapter 23 fixer (round 2). Owner: site owner (`site/lib/labdata.mjs`, the Truth Table lab).

## Evidence

Round-2 review of 23-00: at 390 px the lab's formula selector truncates formula 1, `(p ∨ q) ∧ (¬p ∨ r) ∧ (¬q ∨ r) ∧ ¬r`, so that it reads like formula 2, `(p ∨ q) ∧ (¬p ∨ r) ∧ (¬q ∨ r)`. The model format (`site/lib/labdata.mjs`, `checkTruthModel`) accepts only `{ id, text, note }` per formula, so a model cannot give a shorter label.

## What the chapter does now

`labs/models/truth-table/23-bits/sat-from-zero.json` rewrites formula 1's note as "Four "or"s joined by "and"; the last one has a single item, ¬r. Is any row true?", with no SAT wording, and the 23-00 LAB text names the two formulas by what they contain.

## Request

An optional `label` per formula (at most about 24 characters), shown in the selector in place of `text`, with `text` shown in full beside the table. Chapter applied, when it lands: labels "1: four clauses", "2: without ¬r", "3: resolve on p", "4: resolve on q", "5: the empty clause".

## Site owner, 2026-12-02 (branch round): resolution

A Truth Table formula may carry `label` (at most 24 characters, checked by `checkTruthModel`), shown in the menu and beside the static table; the formula shows in full beside the live table. The five labels are in `labs/models/truth-table/23-bits/sat-from-zero.json`.
