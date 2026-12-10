<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23-03 The `^^` row: its syntax kind on the pin, and the lesson's constructs

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. Not blocking (23-03-ex1's reference avoids `^^` in learner code). Round 1 (2026-12-02): the request stays open; the README no longer names this file. Recorded 2026-12-02 by the 23-03 lesson builder. Owner: integrator (schedule row and `chapter.json`), engine owner (registry demo region). Adds detail to `open-23-integrator-requests.md` §1, row 23-03, which asked to "check the kind on the pin".

## Evidence

- The syntax kind of `a ^^ b` is `Bool.«term_^^_»`, not `«term_^^_»`. On a scratch copy whose `generated/constructs.core.json` had an entry with kind `«term_^^_»` at 23-03, `./prove --root <copy> check 23-03-ex1 --reference` (with the textbook carry `(a && b) || (c && (a ^^ b))`) still printed "policy: `a ^^ b` is not part of the course yet … (construct `«term_^^_»`)": the message strips the namespace (`Grade.prettyKind` keeps the last dotted component). With the entry's kind changed to `Bool.«term_^^_»` the same run printed "goal met: pass, checked by the kernel against the locked statement (… tactics within the 23-03 policy)". The constant is `Bool.xor` (`set_option pp.all true in #check fun a b : Bool => a ^^ b` prints `fun (a b : Bool) => Bool.xor a b`).
- `Bool.toNat` is used only in supplied statements (23-03-ex1's `full_adder`), which check 12 does not police; its `#check` card is `chapters/23-bits/demos/BoolBitCards.lean` (pinned, `met`), which also pins the four rows of `^^`.
- `./prove dev gen --check` and `node site/build.mjs` report "`constructs` differs from chapter.json" for 23-03 (front matter `["^^", Bool.toNat]`, `chapter.json` `[]`), as for the other 23 lessons under integrator §1.

## What the lesson does now

- Front matter `constructs: ["^^", Bool.toNat]`; `chapter.json` unchanged (`[]`).
- 23-03-ex1's reference writes the carry as `(a && b) || (b && c) || (a && c)` (only `&&`, `||`, registered at 02-01), so it passes today: `./prove check 23-03-ex1 --reference` → "goal met: pass". The README tells the learner, in plain words, to write the carry with `&&`, `||` and `!` (or `if`), and that a `match` on the three bits and `^^` are refused in this item; it gives no reason that mentions the registry. The vocabulary already lists `Bool.xor`.
- Prose writes `Bool.toNat` as a code span, not `{{name Bool.toNat}}`.

## Request

1. Schedule rows at 23-03: `^^` with kind `Bool.«term_^^_»` (reading "xor", meaning "true when exactly one side is true", demo `chapters/23-bits/demos/BoolBitCards.lean`), counting toward the six unless the `&&` family covers it; `Bool.toNat` (constant, reading "b as a natural number").
2. The same list in `chapter.json` for 23-03: `["^^", "Bool.toNat"]`.

## Restore, once the row lands

In `chapters/23-bits/exercises/03-ex1-carry-of-a-full-adder/README.md` step 2, allow `^^` (list it with `&&`, `||`, `!`, keep the sentence about `match`); optionally switch the reference back to the textbook circuit `(a && b) || (c && (a ^^ b))`, which the hidden checks and the model answer already accept; write `{{name Bool.toNat}}` in the lesson prose; rerun `./prove check 23-03-ex1 --reference`.

## Integrator, branch fixes (2026-12-02)

Closed: the 23-03 row with `^^` (`Bool.«term_^^_»`) and `Bool.toNat` landed earlier (`generated/constructs.core.json`, `bool-xor`); the 23-03-ex1 README already allows `^^`, and `./prove check 23-03-ex1 --reference` passes ("chapters/23-bits: 67 passed, 31 as expected, 0 not met"). The lesson prose names `Bool.toNat` only in a card fence, so there is no code span to restore. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): `^^` is registered (`bool-xor`, kind `Bool.«term_^^_»`) and its row is at 23-03 in `generated/constructs.core.json`. No engine item open; 23-03-ex1 may let learners write `^^`.
