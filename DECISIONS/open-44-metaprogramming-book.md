<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Citing "Metaprogramming in Lean 4" in Read-more lines

Status: open: "Request", owner, confirm the reference. Filed 2026-12-08 by the chapter 44 fixer, round 1.

## Evidence

AUTHORING §7.7 limits a CONCEPTS "Read more" line to primary sources: the Lean reference manual at its versioned URL, Theorem Proving in Lean 4, Functional Programming in Lean, Mathematics in Lean, the Mathlib docs and cited papers. Chapter 44's five Read-more lines led with the community book *Metaprogramming in Lean 4* (https://leanprover-community.github.io/lean4-metaprogramming-book/), which is not on that list (spec-auditor finding, round 1).

## What the chapter does now

Each Read-more line now leads with the versioned reference manual and the core source files at the `v4.36.0` tag that define the functions the lesson teaches (`Lean/Expr.lean`, `Lean/Meta/Basic.lean`, `Lean/Meta/WHNF.lean`, `Lean/Elab/Tactic/Basic.lean`, `Lean/ToExpr.lean`, `Init/Simproc.lean`, …). The book follows last, described as a secondary tour of the same API, with a pointer to this file. The chapter README's "Elsewhere" line has the same order.

## Request

Add *Metaprogramming in Lean 4* to §7.7's list for chapters 43 and 44: for the metaprogramming API it is the de facto documentation, the reference manual covers little of `MetaM` and `TacticM`, and the core sources are hard reading for a first contact. If the owner declines, the chapter drops the book from CONCEPTS and keeps the manual and the sources.
