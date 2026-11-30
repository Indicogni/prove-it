<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Gate twin: generated `ctorIdx` helpers fail the hidden-check guard

Status: resolved 2026-11-30 by the engine owner (below). Recorded 2026-11-29 by the chapter 05 gate builder. Nothing here blocks the chapter; the workaround below is in place.

## Evidence

On the pin (Lean 4.36.0), every `inductive` with more than one constructor gets a generated `T.ctorIdx : T → Nat` whose compiled code is attached with `@[implemented_by T.ctorIdx._impl]` (`Lean/Meta/Constructions/CtorIdx.lean`, option `genCtorIdx`, default `true`). `Grade.checkHidden` (`tools/Grade/Witness.lean`, `compiledOverrides`) reports every `@[implemented_by]` entry in the graded module as a failure, including these generated ones in supplied course text. With the twin's supplied `inductive Role` and `inductive Action`, `./prove check 05-gate-twin --reference` failed with:

- "hidden-checks: `AccessRules.Role.ctorIdx` carries `@[implemented_by]`, so compiled code (which the hidden `#guard` checks run) would not be the definition the kernel checks; remove the attribute"
- the same line for `AccessRules.Action.ctorIdx`.

Every later gate, checkpoint or capstone that supplies an inductive type with two or more constructors and has a hidden fragment will hit the same failure.

## Workaround in chapter 05

`chapters/05-connectives/gate/twin/AccessRules.lean` declares both types under `set_option genCtorIdx false in`, with a comment saying why. The option is in supplied text, outside every GAP region, so the banned-construct rule for learner regions does not apply. Nothing in the file uses `ctorIdx`; pattern matching, the witness and the hidden checks work without it. With the option the reference passes and the six hand mutants fail for their intended reasons (AUDIT-LOG/05.md).

A second, separate finding from the same file: a definition by pattern matching with a catch-all row (`| _, _ => False`) after overlapping rows depends on `propext`, which would spoil the twin's "uses no axiom" pins for every law that mentions `Allowed`. The twin's `Allowed` therefore lists its denied pairs one by one; its doc comment says so. This needs no engine change.

## Request

In `checkHidden`, skip an `@[implemented_by]` entry when its declaration is a generated constructor-index helper (`Lean.isCtorIdxCore? env n` holds and the target is `n` followed by `_impl`), or more generally when the same entry is present in the challenge environment, which is built from course-controlled text only. Chapter 05 then drops the two `set_option genCtorIdx false in` lines; later chapters never need them.

## Resolution (engine owner, 2026-11-30)

The general form: `Grade.checkHidden` skips an `@[implemented_by]` entry of the graded module when the challenge module records the same entry (same declaration, same implementation), because the challenge is built from course text only and the definition-body check already locks the supplied types (`tools/Grade/Witness.lean`, `compiledOverrides` now returns the implementation name too). A learner's own `@[implemented_by]`, `@[extern]` or `@[csimp]` is still refused (attack case 51). Selftest row `variants/119-twin-reference-ctoridx` plants a twin gate with a supplied two-constructor type and a hidden fragment: the reference passes and no `ctorIdx` line appears. Chapter 05 may now drop the two `set_option genCtorIdx false in` lines.

## Chapter applied (chapter 05, 2026-11-30)

The twin, its solution and its six mutants no longer carry `set_option genCtorIdx false in`; the reference passes and all six mutants are still rejected. Nothing is committed.
