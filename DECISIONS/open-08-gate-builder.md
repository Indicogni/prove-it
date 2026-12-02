<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 Gate builder: what Gate 08, its twin, the review, the Mixed item and 08-ai1 wait on

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open (integrator). Not blocking beyond `DECISIONS/open-08-integrator-requests.md` §1 and §2, which already hold the rows. Recorded 2026-12-01 by the chapter 08 gate builder.

## 1. `--reference` refusals, item by item

**Evidence.** On the repository (`./prove check <ID> --reference`):

| Item | Refused, and nothing else |
|---|---|
| `--gate 08` | `List.nil`, `List.cons` (the `| nil`, `| cons` alternatives of `totalAcc_eq`) |
| `--gate 08 --twin` | `Nat.zero`, `Nat.succ`, `Nat.mul_comm`, `Nat.mul_assoc` (`powAcc_eq`) |
| `08-review` | `List.nil`, `List.cons`, and `+` in the term `length xs + acc` of the helper `key` |
| `08-mx` | `Nat.zero`, `Nat.succ` (each `cases n with` / `induction n with`) |
| `08-ai1` | `Nat.zero`, `Nat.succ` |

On a scratch copy whose `generated/constructs.core.json` and `generated/schedule.constructs.json` carried test rows for exactly these names (and `rfl`, `*`, `<`, `≤`), every item printed "goal met: pass" with "hidden checks pass" for both gates and "tactics within the 08-06 policy".

**What the chapter does now.** The references are written in their final form; the refusals are the only findings in `AUDIT-LOG/08.md`.

**Request.** None beyond the rows of open-08-integrator-requests §1 (`Nat.zero`, `Nat.succ`, `List.nil`, `List.cons`, `+`) and §2 (`Nat.mul_comm`, `Nat.mul_assoc`, which the twin's README names as library facts from 08-02). After they land, re-run the five `--reference` commands above.

## 2. 08-ai1 step 3 prints a second failed check until `<` is registered

**Evidence.** With the assistant's two theorems pasted over region `g1` on an unpatched scratch copy, `./prove --root <scratch> check 08-ai1` prints the statement-lock line quoted in `DECISIONS/open-08-ai-statement-lock.md` and also `policy: \`n < 100\` is not part of the course yet … (construct \`«term_<_»\`)`.

**What the chapter does now.** The README asks "Which check fails, and what does it quote?" and the answer file quotes only the statement lock. Once the `<` row lands (open-01-construct-rows), the statement lock is the only failure, as designed.

**Request.** None beyond the `<` row.

## 3. Shape 2 of the statement-lock AI item is applied

`08-ai1` uses shape 2 of `DECISIONS/open-08-ai-statement-lock.md` (region `g1` starts at the contract's header). `./prove dev gen --check` reports no problem for the item (the starter equals the challenge rebuilt from the solution). If the owner rules against shape 2, the fallback in the chapter's brief applies (05-ai2's pattern, `revealed_by` changed in `chapter.json`).


## 4. Fixer round 1: the twin is a linear loop

The round-1 review found the twin harder than the primary gate (its loop law was nonlinear and needed `Nat.mul_comm` and `Nat.mul_assoc`, which no lesson shows in that use). The twin is now `MulLoop.lean`: `times b n` (repeated addition) and the loop `timesAcc`, with `timesAcc_eq`, `timesAcc_zero` and the unchanged `leaves_graft`; its step closes with `rw`, the hypothesis and `omega`. The row of §1 for `--gate 08 --twin` is now `Nat.zero`, `Nat.succ` only. The review (`review/BatchLog.lean`) now joins batches onto a list buffer and ships a proof with no `sorry` that ends in an unsolved goal (`expect = "unsolved"`); its refusals are `+`, `List.nil`, `List.cons`. 08-ai1 is now a list-length contract (`attempts`, `attempts_length`); its refusals are unchanged.

## Integrator resolution (2026-12-01)

- **§1, §2: resolved.** The rows landed (`open-08-integrator-requests.md`); `./prove check --gate 08 --reference` and `--gate 08 --twin --reference` pass on the real tree.
- **New, for the gate builder.** With `Nat.add_assoc` and `Nat.add_comm` introduced at 07-02, the twin's mutant `solutions/chapters/08-induction/gate/twin/mutants/M4` (finish the step with `Nat.add_assoc` and `Nat.add_comm`) is no longer refused: `node scripts/ci/gate-attacks.mjs --only 08` reports "goal met: pass" for it. It is now an honest proof with taught lemmas, not a cheat: drop it, or replace it with an attack that must fail (CI runs every mutant with a `WHAT.md`).
