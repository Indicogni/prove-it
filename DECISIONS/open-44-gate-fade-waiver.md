<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Gate 44 keeps its statements locked: a fade waiver

Status: open (owner, to confirm). Filed 2026-12-08 by the chapter 44 fixer, round 1. Not blocking. Extends `DECISIONS/open-43-gate-fade-waiver.md`, which asked for the same waiver for Gate 43 and named chapter 44.

## Evidence

AUTHORING §3.3 puts chapters 40–45 at stage IV: "gate supplies only the interface; the learner writes every statement". `chapters/44-writing-tactics/gate/README.md` and `gate/twin/README.md` said "This is a stage IV gate: the file supplies the interface and nothing more", while each file locks five statements (`t1` to `t5`) besides the interface (`SumTerm`/`ListTerm` and `denote`) (spec-auditor finding, round 1).

## What the chapter does now

The faded artefact in Gate 44 is the tactic and everything behind it: the normal form, its soundness theorem, the reifier and the elaborator are written from blank regions (`helpers`, `s1`), and the hidden suite holds the statements that test the tactic on goals the file does not show. The five visible statements stay locked, because they are the tactic's test cases: a learner who wrote them could write statements the tactic already handles. Both READMEs now say what the file supplies (the data type and its meaning, five statements to prove with the tactic) and what the learner writes, without a stage label. The 44-04 Core item (`44-04-ex2`) was redesigned in the same round so that the learner designs the tactic's behaviour on closed statements and its refusal message from a blank region.

## Request

Record a waiver of §3.3's stage-IV gate row for Gate 44 and its twin, as for Gate 43: statements locked, the tactic and its soundness argument written from blank regions.
