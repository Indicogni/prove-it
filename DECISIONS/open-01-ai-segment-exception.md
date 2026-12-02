<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 Chapter 01 has no AI item

Status: resolved 2026-12-01 by the chapter 01 fixer (round 4): the exception is recorded and AUTHORING §4.1 names it. Not blocking. The integrator owns AUTHORING and CURRICULUM and may reverse it by asking for an item instead (below).

## Evidence

- AUTHORING §4.1, "The AI thread": "appears in every chapter".
- CURRICULUM, chapter 01: "**AI segment:** none; this chapter is about the language."
- `chapters/01-values-types-functions/` has no `ai/` folder. Every other built spine chapter (00, 02 to 12) has one. No decision recorded the difference, so the binding rules and the curriculum disagreed on chapter 01.

## Decision

The curriculum's choice stands. Chapter 01 teaches the language (evaluation, `Nat`, functions, implicit arguments, tests as theorems), and its one claim to judge, "101 passing tests prove the formula", is already the lesson content of 01-00 and 01-05 and the chapter 00 AI item (`00-ai1`, `tests-not-proof`). The AI thread continues in 02 (`ai/1-boolean-soup`). AUTHORING §4.1 now reads "appears in every chapter except 01", with a pointer to this file.

## If the integrator prefers an item

A small claim item at 01-05 would close the gap without a new idea: an assistant says that a `#guard` over 0 to 100 proves `average` correct; the flaw is revealed by `eval` at an input where truncated subtraction or floor division parts from paper (`claim · flawed · tests-not-proof · revealed_by eval`). It needs the `ai/` folder, a HINTS ladder, a CURRICULUM line and the AUTHORING sentence restored.
